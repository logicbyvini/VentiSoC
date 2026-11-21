// =============================================================================
// Copyright (c) 2026 VentiSoC Project
// SPDX-License-Identifier: Apache-2.0
// =============================================================================

/*
   Module: out_reg

   Output register and binary classifier ("Output Reg", Spec Figure 1).
   Drives the three output pads `pred_out`, `valid_out` and `busy` directly
   from flip-flops: glitch-free pads, clock-to-Q output delay only, and known
   values out of reset (vPlan SVA_OUT_KNOWN, SVA_RST_VALUES).

   Author:
      Vinícius Eduardo Lopes da Silva

   Description:
      - *Classifier* (Spec 4.6, F7, SPEC-14): the exporter absorbs the clinical
        threshold into B_FC, so the decision boundary is logit = 0 and the
        prediction is the inverted sign bit of the 21-bit FC accumulator,
        `pred = ~acc[20]` (logit >= 0, including 0, -> AFib). No comparator.
      - *Moore outputs* (Spec 5, Figure 2 "unlabeled outputs imply logic 0";
        vPlan F12, SVA_PRED_QUAL): all three outputs are the registered
        versions of FSM next-state decodes, so they are aligned with the FSM
        state register:
        : busy      = (state != IDLE)
        : valid_out = (state == TX_OUT)                 one cycle per window
        : pred_out  = (state == TX_OUT) & ~logit[20]    0 in every other state
        `pred_en_i` is high exactly in the INTER_PROC cycle that precedes
        TX_OUT, while `acc_i` holds the final logit.

   Clocking:
      Free-running clock: `busy` must fall when the FSM enters IDLE, where the
      datapath clock is already stopped.

   Ports:
      clk_i     - Free-running system clock.
      rst_ni    - Asynchronous active-low reset.
      acc_i     - FC accumulator (logit), INT21.
      pred_en_i - The logit is final this cycle (`shift_val`).
      busy_d_i  - Next value of `busy_o`.
      valid_d_i - Next value of `valid_o`.
      pred_o    - Classification: 1 = AFib, 0 = Normal (valid with `valid_o`).
      valid_o   - Inference complete (one-cycle pulse per window).
      busy_o    - Accelerator processing.
*/
module out_reg
  import afib_pkg::*;
(
  input  logic                        clk_i,
  input  logic                        rst_ni,
  input  logic signed [ACC_WIDTH-1:0] acc_i,
  input  logic                        pred_en_i,
  input  logic                        busy_d_i,
  input  logic                        valid_d_i,
  output logic                        pred_o,
  output logic                        valid_o,
  output logic                        busy_o
);

  logic pred_q, valid_q, busy_q;

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      pred_q  <= 1'b0;
      valid_q <= 1'b0;
      busy_q  <= 1'b0;
    end else begin
      pred_q  <= pred_en_i & ~acc_i[ACC_WIDTH-1];   // F7: inverse of the MSB
      valid_q <= valid_d_i;
      busy_q  <= busy_d_i;
    end
  end

  assign pred_o  = pred_q;
  assign valid_o = valid_q;
  assign busy_o  = busy_q;

`ifndef SYNTHESIS
  default clocking cb @(posedge clk_i); endclocking
  default disable iff (!rst_ni);

  // The classification strobe always comes with the TX_OUT request.
  OR_PRED_EN_VALID_A: assert property (pred_en_i |-> valid_d_i);
  // F12: valid_out is a single-cycle pulse and is always qualified by busy.
  OR_VALID_PULSE_A:   assert property (valid_o |=> !valid_o);
  OR_VALID_BUSY_A:    assert property (valid_o |-> busy_o);
  // SVA_PRED_QUAL: pred_out is 0 outside valid_out.
  OR_PRED_QUAL_A:     assert property (!valid_o |-> !pred_o);
  // SVA_OUT_KNOWN.
  OR_OUT_KNOWN_A:     assert property (!$isunknown({busy_o, valid_o, pred_o}));

  OR_PRED_AFIB_C:   cover property (valid_o &&  pred_o);
  OR_PRED_NORMAL_C: cover property (valid_o && !pred_o);
`endif

endmodule : out_reg
