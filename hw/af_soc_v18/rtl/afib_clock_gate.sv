// =============================================================================
// Copyright (c) 2026 VentiSoC Project
// SPDX-License-Identifier: Apache-2.0
// =============================================================================

/*
   Module: afib_clock_gate

   Integrated clock-gating (ICG) wrapper for the datapath clock domain
   (vPlan F16, issue SPEC-11).

   Author:
      Vinícius Eduardo Lopes da Silva

   Description:
      Latch-based, glitch-free AND gate: the enable is captured by a latch
      that is transparent while `clk_i` is low, so `clk_o` can only change on
      the rising edge of `clk_i`. This is the standard behavioural model of a
      library ICG (e.g. TSMC `CKLNQD*`) and the same structure as the generic
      OpenTitan `prim_clock_gating`.

      For implementation the behavioural body must be replaced by the
      technology cell: define `AFIB_ICG_CELL` with the library cell name, or
      let the synthesis tool map the latch + AND (Design Compiler / Genus
      recognise this template as an ICG). The latch output must never be
      timed as a data path; the SDC declares `clk_o` as a generated clock.

   Ports:
      clk_i     - Free-running clock.
      en_i      - Clock enable, must come from flops on `clk_i`.
      test_en_i - DFT override (scan shift); tied low on this 8-pin die.
      clk_o     - Gated clock.
*/
module afib_clock_gate (
  input  logic clk_i,
  input  logic en_i,
  input  logic test_en_i,
  output logic clk_o
);

`ifdef AFIB_ICG_CELL
  `AFIB_ICG_CELL u_icg (.CP(clk_i), .E(en_i), .TE(test_en_i), .Q(clk_o));
`else
  logic en_latch;

  // Transparent-low latch: en_latch is stable while clk_i is high.
  always_latch begin
    if (!clk_i) en_latch = en_i | test_en_i;
  end

  assign clk_o = clk_i & en_latch;
`endif

endmodule : afib_clock_gate
