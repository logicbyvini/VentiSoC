// =============================================================================
// Copyright (c) 2026 VentiSoC Project
// SPDX-License-Identifier: Apache-2.0
// =============================================================================
/*
   Interface: afib_probe_if

   Read-only white-box view of the DV hooks of vPlan Table 4, instantiated by
   `afib_dv_bind` inside `afib_target_top` and published to the UVM world as
   `virtual afib_probe_if` (config_db key "probe_vif").

   UVM classes never use hierarchical paths into the DUT (vPlan 2.4); they only
   see this interface. Every signal is an input of the clocking block
   <mon_cb> (rising edge, #1step), so the probe monitor samples the values
   the DUT flops see at that edge.

   Additional hooks beyond Table 4 (proposed for [R1] Rev. 1.2):
      rst_core_n - synchronised core reset (SPEC-12 resolution);
      proc_en    - INTER_PROC strobe, sampling point of CP1/CP3/CP5;
      clk_dp     - gated datapath clock (F16 checks).
*/
interface afib_probe_if
  import afib_pkg::*;
(
  input logic clk
);

  logic                             rst_n;
  logic                             rst_core_n;
  // Pins (protocol events for cg_protocol)
  logic                             en;
  logic                             valid_in;
  logic                             busy;
  logic                             valid_out;
  logic                             pred_out;
  // Control hooks
  state_t                           state;
  layer_e                           layer_idx;
  logic [OC_W-1:0]                  oc_idx;
  logic [SMP_CNT_W-1:0]             sample_cnt;
  logic                             win_done;
  logic                             flush_act;
  logic                             clk_gate_en;
  // Datapath hooks
  logic [DATA_WIDTH-1:0]            deser_q;
  logic                             acc_en;
  logic                             acc_clr;
  logic signed [ACC_WIDTH-1:0]      acc_q;
  logic                             proc_en;
  logic signed [ACC_WIDTH-1:0]      shifted;
  logic signed [DATA_WIDTH-1:0]     sat_q;
  logic signed [DATA_WIDTH-1:0]     relu_q;
  logic [N_CONV-1:0]                pool_vld;
  logic [ACT_WIDTH-1:0]             pool_q;
  logic [C_OUT3-1:0][GAP_WIDTH-1:0] gap_sum;
  logic signed [ACC_WIDTH-1:0]      logit;

  clocking mon_cb @(posedge clk);
    default input #1step;
    input rst_n, rst_core_n, en, valid_in, busy, valid_out, pred_out;
    input state, layer_idx, oc_idx, sample_cnt, win_done, flush_act, clk_gate_en;
    input deser_q, acc_en, acc_clr, acc_q, proc_en, shifted, sat_q, relu_q;
    input pool_vld, pool_q, gap_sum, logit;
  endclocking

endinterface : afib_probe_if
