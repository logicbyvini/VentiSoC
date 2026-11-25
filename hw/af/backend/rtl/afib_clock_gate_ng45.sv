// =============================================================================
// Copyright (c) 2026 VentiSoC Project
// SPDX-License-Identifier: Apache-2.0
// =============================================================================

/*
   Module: afib_clock_gate  (technology view, Nangate45 / FreePDK45)

   Backend-only replacement of frontend/rtl/afib_clock_gate.sv. Same module
   name and ports, so the verified frontend RTL is used unchanged; only the
   file list of the implementation flow selects this view.

   Why a separate view:
      The frontend hook `AFIB_ICG_CELL` instantiates the cell with TSMC pin
      names (CP/E/TE/Q). The Nangate45 integrated clock-gating cell
      CLKGATETST_X1 (clock_gating_integrated_cell: latch_posedge_precontrol)
      uses CK/E/SE/GCK, so the macro cannot be used as-is (backend issue
      BE-06). Mapping the behavioural latch + AND would produce a discrete
      latch on the clock path, which STA can only treat as a data path.

   The instance is marked dont_touch / size_only by the synthesis script; the
   behavioural model of the frontend remains the Formality reference.
*/
module afib_clock_gate (
  input  logic clk_i,
  input  logic en_i,
  input  logic test_en_i,
  output logic clk_o
);

  CLKGATETST_X1 u_icg (
    .CK  (clk_i),
    .E   (en_i),
    .SE  (test_en_i),
    .GCK (clk_o)
  );

endmodule : afib_clock_gate
