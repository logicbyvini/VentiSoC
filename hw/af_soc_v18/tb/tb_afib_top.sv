// =============================================================================
// Copyright (c) 2026 VentiSoC Project
// SPDX-License-Identifier: Apache-2.0
// =============================================================================
/*
   Module: tb_afib_top

   Static top of the UVM testbench (vPlan Figure 1):
      - 10 MHz clock (vPlan 1.3, f_clk = 10 MHz), period overridable with
        +define+AFIB_CLK_PERIOD_NS=<ns>;
      - power-on reset (asynchronous, released between clock edges);
      - DUT `afib_target_top` on <afib_if>;
      - `bind` of <afib_dv_bind> (SVA + probe interface);
      - virtual interfaces published in uvm_config_db, run_test().
*/
`timescale 1ns/1ps

`ifndef AFIB_CLK_PERIOD_NS
  `define AFIB_CLK_PERIOD_NS 100
`endif

module tb_afib_top;

  import uvm_pkg::*;
  `include "uvm_macros.svh"
  import afib_test_pkg::*;

  localparam realtime TCLK = `AFIB_CLK_PERIOD_NS * 1ns;

  logic clk = 1'b0;
  always #(TCLK / 2) clk = ~clk;

  afib_if vif (.clk(clk));

  // Power-on reset: low at time 0 (no X on the async reset), released off-edge.
  initial begin
    vif.rst_n = 1'b0;
    #(5 * TCLK + TCLK / 4);
    vif.rst_n = 1'b1;
  end

  afib_target_top dut (
    .clk       (clk),
    .rst_n     (vif.rst_n),
    .en        (vif.en),
    .valid_in  (vif.valid_in),
    .data_in   (vif.data_in),
    .valid_out (vif.valid_out),
    .pred_out  (vif.pred_out),
    .busy      (vif.busy)
  );

  // White-box SVA and probe interface (vPlan 2.4): DV-hook nets by name.
  bind afib_target_top afib_dv_bind u_dv_bind (
    .*,
    .mac_prod (u_folded_mac.prod),
    .mac_base (u_folded_mac.acc_base)
  );

  initial begin
    uvm_config_db#(virtual afib_if)::set(null, "uvm_test_top", "vif", vif);
    uvm_config_db#(virtual afib_probe_if)::set(null, "uvm_test_top", "probe_vif", dut.u_dv_bind.u_probe);
    run_test();
  end

`ifdef AFIB_DUMP
  initial begin
    $fsdbDumpfile("afib_waves.fsdb");
    $fsdbDumpvars(0, tb_afib_top, "+all");
    $fsdbDumpSVA(0, tb_afib_top);
  end
`endif

endmodule : tb_afib_top
