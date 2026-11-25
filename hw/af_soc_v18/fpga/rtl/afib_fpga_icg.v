// =============================================================================
// Copyright (c) 2026 VentiSoC Project
// SPDX-License-Identifier: Apache-2.0
// =============================================================================
// Module: afib_fpga_icg
//   FPGA technology view of the datapath clock gate. Plugged into the
//   unmodified core through its existing hook (rtl/afib_clock_gate.sv):
//     `ifdef AFIB_ICG_CELL  `AFIB_ICG_CELL u_icg (.CP(), .E(), .TE(), .Q());
//   by defining AFIB_ICG_CELL=afib_fpga_icg at synthesis only (build.tcl).
//   Same role as the library ICG view used by the ASIC backend (Spec 11.1).
//   BUFGCE is the glitch-free 7-series global clock enable buffer (CE is
//   synchronous to I), i.e. the FPGA equivalent of a latch-based ICG.
// =============================================================================
`timescale 1ns / 1ps
module afib_fpga_icg (
  input  wire CP,   // free-running clock
  input  wire E,    // enable (from flops on CP)
  input  wire TE,   // test enable (tied 0 by the core)
  output wire Q     // gated clock
);
  BUFGCE u_bufgce (.I(CP), .CE(E | TE), .O(Q));
endmodule
