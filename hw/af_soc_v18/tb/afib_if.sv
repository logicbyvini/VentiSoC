// =============================================================================
// Copyright (c) 2026 VentiSoC Project
// SPDX-License-Identifier: Apache-2.0
// =============================================================================
/*
   Interface: afib_if

   Pin-level interface of `afib_target_top` (vPlan Rev. 2.0 Table 7, [R1] T1).

   Timing model (vPlan Section 2.5, A1-A4):
      - All DUT inputs are synchronous to `clk` (A1). The driver updates them
        on the *falling* edge through <drv_cb>; the DUT samples on the rising
        edge. Decisions taken at the falling edge therefore see the outputs
        produced by the previous rising edge (e.g. `busy`) with no race and no
        one-cycle look-ahead problem: a byte started when `drv_cb.busy == 0` is
        guaranteed to find the FSM in IDLE (A4).
      - The monitor samples everything on the rising edge with #1step input
        skew through <mon_cb>, i.e. exactly the values the DUT flops see.

   Reset:
      `rst_n` is a variable driven procedurally: power-on reset by the top
      module, injected resets (TP13) by <afib_driver>. Asynchronous assertion,
      release is synchronised inside the DUT (2 flops, SPEC-12).

   No assertions live here: all SVA are in `afib_dv_bind` (vPlan Section 6.2).
*/
interface afib_if (input logic clk);

  logic rst_n;
  // DUT inputs (driver)
  logic en;
  logic valid_in;
  logic data_in;
  // DUT outputs (monitor)
  logic valid_out;
  logic pred_out;
  logic busy;

  // Clocking block: driver, falling edge (see header).
  clocking drv_cb @(negedge clk);
    default input #1step output #0;
    output en, valid_in, data_in;
    input  busy, valid_out, rst_n;
  endclocking

  // Clocking block: passive monitor, rising edge.
  clocking mon_cb @(posedge clk);
    default input #1step;
    input rst_n, en, valid_in, data_in, valid_out, pred_out, busy;
  endclocking

  modport drv_mp (clocking drv_cb, output rst_n, input clk);
  modport mon_mp (clocking mon_cb, input clk);

endinterface : afib_if
