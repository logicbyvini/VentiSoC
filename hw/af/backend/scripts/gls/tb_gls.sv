// =============================================================================
// Copyright (c) 2026 VentiSoC Project
// SPDX-License-Identifier: Apache-2.0
// =============================================================================
//
// tb_gls - directed gate-level testbench of afib_target_top (post-layout).
//
// The UVM environment of the frontend binds to internal RTL nets
// (afib_dv_bind) and therefore cannot run on a netlist. This testbench drives
// only the 8 pins, exactly as the host of Spec 3:
//   - 10 MHz clock, inputs launched on the FALLING edge (Spec 3.1)
//   - rst_n released, >= 4 cycles before the first byte (Spec 8.2)
//   - per sample: wait busy == 0, then 8 bits MSB first with valid_in = 1
//   - after 1500 samples: wait valid_out, compare pred_out with cp9_pred.hex
// Golden vectors: <VEC_DIR>/win_NNN/{in.hex, cp9_pred.hex, meta.json}
// (exported by afib_export_ext/export_weights.py, bit-true model).
//
// Plusargs: +VEC_DIR=<dir> +NWIN=<n> [+SAIF_WIN=<k>]  (SDF annotated by vcs -sdf)
// =============================================================================
`timescale 1ns/1ps

module tb_gls;

  localparam real TCLK      = 100.0;   // 10 MHz
  localparam int  N_SAMPLES = 1500;
  localparam int  TIMEOUT   = 300000;  // cycles per window (budget 239 925)

  logic clk = 1'b0, rst_n = 1'b1, en = 1'b0, valid_in = 1'b0, data_in = 1'b0;
  wire  valid_out, pred_out, busy;

  afib_target_top dut (
    .clk(clk), .rst_n(rst_n), .en(en), .valid_in(valid_in), .data_in(data_in),
    .valid_out(valid_out), .pred_out(pred_out), .busy(busy)
  );

  always #(TCLK/2) clk = ~clk;

  logic [7:0] smp [0:N_SAMPLES-1];
  logic [0:0] exp_pred [0:0];
  string      vec_dir;
  int         nwin, saif_win, n_pass, n_fail;
  longint     cyc;

  always @(posedge clk) cyc <= cyc + 1;

  // Watchdog: an X/Z on a status output after reset would otherwise hang the
  // busy-wait of send_byte forever.
  always @(negedge clk) if (rst_n && cyc > 20 && $isunknown({busy, valid_out, pred_out})) begin
    $display("GLS FATAL: X/Z on outputs at t=%0t (busy=%b valid_out=%b pred_out=%b)",
             $time, busy, valid_out, pred_out);
    $finish;
  end

  // One byte, MSB first, launched on falling edges (Spec P1..P5).
  task automatic send_byte(input logic [7:0] b);
    // Spec P4: start only when busy = 0 (sampled away from the active edge).
    do @(negedge clk); while (busy !== 1'b0);
    for (int i = 7; i >= 0; i--) begin
      en <= 1'b1; valid_in <= 1'b1; data_in <= b[i];
      @(negedge clk);
    end
    valid_in <= 1'b0; data_in <= 1'b0;
  endtask

  task automatic run_window(input int w);
    string  d;
    longint t0, t_last;
    int     k;
    d = $sformatf("%s/win_%03d", vec_dir, w);
    $readmemh({d, "/in.hex"}, smp);
    $readmemh({d, "/cp9_pred.hex"}, exp_pred);
    if (w == saif_win) begin
      $set_gate_level_monitoring("rtl_on");
      $set_toggle_region(tb_gls.dut);
      $toggle_start();
    end
    t0 = cyc;
    for (int s = 0; s < N_SAMPLES; s++) begin
      send_byte(smp[s]);
      if (s % 250 == 249) $display("GLS INFO  win_%03d: %0d samples sent, t=%0t", w, s + 1, $time);
    end
    t_last = cyc;
    k = 0;
    while (valid_out !== 1'b1 && k < TIMEOUT) begin @(negedge clk); k++; end
    if (w == saif_win) begin
      $toggle_stop();
      $toggle_report("afib_window.saif", 1.0e-9, "tb_gls.dut");
    end
    if (valid_out !== 1'b1) begin
      $display("GLS FAIL win_%03d: timeout waiting for valid_out", w);
      n_fail++;
    end else if (pred_out !== exp_pred[0]) begin
      $display("GLS FAIL win_%03d: pred_out=%b expected=%b", w, pred_out, exp_pred[0]);
      n_fail++;
    end else begin
      $display("GLS PASS win_%03d: pred_out=%b  window=%0d cycles  end-of-window latency=%0d cycles",
               w, pred_out, cyc - t0, cyc - t_last);
      n_pass++;
    end
    @(negedge clk);
    if (valid_out !== 1'b0) begin
      $display("GLS FAIL win_%03d: valid_out longer than one cycle (F12)", w);
      n_fail++;
    end
  endtask

  initial begin
    if (!$value$plusargs("VEC_DIR=%s", vec_dir)) vec_dir = "vectors";
    if (!$value$plusargs("NWIN=%d", nwin))       nwin = 1;
    if (!$value$plusargs("SAIF_WIN=%d", saif_win)) saif_win = -1;
    cyc = 0; n_pass = 0; n_fail = 0;
    // Reset: asynchronous assertion with an explicit 1->0 edge (power-on),
    // release on a falling edge, then wait 8 cycles (Spec 8.2).
    #10 rst_n = 1'b0;
    repeat (5) @(negedge clk);
    rst_n <= 1'b1;
    repeat (8) @(negedge clk);
    if (busy !== 1'b0 || valid_out !== 1'b0 || pred_out !== 1'b0) begin
      $display("GLS FAIL: outputs not at reset values after reset release (F13)");
      n_fail++;
    end
    for (int w = 0; w < nwin; w++) run_window(w);
    $display("GLS SUMMARY: %0d windows, %0d PASS, %0d FAIL", nwin, n_pass, n_fail);
    if (n_fail == 0) $display("GLS RESULT: PASSED"); else $display("GLS RESULT: FAILED");
    $finish;
  end

endmodule
