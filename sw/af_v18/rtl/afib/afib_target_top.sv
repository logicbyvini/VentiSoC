// =============================================================================
// Copyright (c) 2026 VentiSoC Project
// SPDX-License-Identifier: Apache-2.0
// =============================================================================

/*
   Module: afib_target_top

   Top level of the AFIB_ASIC_MICRO_ 1D-CNN accelerator for Atrial
   Fibrillation detection (TSMC 65nm LP MPW target). Instantiates and wires
   the four sub-units of Spec Figure 1 behind the 8-pin interface of Spec
   Table 1.

   Author:
      Vinícius Eduardo Lopes da Silva

   Function:
      For every 1500-sample window (25 s at 60 Hz, z-scored and INT8
      quantized off-chip by the host, Spec 1.1) the accelerator computes

      : Conv1(1->4) -> Pool1 -> Conv2(4->8) -> Pool2 -> Conv3(8->16) -> Pool3
      :   -> GAP(55, >>6) -> FC(16->1) -> pred = (logit >= 0)

      bit-exactly with `afib_export_ext/afib_golden.py` (F8), on a single
      folded 8x8 MAC, and raises `valid_out` once with the result.

   Interface Protocol (host side):
      1. Release `rst_n` and wait at least 2 `clk` cycles (reset synchronizer,
         SPEC-12).
      2. Hold `en` = 1. For each sample, drive 8 bits MSB first on `data_in`
         with `valid_in` = 1, synchronous to `clk`. `valid_in` may drop
         between bits (stall). Start a sample only while `busy` = 0.
      3. After the 1500th sample, `busy` stays high for the flush, GAP and FC
         phases, then `valid_out` pulses for one cycle; `pred_out` is valid in
         that cycle only (0 otherwise, Moore output).
      4. There is no frame marker (SPEC-09): a host/ASIC desynchronization is
         recovered with `rst_n`.
      All inputs are assumed synchronous to `clk` (constrained in the SDC
      with input delays); no input synchronizers are inserted because the
      bit-level `valid_in`/`data_in` alignment must be preserved.

   Pins (Spec Table 1):
      clk       - System clock (10 MHz nominal).
      rst_n     - Asynchronous active-low reset (assert async, release sync).
      en        - Module enable / wake-up.
      valid_in  - `data_in` carries a valid bit.
      data_in   - Serialized INT8 ECG sample, MSB first.
      valid_out - Inference complete (one-cycle pulse per window).
      pred_out  - Classification: 1 = AFib, 0 = Normal.
      busy      - Accelerator processing (FSM not in IDLE).

   Clocking (vPlan F16, SPEC-11):
      Two clocks from the single `clk` pin. The FSM, deserializer and output
      registers run on the free-running clock (wake-up detection and `busy`
      fall). Line buffers, MAC, pool trackers and GAP run on `clk_dp`, gated
      by <afib_clock_gate> whenever the FSM is in IDLE, i.e. more than 99 % of
      the time at f_s = 60 Hz (Spec 7.2).

   DV Hooks (vPlan Table 4):
      All hooks are plain nets of this module with the names of the vPlan, so
      `afib_dv_bind` is attached with
      : bind afib_target_top afib_dv_bind u_dv_bind (.*);
      and never needs hierarchical paths into the sub-units.

      state, layer_idx, oc_idx     - FSM state, current layer and channel.
      sample_cnt, win_done         - accepted samples, window complete.
      deser_q                      - deserializer register (CP0).
      acc_en, acc_clr, acc_q       - accumulate strobe, clear, accumulator.
      shifted, sat_q, relu_q       - requantizer stages (CP1/CP3/CP5 source).
      proc_en                      - INTER_PROC strobe (CP1/CP3/CP5 sample).
      pool_vld[3], pool_q          - pooled output strobe per layer and value.
      gap_sum[16], logit           - GAP sums (CP7), FC accumulator (CP8).
      flush_act                    - trailing flush in progress.
      clk_gate_en                  - datapath clock gated.

   Block Mapping (Spec Figure 1):
      Control FSM            - <fsm>        (u_fsm)
      Shift Register & LB    - <shift_reg>  (u_shift_reg)
      Folded MAC + ROM       - <folded_mac> (u_folded_mac): ROM is the
                               `localparam` arrays of <afib_pkg>, requantizer
                               co-located with the MAC because its output loops
                               back into the line buffers (SPEC-15).
      Output Reg             - <out_reg>    (u_out_reg)
      Datapath clock gate    - <afib_clock_gate> (u_dp_cg)
*/
module afib_target_top
  import afib_pkg::*;
(
  input  logic clk,
  input  logic rst_n,
  input  logic en,
  input  logic valid_in,
  input  logic data_in,
  output logic valid_out,
  output logic pred_out,
  output logic busy
);

  // ---------------------------------------------------------------------------
  // Group: Reset Synchronizer
  // Asynchronous assertion, synchronous de-assertion (2 flops), so that the
  // reset release meets recovery/removal timing on every flop of the core.
  // ---------------------------------------------------------------------------
  logic [1:0] rst_sync_q;
  logic       rst_core_n;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) rst_sync_q <= '0;
    else        rst_sync_q <= {rst_sync_q[0], 1'b1};
  end

  assign rst_core_n = rst_sync_q[1];

  // ---------------------------------------------------------------------------
  // Group: Static Parameter Check (vPlan TP21, STATIC_PARAM_RANGE)
  // Elaboration-time proof that the hardwired parameters cannot overflow the
  // 21-bit datapath. Constant function, no hardware generated.
  // ---------------------------------------------------------------------------
  if (!static_param_ok()) begin : gen_static_param_chk
    $fatal(1, "afib_target_top: afib_params.svh violates the 21-bit bounds (TP21)");
  end

  // ---------------------------------------------------------------------------
  // Group: DV Hooks and Interconnect
  // ---------------------------------------------------------------------------
  state_t                           state;
  layer_e                           layer_idx;
  logic [OC_W-1:0]                  oc_idx;
  logic [SMP_CNT_W-1:0]             sample_cnt;
  logic                             win_done;
  logic [DATA_WIDTH-1:0]            deser_q;
  logic                             acc_en;
  logic                             acc_clr;
  logic signed [ACC_WIDTH-1:0]      acc_q;
  logic signed [ACC_WIDTH-1:0]      shifted;
  logic signed [DATA_WIDTH-1:0]     sat_q;
  logic signed [DATA_WIDTH-1:0]     relu_q;
  logic [N_CONV-1:0]                pool_vld;
  logic [ACT_WIDTH-1:0]             pool_q;
  logic [C_OUT3-1:0][GAP_WIDTH-1:0] gap_sum;
  logic signed [ACC_WIDTH-1:0]      logit;
  logic                             flush_act;
  logic                             clk_gate_en;

  cnt_idx_t                     cnt_idx;
  logic signed [DATA_WIDTH-1:0] act;
  col1_t                        pool1_col;
  col2_t                        pool2_col;

  logic              shift_en;
  logic [N_CONV-1:0] push;
  logic              flush;
  logic              win_clr;
  logic              mac_first;
  logic              proc_en;
  logic              pool_first;
  logic              pool_last;
  logic              pred_en;
  logic              busy_d;
  logic              valid_d;
  logic              clk_dp;

  assign layer_idx = cnt_idx.layer;
  assign oc_idx    = cnt_idx.oc;
  assign logit     = acc_q;

  // ---------------------------------------------------------------------------
  // Group: Sub-unit Instances
  // ---------------------------------------------------------------------------
  fsm u_fsm (
    .clk_i         (clk),
    .rst_ni        (rst_core_n),
    .en_i          (en),
    .valid_in_i    (valid_in),
    .shift_en_o    (shift_en),
    .push_o        (push),
    .flush_o       (flush),
    .win_clr_o     (win_clr),
    .acc_clr_o     (acc_clr),
    .mac_en_o      (acc_en),
    .mac_first_o   (mac_first),
    .proc_en_o     (proc_en),
    .pool_first_o  (pool_first),
    .pool_last_o   (pool_last),
    .pred_en_o     (pred_en),
    .cnt_idx_o     (cnt_idx),
    .busy_d_o      (busy_d),
    .valid_d_o     (valid_d),
    .clk_gate_en_o (clk_gate_en),
    .state_o       (state),
    .sample_cnt_o  (sample_cnt),
    .win_done_o    (win_done),
    .flush_act_o   (flush_act)
  );

  // Datapath clock: running in every state except IDLE.
  afib_clock_gate u_dp_cg (
    .clk_i     (clk),
    .en_i      (~clk_gate_en),
    .test_en_i (1'b0),            // no scan pins on the 8-pin die
    .clk_o     (clk_dp)
  );

  shift_reg u_shift_reg (
    .clk_i       (clk),
    .clk_dp_i    (clk_dp),
    .rst_ni      (rst_core_n),
    .data_i      (data_in),
    .shift_en_i  (shift_en),
    .win_clr_i   (win_clr),
    .push_i      (push),
    .flush_i     (flush),
    .pool1_col_i (pool1_col),
    .pool2_col_i (pool2_col),
    .cnt_idx_i   (cnt_idx),
    .act_o       (act),
    .deser_o     (deser_q)
  );

  folded_mac u_folded_mac (
    .clk_i        (clk_dp),
    .rst_ni       (rst_core_n),
    .cnt_idx_i    (cnt_idx),
    .act_i        (act),
    .acc_clr_i    (acc_clr),
    .mac_en_i     (acc_en),
    .mac_first_i  (mac_first),
    .proc_en_i    (proc_en),
    .pool_first_i (pool_first),
    .pool_last_i  (pool_last),
    .gap_clr_i    (win_clr),
    .pool1_col_o  (pool1_col),
    .pool2_col_o  (pool2_col),
    .acc_o        (acc_q),
    .shifted_o    (shifted),
    .sat_o        (sat_q),
    .relu_o       (relu_q),
    .pool_vld_o   (pool_vld),
    .pool_o       (pool_q),
    .gap_sum_o    (gap_sum)
  );

  out_reg u_out_reg (
    .clk_i     (clk),
    .rst_ni    (rst_core_n),
    .acc_i     (acc_q),
    .pred_en_i (pred_en),
    .busy_d_i  (busy_d),
    .valid_d_i (valid_d),
    .pred_o    (pred_out),
    .valid_o   (valid_out),
    .busy_o    (busy)
  );

  // ---------------------------------------------------------------------------
  // Group: Top-Level Assertions (simulation / formal only)
  // The full vPlan SVA set lives in afib_dv_bind; these are the design-intent
  // checks that must hold in every environment.
  // ---------------------------------------------------------------------------
`ifndef SYNTHESIS
  default clocking cb @(posedge clk); endclocking
  default disable iff (!rst_core_n);

  // F2 / SVA_BUSY_IDLE.
  TOP_BUSY_IDLE_A: assert property (busy == (state != IDLE));
  // F12 / SVA_VALID_OUT_PULSE.
  TOP_VALID_TX_A:  assert property (valid_out |-> state == TX_OUT);
  // F7: the prediction is the inverse of the logit MSB.
  TOP_PRED_MSB_A:  assert property (valid_out |-> pred_out == ~logit[ACC_WIDTH-1]);
  // F16: the datapath writes nothing while its clock is gated.
  TOP_CG_NO_WRITE_A: assert property (clk_gate_en |-> !(acc_en || proc_en || push != '0 || win_clr));

  // F13 / SVA_RST_VALUES: deferred immediate check while the pin reset is low.
  always_comb begin : rst_values_chk
    if (!rst_n) begin
      TOP_RST_VALUES_A: assert final (state == IDLE && !busy && !valid_out && !pred_out);
    end
  end
`endif

endmodule : afib_target_top
