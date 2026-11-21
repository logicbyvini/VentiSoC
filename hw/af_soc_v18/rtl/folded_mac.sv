// =============================================================================
// Copyright (c) 2026 VentiSoC Project
// SPDX-License-Identifier: Apache-2.0
// =============================================================================

/*
   Module: folded_mac

   Time-multiplexed arithmetic core: weight/bias ROM, the single 8x8 signed
   multiplier, the 21-bit accumulator, requantizer (shift, saturation, ReLU),
   sequential MaxPool1D trackers and the GAP accumulators ("Folded MAC",
   "Weights/Bias ROM" and requantizer of Spec Figure 1).

   Author:
      Vinícius Eduardo Lopes da Silva

   Description:
      The FSM serializes every output value of the network onto this unit:

      MAC_CALC   - One product per cycle, ic-major / k-minor order.
                   First cycle of an output: acc <= bias + a*w (bias preload).
                   Following cycles:        acc <= acc  + a*w.
                   The FSM pulses `acc_clr_i` in the cycle before every
                   MAC_CALC entry, so `acc_q` is 0 at the start of each output
                   and the number of `acc_en` cycles between two clears is
                   C_in * K (vPlan SVA_ACC_CLR, SVA_MAC_DEPTH).
      INTER_PROC - acc (already biased) goes through the three requantizer
                   stages `shifted` -> `sat_q` -> `relu_q` (vPlan F10, F5,
                   SPEC-06) and the UINT7 result is folded into the MaxPool
                   tracker of (layer, oc). On the last position of a pool
                   window `pool_vld[layer]` pulses with the pooled value
                   `pool_q`: for Conv1/2 the column is offered to the next line
                   buffer through `pool*_col_o`, for Conv3 it is added to the
                   GAP sum of the channel (vPlan F11).
      FC         - 16 MAC cycles with operand (gap_sum[j] >> 6) and weight
                   W_FC[j], bias preload B_FC. `acc_o` is then the logit.

   Bias preload vs. Spec Table 3:
      Table 3 places the bias addition in INTER_PROC. Preloading it in the
      first MAC cycle is arithmetically identical (integer addition is
      associative and no partial sum can wrap, see below) and reuses the
      single 21-bit adder instead of adding a second one. Bit-exactness is
      proven by `afib_export_ext/sched_model.py` and the top-level regression.

   Overflow (F3, F4, SPEC-07):
      The product is full precision (16 bits). SPEC-07 is resolved as
      "verified offline": TP21 (<afib_pkg::static_param_ok>, checked at
      elaboration) bounds sum(|w|) * x_max + |b| < 2^20 for every output, and
      every partial sum, bias included, is inside that bound. No saturation
      logic is spent on the accumulator; <FM_ACC_NO_WRAP_A> checks it.

   Clocking:
      `clk_i` is the gated datapath clock (stopped in IDLE, vPlan F16). No
      register of this module is written while the FSM is in IDLE.

   Ports:
      clk_i        - Datapath clock (gated).
      rst_ni       - Asynchronous active-low reset.
      cnt_idx_i    - FSM control word (layer, oc, ic, k).
      act_i        - Activation operand from <shift_reg> (signed INT8).
      acc_clr_i    - Synchronous accumulator clear.
      mac_en_i     - Accumulate one product this cycle (`acc_en`).
      mac_first_i  - First product of an output: preload the bias.
      proc_en_i    - INTER_PROC: requantize and update the pool tracker.
      pool_first_i - Current position opens a pool window.
      pool_last_i  - Current position closes a pool window.
      gap_clr_i    - Synchronous clear of the GAP sums (window start).
      pool1_col_o  - Next-state Pool1 column (valid when pushed by the FSM).
      pool2_col_o  - Next-state Pool2 column (valid when pushed by the FSM).
      acc_o        - Accumulator (21-bit); after FC it is the logit.
      shifted_o    - DV hook: biased accumulator after the arithmetic shift.
      sat_o        - DV hook: INT8 saturated value.
      relu_o       - DV hook: ReLU output.
      pool_vld_o   - DV hook: pooled output strobe, one bit per conv layer.
      pool_o       - DV hook: pooled output value.
      gap_sum_o    - DV hook: the 16 GAP accumulators.
*/
module folded_mac
  import afib_pkg::*;
(
  input  logic                             clk_i,
  input  logic                             rst_ni,
  input  cnt_idx_t                         cnt_idx_i,
  input  logic signed [DATA_WIDTH-1:0]     act_i,
  input  logic                             acc_clr_i,
  input  logic                             mac_en_i,
  input  logic                             mac_first_i,
  input  logic                             proc_en_i,
  input  logic                             pool_first_i,
  input  logic                             pool_last_i,
  input  logic                             gap_clr_i,
  output col1_t                            pool1_col_o,
  output col2_t                            pool2_col_o,
  output logic signed [ACC_WIDTH-1:0]      acc_o,
  // DV hooks (vPlan Table 4)
  output logic signed [ACC_WIDTH-1:0]      shifted_o,
  output logic signed [DATA_WIDTH-1:0]     sat_o,
  output logic signed [DATA_WIDTH-1:0]     relu_o,
  output logic [N_CONV-1:0]                pool_vld_o,
  output logic [ACT_WIDTH-1:0]             pool_o,
  output logic [C_OUT3-1:0][GAP_WIDTH-1:0] gap_sum_o
);

  // ---------------------------------------------------------------------------
  // Group: Multiplier and Accumulator (Spec 4.2, F3, F4)
  // ---------------------------------------------------------------------------

  // Variable: gap_q
  // Per-channel GAP sums of the Pool3 outputs (UINT13, max 55 * 127 = 6985).
  logic [C_OUT3-1:0][GAP_WIDTH-1:0] gap_q;

  logic signed [DATA_WIDTH-1:0] op_a;      // activation operand
  logic signed [DATA_WIDTH-1:0] op_w;      // ROM weight
  logic signed [ACC_WIDTH-1:0]  op_b;      // ROM bias
  logic signed [RES_MUL-1:0]    prod;      // full-precision product
  logic signed [ACC_WIDTH-1:0]  acc_base;  // bias (first cycle) or running sum
  logic signed [ACC_WIDTH-1:0]  acc_d, acc_q;

  // FC operand: GAP sum >> SHIFT_GAP, <= 6985 >> 6 = 109 (UINT7, Spec 4.6).
  logic [GAP_WIDTH-1:0] gap_sel;
  assign gap_sel = gap_q[cnt_idx_i.ic];

  assign op_a = (cnt_idx_i.layer == LAYER_FC)
              ? signed'({1'b0, gap_sel[SHIFT_GAP +: ACT_WIDTH]})
              : act_i;
  assign op_w = rom_weight(cnt_idx_i);
  assign op_b = rom_bias(cnt_idx_i);

  // Single 8x8 signed multiplier: both operands signed -> signed product.
  assign prod     = op_a * op_w;
  assign acc_base = mac_first_i ? op_b : acc_q;
  assign acc_d    = acc_base + ACC_WIDTH'(prod);  // sign-extending size cast

  // Variable: acc_q
  // 21-bit accumulator (`logic signed [20:0]`, Spec 4.2). Clear has priority.
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni)        acc_q <= '0;
    else if (acc_clr_i) acc_q <= '0;
    else if (mac_en_i)  acc_q <= acc_d;
  end

  assign acc_o = acc_q;

  // ---------------------------------------------------------------------------
  // Group: Requantizer (Spec 4.5, 4.6; vPlan F5, F10, SPEC-06)
  // ---------------------------------------------------------------------------
  logic signed [ACC_WIDTH-1:0]  shifted;
  logic signed [DATA_WIDTH-1:0] sat_q;    // combinational; name per vPlan hook list
  logic signed [DATA_WIDTH-1:0] relu_q;   // combinational; name per vPlan hook list
  logic        [ACT_WIDTH-1:0]  act_y;    // UINT7 activation of (layer, oc)

  assign shifted = requant_shift(acc_q, cnt_idx_i.layer);
  assign sat_q   = sat_int8(shifted);
  assign relu_q  = relu(shifted, sat_q);
  assign act_y   = relu_q[ACT_WIDTH-1:0];    // relu_q[7] is always 0

  // ---------------------------------------------------------------------------
  // Group: MaxPool1D Trackers (Spec 4.6, F6)
  // ---------------------------------------------------------------------------

  // Variable: trk1_q, trk2_q, trk3_q
  // Running maximum of the current pool window, one register per channel.
  col1_t                            trk1_q, trk1_d;
  col2_t                            trk2_q, trk2_d;
  logic [C_OUT3-1:0][ACT_WIDTH-1:0] trk3_q, trk3_d;

  logic [ACT_WIDTH-1:0] trk_cur;   // tracker value of (layer, oc)
  logic [ACT_WIDTH-1:0] pooled;    // updated tracker value

  always_comb begin
    unique case (cnt_idx_i.layer)
      LAYER_CONV1: trk_cur = trk1_q[cnt_idx_i.oc[1:0]];
      LAYER_CONV2: trk_cur = trk2_q[cnt_idx_i.oc[2:0]];
      default:     trk_cur = trk3_q[cnt_idx_i.oc];
    endcase
  end

  // Window start overwrites; otherwise keep the maximum (one 7-bit comparator).
  assign pooled = (pool_first_i || (act_y > trk_cur)) ? act_y : trk_cur;

  always_comb begin
    trk1_d = trk1_q;
    trk2_d = trk2_q;
    trk3_d = trk3_q;
    if (proc_en_i) begin
      unique case (cnt_idx_i.layer)
        LAYER_CONV1: trk1_d[cnt_idx_i.oc[1:0]] = pooled;
        LAYER_CONV2: trk2_d[cnt_idx_i.oc[2:0]] = pooled;
        LAYER_CONV3: trk3_d[cnt_idx_i.oc]      = pooled;
        default: ;  // LAYER_FC: no pooling
      endcase
    end
  end

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      trk1_q <= '0;
      trk2_q <= '0;
      trk3_q <= '0;
    end else if (proc_en_i) begin
      trk1_q <= trk1_d;
      trk2_q <= trk2_d;
      trk3_q <= trk3_d;
    end
  end

  // The FSM pushes the column in the INTER_PROC cycle of the last channel,
  // so the next-state value already contains that channel's update.
  assign pool1_col_o = trk1_d;
  assign pool2_col_o = trk2_d;

  // Pooled-output strobe per layer (incomplete trailing windows never strobe).
  always_comb begin
    pool_vld_o = '0;
    if (proc_en_i && pool_last_i && (cnt_idx_i.layer != LAYER_FC)) begin
      pool_vld_o[cnt_idx_i.layer] = 1'b1;
    end
  end

  // ---------------------------------------------------------------------------
  // Group: Global Average Pooling (Spec 4.6, F11)
  // ---------------------------------------------------------------------------
  logic gap_upd;
  assign gap_upd = pool_vld_o[LAYER_CONV3];

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      gap_q <= '0;
    end else if (gap_clr_i) begin
      gap_q <= '0;
    end else if (gap_upd) begin
      gap_q[cnt_idx_i.oc] <= gap_q[cnt_idx_i.oc] + GAP_WIDTH'(pooled);
    end
  end

  // ---------------------------------------------------------------------------
  // Group: DV Hooks
  // ---------------------------------------------------------------------------
  assign shifted_o = shifted;
  assign sat_o     = sat_q;
  assign relu_o    = relu_q;
  assign pool_o    = pooled;
  assign gap_sum_o = gap_q;

  // ---------------------------------------------------------------------------
  // Group: Assertions (simulation / formal only)
  // ---------------------------------------------------------------------------
`ifndef SYNTHESIS
  // Elaboration-time consistency of the generated parameters with the RTL.
  if (GAP_WIDTH - SHIFT_GAP > ACT_WIDTH) begin : gen_gap_shift_chk
    $error("folded_mac: GAP >> SHIFT_GAP does not fit a UINT7 FC operand");
  end
  // Spec 4.5: worst case 40 * (-128 * -128) = 655360 must fit a signed ACC_WIDTH.
  if (FSM_CYCLES * (1 << (RES_MUL - 2)) > (1 << (ACC_WIDTH - 1)) - 1) begin : gen_acc_width_chk
    $error("folded_mac: ACC_WIDTH too small for FSM_CYCLES products");
  end

  default clocking cb @(posedge clk_i); endclocking
  default disable iff (!rst_ni);

  // F4 / SVA_ACC_NO_WRAP: no signed overflow on any accumulation, bias included.
  logic signed [31:0] acc_wide;
  assign acc_wide = 32'(acc_base) + 32'(prod);

  FM_ACC_NO_WRAP_A: assert property (mac_en_i |-> (acc_wide == 32'(acc_d)))
    else $error("folded_mac: 21-bit accumulator overflow (F4)");

  // SVA_ACC_CLR: a clear always leaves a zero accumulator.
  FM_ACC_CLR_A: assert property (acc_clr_i |=> acc_q == '0);

  // MAC, clear and post-processing are mutually exclusive.
  FM_MAC_PROC_EXCL_A: assert property (!(mac_en_i && proc_en_i) && !(mac_en_i && acc_clr_i));

  // ROM index ranges (an out-of-range index would read X in simulation).
  FM_IDX_RANGE_A: assert property ((mac_en_i || proc_en_i) |->
                                   (cnt_idx_i.oc <= layer_oc_last(cnt_idx_i.layer) &&
                                    cnt_idx_i.ic <= layer_ic_last(cnt_idx_i.layer) &&
                                    cnt_idx_i.k  <= layer_k_last(cnt_idx_i.layer)));

  // SVA_REQ_SAT / SVA_RELU (F10, F5), checked against a behavioural model.
  FM_REQ_SAT_A: assert property (proc_en_i |->
                                 sat_q == ((shifted > 127)  ? 8'sd127 :
                                           (shifted < -128) ? -8'sd128 : DATA_WIDTH'(shifted)));
  FM_RELU_A:    assert property (proc_en_i |-> relu_q == ((shifted < 0) ? 8'sd0 : sat_q));

  // F6: the pooled value is the maximum of what was folded into it.
  FM_POOL_MAX_A: assert property (proc_en_i && (cnt_idx_i.layer != LAYER_FC) |-> pooled >= act_y);

  // F11: GAP sums never wrap (55 * 127 = 6985 < 2^13).
  FM_GAP_NO_OVF_A: assert property (gap_upd |->
                                    (32'(gap_q[cnt_idx_i.oc]) + 32'(pooled)) < 32'(1 << GAP_WIDTH));

  // Companion covers (non-vacuity, vPlan 6.2).
  FM_SAT_POS_C: cover property (proc_en_i && cnt_idx_i.layer != LAYER_FC && shifted > 127);
  FM_RELU_NEG_C: cover property (proc_en_i && cnt_idx_i.layer != LAYER_FC && shifted < 0);
  FM_POOL3_C:   cover property (gap_upd);
`endif

endmodule : folded_mac
