// =============================================================================
// Copyright (c) 2026 VentiSoC Project
// SPDX-License-Identifier: Apache-2.0
// =============================================================================
/*
   Module: afib_dv_bind

   White-box verification module bound into `afib_target_top` (vPlan 2.4, 6.2):

   : bind afib_target_top afib_dv_bind u_dv_bind (.*,
   :   .mac_prod (u_folded_mac.prod), .mac_base (u_folded_mac.acc_base));

   It hosts
      - the complete SVA set of vPlan Table 9 (IDs verbatim), each with a
        companion `cover property` on its antecedent so vacuous passes are
        visible (vPlan 6.2, code-coverage goal "Assertions 100 %");
      - the auxiliary modelling counters marked *aux* in Table 9;
      - <afib_probe_if>, the only path through which UVM classes observe the
        internal checkpoints (CP0-CP8).

   Reset qualification:
      vPlan 6.2 specifies `disable iff (!rst_n)`. The DUT releases its core
      reset through a 2-flop synchroniser (SPEC-12 resolution), so the FSM is
      still held in reset for 2 cycles after `rst_n` rises. Assertions are
      therefore qualified with the *synchronised* core reset `rst_core_n`
      (identical assertion window, minus the 2 synchroniser cycles in which
      the core cannot react). SVA_RST_VALUES uses the pin `rst_n` as specified.

   Failures are reported through the UVM report server (`uvm_error), so every
   assertion failure is counted in the UVM summary and fails the test.

   Ports:
      All inputs; names equal the DV-hook nets of `afib_target_top`
      (vPlan Table 4), so `.*` connects them. `mac_prod` / `mac_base` are the
      multiplier product and the accumulator base operand (bias on the first
      MAC cycle, running sum otherwise) needed by SVA_ACC_NO_WRAP.
*/
module afib_dv_bind
  import uvm_pkg::*;
  import afib_pkg::*;
(
  input logic                             clk,
  input logic                             clk_dp,
  input logic                             rst_n,
  input logic                             rst_core_n,
  // Pins
  input logic                             en,
  input logic                             valid_in,
  input logic                             data_in,
  input logic                             valid_out,
  input logic                             pred_out,
  input logic                             busy,
  // Control hooks
  input state_t                           state,
  input layer_e                           layer_idx,
  input logic [OC_W-1:0]                  oc_idx,
  input logic [SMP_CNT_W-1:0]             sample_cnt,
  input logic                             win_done,
  input logic                             flush_act,
  input logic                             clk_gate_en,
  // Datapath hooks
  input logic [DATA_WIDTH-1:0]            deser_q,
  input logic                             acc_en,
  input logic                             acc_clr,
  input logic signed [ACC_WIDTH-1:0]      acc_q,
  input logic                             proc_en,
  input logic signed [ACC_WIDTH-1:0]      shifted,
  input logic signed [DATA_WIDTH-1:0]     sat_q,
  input logic signed [DATA_WIDTH-1:0]     relu_q,
  input logic [N_CONV-1:0]                pool_vld,
  input logic [ACT_WIDTH-1:0]             pool_q,
  input logic [C_OUT3-1:0][GAP_WIDTH-1:0] gap_sum,
  input logic signed [ACC_WIDTH-1:0]      logit,
  // Arithmetic internals for SVA_ACC_NO_WRAP
  input logic signed [RES_MUL-1:0]        mac_prod,
  input logic signed [ACC_WIDTH-1:0]      mac_base
);

  `include "uvm_macros.svh"

  // Deferred assertions accept a single subroutine call as action block.
  function automatic void sva_error(string id, string msg);
    `uvm_error(id, msg)
  endfunction

  // ===========================================================================
  // Group: Probe interface (read-only view for afib_probe_monitor)
  // ===========================================================================
  afib_probe_if u_probe (.clk(clk));

  assign u_probe.rst_n       = rst_n;
  assign u_probe.rst_core_n  = rst_core_n;
  assign u_probe.en          = en;
  assign u_probe.valid_in    = valid_in;
  assign u_probe.busy        = busy;
  assign u_probe.valid_out   = valid_out;
  assign u_probe.pred_out    = pred_out;
  assign u_probe.state       = state;
  assign u_probe.layer_idx   = layer_idx;
  assign u_probe.oc_idx      = oc_idx;
  assign u_probe.sample_cnt  = sample_cnt;
  assign u_probe.win_done    = win_done;
  assign u_probe.flush_act   = flush_act;
  assign u_probe.clk_gate_en = clk_gate_en;
  assign u_probe.deser_q     = deser_q;
  assign u_probe.acc_en      = acc_en;
  assign u_probe.acc_clr     = acc_clr;
  assign u_probe.acc_q       = acc_q;
  assign u_probe.proc_en     = proc_en;
  assign u_probe.shifted     = shifted;
  assign u_probe.sat_q       = sat_q;
  assign u_probe.relu_q      = relu_q;
  assign u_probe.pool_vld    = pool_vld;
  assign u_probe.pool_q      = pool_q;
  assign u_probe.gap_sum     = gap_sum;
  assign u_probe.logit       = logit;

  // ===========================================================================
  // Group: Auxiliary modelling logic (vPlan Table 9, "aux")
  // ===========================================================================
  localparam int unsigned LAT_SAMPLE = MAX_SAMPLE_CYC;
  localparam int unsigned LAT_EOW    = MAX_EOW_CYC;

  logic wake;
  logic conv_proc;
  assign wake      = (state == IDLE) && en && valid_in;
  assign conv_proc = proc_en && (layer_idx != LAYER_FC);

  // C_in * K per layer (FC: 16), i.e. MAC cycles per output value (SPEC-05).
  function automatic int unsigned mac_depth(layer_e l);
    unique case (l)
      LAYER_CONV1: return C_IN1 * KERNEL_K;
      LAYER_CONV2: return C_IN2 * KERNEL_K;
      LAYER_CONV3: return C_IN3 * KERNEL_K;
      default:     return N_FC;
    endcase
  endfunction

  // Variable: aux_mac_cnt
  // acc_en cycles since the last acc_clr (SVA_MAC_DEPTH).
  int unsigned aux_mac_cnt;
  // Variable: aux_shin_bits
  // Bits captured inside SHIFT_IN for the current byte (SVA_SHIFT_LEN, stalls allowed).
  int unsigned aux_shin_bits;
  // Variable: aux_bits
  // Serial bits accepted since the last result/reset, counted from the pins and
  // the state only, independently of the DUT counters (SVA_ONE_PER_WIN).
  int unsigned aux_bits;
  // Variable: aux_busy_len, aux_lat_bound
  // Length of the current busy period and its bound (SVA_SAMPLE_LAT).
  int unsigned aux_busy_len;
  int unsigned aux_lat_bound;
  // Variable: aux_dp_edges
  // Rising edges of the gated datapath clock (SVA_CG_GATED).
  int unsigned aux_dp_edges;

  int unsigned aux_samples;
  assign aux_samples = aux_bits / DATA_WIDTH;

  always_ff @(posedge clk or negedge rst_core_n) begin
    if (!rst_core_n) begin
      aux_mac_cnt   <= 0;
      aux_shin_bits <= 0;
      aux_bits      <= 0;
      aux_busy_len  <= 0;
      aux_lat_bound <= LAT_SAMPLE;
    end else begin
      // MAC depth
      if (acc_clr)     aux_mac_cnt <= 0;
      else if (acc_en) aux_mac_cnt <= aux_mac_cnt + 1;
      // SHIFT_IN residency in captured bits
      if (state == SHIFT_IN && valid_in) aux_shin_bits <= aux_shin_bits + 1;
      else if (state != SHIFT_IN)        aux_shin_bits <= 0;
      // Accepted bits (wake cycle captures the MSB when MSB_ON_WAKE)
      if (valid_out)                                         aux_bits <= 0;
      else if ((state == SHIFT_IN && valid_in) || (MSB_ON_WAKE && wake)) aux_bits <= aux_bits + 1;
      // Busy period length and bound (end-of-window bound for the 1500th byte)
      if (!busy) begin
        aux_busy_len <= 0;
        if (wake) aux_lat_bound <= (aux_samples == N_SAMPLES - 1) ? LAT_EOW : LAT_SAMPLE;
      end else if (!(state == SHIFT_IN && !valid_in)) begin
        aux_busy_len <= aux_busy_len + 1;   // SPEC-02 stall cycles are host time, not latency
      end
    end
  end

  always_ff @(posedge clk_dp or negedge rst_core_n) begin
    if (!rst_core_n) aux_dp_edges <= 0;
    else             aux_dp_edges <= aux_dp_edges + 1;
  end

  // ===========================================================================
  // Group: Assertions (vPlan Table 9)
  // ===========================================================================
  default clocking cb @(posedge clk); endclocking
  default disable iff (!rst_core_n);

  // ---- F2 -------------------------------------------------------------------
  SVA_BUSY_IDLE: assert property (busy == (state != IDLE))
    else `uvm_error("SVA_BUSY_IDLE", $sformatf("busy=%0b in state %s", busy, state.name()))
  SVA_BUSY_IDLE_C: cover property (busy && state == TX_OUT);

  SVA_IDLE_WAKE: assert property (wake |=> state == SHIFT_IN)
    else `uvm_error("SVA_IDLE_WAKE", "en && valid_in in IDLE did not enter SHIFT_IN")
  SVA_IDLE_WAKE_C: cover property (wake);

  // ---- F15 ------------------------------------------------------------------
  SVA_SHIFT_ENTRY: assert property ($rose(state == SHIFT_IN) |-> $past(wake))
    else `uvm_error("SVA_SHIFT_ENTRY", "SHIFT_IN entered without en && valid_in in IDLE")
  SVA_SHIFT_ENTRY_C: cover property ($rose(state == SHIFT_IN));

  // No capture outside SHIFT_IN (the wake cycle captures the MSB when MSB_ON_WAKE, SPEC-01).
  SVA_DESER_STABLE: assert property (!(state == SHIFT_IN || (MSB_ON_WAKE && wake)) |=> $stable(deser_q))
    else `uvm_error("SVA_DESER_STABLE", "deser_q changed outside SHIFT_IN")
  SVA_DESER_STABLE_C: cover property (valid_in && !(state inside {IDLE, SHIFT_IN}));

  // Derived (F14/F15): sample counter only moves in SHIFT_IN (accept) and TX_OUT (clear).
  SVA_NO_CNT_CHG_BUSY: assert property (!(state inside {SHIFT_IN, TX_OUT}) |=> $stable(sample_cnt))
    else `uvm_error("SVA_NO_CNT_CHG_BUSY", "sample_cnt changed outside SHIFT_IN/TX_OUT")
  SVA_NO_CNT_CHG_BUSY_C: cover property (valid_in && state inside {MAC_CALC, INTER_PROC, FLUSH, TX_OUT});

  // ---- F1 -------------------------------------------------------------------
  // vPlan form (no stall), parameterised by SPEC-01: SHIFT_IN_CYCLES = 7 or 8.
  SVA_SHIFT_LEN: assert property (
      $rose(state == SHIFT_IN) ##0 (valid_in && state == SHIFT_IN)[*SHIFT_IN_CYCLES]
      |=> state inside {MAC_CALC, IDLE})
    else `uvm_error("SVA_SHIFT_LEN", $sformatf("byte did not complete after %0d SHIFT_IN cycles", SHIFT_IN_CYCLES))
  SVA_SHIFT_LEN_C: cover property ($rose(state == SHIFT_IN) ##0 (valid_in && state == SHIFT_IN)[*SHIFT_IN_CYCLES]);

  // Stall-tolerant form (SPEC-02 resolved as "stall"): bits captured in SHIFT_IN.
  SVA_SHIFT_LEN_STALL: assert property ($fell(state == SHIFT_IN) |-> aux_shin_bits == SHIFT_IN_CYCLES)
    else `uvm_error("SVA_SHIFT_LEN_STALL", $sformatf("SHIFT_IN left after %0d bits", aux_shin_bits))
  SVA_SHIFT_LEN_STALL_C: cover property (state == SHIFT_IN && !valid_in);

  // ---- F4 -------------------------------------------------------------------
  SVA_MAC_DEPTH: assert property (proc_en |-> aux_mac_cnt == mac_depth(layer_idx))
    else `uvm_error("SVA_MAC_DEPTH", $sformatf("layer %s: %0d MAC cycles, expected %0d",
                                               layer_idx.name(), aux_mac_cnt, mac_depth(layer_idx)))
  SVA_MAC_DEPTH_C: cover property (proc_en && layer_idx == LAYER_CONV3);

  SVA_ACC_CLR: assert property (acc_clr |=> acc_q == '0)
    else `uvm_error("SVA_ACC_CLR", "accumulator not zero after acc_clr")
  SVA_ACC_CLR_C: cover property (acc_clr && acc_q != '0);

  // Derived ([R1] T3): accumulator is zero in IDLE.
  SVA_ACC_IDLE_ZERO: assert property (state == IDLE |-> acc_q == '0)
    else `uvm_error("SVA_ACC_IDLE_ZERO", "accumulator not zero in IDLE")
  SVA_ACC_IDLE_ZERO_C: cover property ($rose(state == IDLE));

  // F4 / F10: no signed wrap on any accumulation, bias pre-load included.
  logic signed [31:0] acc_wide;
  logic signed [ACC_WIDTH-1:0] acc_sum21;
  assign acc_wide  = 32'(mac_base) + 32'(mac_prod);
  assign acc_sum21 = mac_base + ACC_WIDTH'(mac_prod);
  SVA_ACC_NO_WRAP: assert property (acc_en |-> acc_wide == 32'(acc_sum21))
    else `uvm_error("SVA_ACC_NO_WRAP", $sformatf("21-bit wrap: %0d + %0d", mac_base, mac_prod))
  SVA_ACC_NO_WRAP_C: cover property (acc_en && (mac_base[ACC_WIDTH-1] == mac_prod[RES_MUL-1]) && mac_prod != 0);

  // ---- F10 / F5 -------------------------------------------------------------
  SVA_REQ_SAT: assert property (conv_proc |->
      sat_q == ((shifted > 127) ? 8'sd127 : (shifted < -128) ? -8'sd128 : DATA_WIDTH'(shifted)))
    else `uvm_error("SVA_REQ_SAT", $sformatf("shifted=%0d sat_q=%0d", shifted, sat_q))
  SVA_REQ_SAT_C: cover property (conv_proc && shifted > 127);

  SVA_RELU: assert property (conv_proc |-> relu_q == ((shifted < 0) ? 8'sd0 : sat_q))
    else `uvm_error("SVA_RELU", $sformatf("shifted=%0d sat_q=%0d relu_q=%0d", shifted, sat_q, relu_q))
  SVA_RELU_C: cover property (conv_proc && shifted < -128);

  // ---- F12 ------------------------------------------------------------------
  SVA_VALID_OUT_PULSE: assert property (valid_out |-> state == TX_OUT)
    else `uvm_error("SVA_VALID_OUT_PULSE", "valid_out outside TX_OUT")
  SVA_VALID_OUT_PULSE_1C: assert property (valid_out |=> !valid_out)
    else `uvm_error("SVA_VALID_OUT_PULSE", "valid_out longer than one cycle")
  SVA_VALID_OUT_PULSE_TX: assert property (state == TX_OUT |=> state == IDLE)
    else `uvm_error("SVA_VALID_OUT_PULSE", "TX_OUT did not return to IDLE")
  SVA_VALID_OUT_PULSE_C: cover property (valid_out);

  SVA_PRED_QUAL: assert property (!valid_out |-> !pred_out)
    else `uvm_error("SVA_PRED_QUAL", "pred_out high without valid_out")
  SVA_PRED_QUAL_C: cover property (valid_out && pred_out);

  // ---- F14 ------------------------------------------------------------------
  SVA_ONE_PER_WIN: assert property ($rose(valid_out) |-> aux_samples == N_SAMPLES)
    else `uvm_error("SVA_ONE_PER_WIN", $sformatf("result after %0d accepted samples", aux_samples))
  SVA_ONE_PER_WIN_C: cover property ($rose(valid_out));

  // ---- F13 ------------------------------------------------------------------
  always @(rst_n, state, busy, valid_out, pred_out) begin : sva_rst_values   // not always_comb: the action calls the UVM report server
    if (!rst_n) begin
      SVA_RST_VALUES: assert #0 (state == IDLE && !busy && !valid_out && !pred_out)
        else sva_error("SVA_RST_VALUES", "outputs/state not at reset values while rst_n = 0");
    end
  end
  SVA_RST_VALUES_C: cover property (@(posedge clk) disable iff (1'b0) !rst_n);

  SVA_OUT_KNOWN: assert property (@(posedge clk) disable iff (!rst_n) !$isunknown({busy, valid_out, pred_out}))
    else `uvm_error("SVA_OUT_KNOWN", "X/Z on output pins")
  SVA_OUT_KNOWN_C: cover property (@(posedge clk) disable iff (!rst_n) busy);

  // ---- F16 ------------------------------------------------------------------
  SVA_CG_IDLE: assert property (clk_gate_en |-> state == IDLE)
    else `uvm_error("SVA_CG_IDLE", "datapath clock gated outside IDLE")
  SVA_CG_IDLE_C: cover property (clk_gate_en);

  // Derived: the gated clock really stops when gated and runs otherwise.
  SVA_CG_GATED: assert property (##1 (aux_dp_edges - $past(aux_dp_edges)) == ($past(clk_gate_en) ? 0 : 1))
    else `uvm_error("SVA_CG_GATED", "datapath clock activity does not follow clk_gate_en")
  SVA_CG_GATED_C: cover property ($past(clk_gate_en) && !clk_gate_en);

  // ---- F17 ------------------------------------------------------------------
  SVA_SAMPLE_LAT: assert property (busy |-> aux_busy_len < aux_lat_bound)
    else `uvm_error("SVA_SAMPLE_LAT", $sformatf("busy for %0d cycles, bound %0d", aux_busy_len, aux_lat_bound))
  SVA_SAMPLE_LAT_C:  cover property ($fell(busy) && $past(aux_busy_len) > POS_CYC_L3);
  SVA_SAMPLE_LAT_EOW_C: cover property ($fell(busy) && $past(aux_lat_bound) == LAT_EOW);

  // ---- F4 / F10 : STATIC_PARAM_RANGE (TP21) -----------------------------------
  initial begin : static_param_range
    STATIC_PARAM_RANGE: assert (static_param_ok())
      else `uvm_fatal("STATIC_PARAM_RANGE", "afib_params.svh violates the 21-bit bounds (TP21)")
    STATIC_PARAM_BIAS_W: assert (SHIFT_CONV1 <= 13 && SHIFT_CONV2 <= 13 && SHIFT_CONV3 <= 13 && SHIFT_GAP == 6)
      else `uvm_fatal("STATIC_PARAM_RANGE", "shift constants out of range (TP21)")
  end

endmodule : afib_dv_bind
