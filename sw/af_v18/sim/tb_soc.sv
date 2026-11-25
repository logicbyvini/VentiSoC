// =============================================================================
// Copyright (c) 2026 VentiSoC Project
// SPDX-License-Identifier: Apache-2.0
// =============================================================================
// tb_soc: full-SoC co-simulation (xsim) of soc_top with the real firmware image.
//   - 100 MHz board clock, btnC reset pulse.
//   - The firmware detects the simulation through NEORV32 SYSINFO (SOC[31]) and
//     only then reads the GPIO straps driven here on sw[15:14] (on the board the
//     switches are ignored):
//       SIM_FULL=1     -> sw[15] = 1: all 32 windows, UART0 1 Mbaud
//       SIM_UART115K=1 -> sw[14] = 1: 1 window, UART0 115200 (board UART path)
//       neither        -> quick: first 4 windows (incl. both 06995), 1 Mbaud
//   - UART receiver on RsTx (8N1 at the matching baud) prints every line and writes it to
//     uart0_log.txt in the simulation run directory.
//   - Ends on "RESULT: PASS" / "RESULT: FAIL" or after TIMEOUT_MS of
//     simulated time, printing "COSIM PASS" or "COSIM FAIL".
// Defines: SIM_FULL=<0|1>  SIM_UART115K=<0|1>  TIMEOUT_MS=<n>
// =============================================================================
`timescale 1ns / 1ps
`ifndef SIM_FULL
  `define SIM_FULL 0
`endif
`ifndef SIM_UART115K
  `define SIM_UART115K 0
`endif
`ifndef TIMEOUT_MS
  `define TIMEOUT_MS 400
`endif

module tb_soc;

  localparam real BIT_NS = (`SIM_UART115K != 0) ? (1.0e9 / 115200.0) : (1.0e9 / 1000000.0);

  logic        clk = 1'b0;
  logic        btnC = 1'b1;
  logic        RsRx = 1'b1;
  wire         RsTx;
  logic [15:0] sw = {(`SIM_FULL != 0), (`SIM_UART115K != 0), 14'b0};
  wire  [15:0] led;

  always #5 clk = ~clk;   // 100 MHz

  soc_top dut (.clk(clk), .btnC(btnC), .RsRx(RsRx), .RsTx(RsTx), .sw(sw), .led(led));

  integer fd;
  string  line = "";
  bit     done = 0, pass = 0;

  initial begin
    fd = $fopen("uart0_log.txt", "w");
    #200;
    btnC = 1'b0;
  end

  // UART receiver, 8N1, LSB first.
  initial begin : uart_rx
    byte c;
    forever begin
      @(negedge RsTx);
      #(BIT_NS * 1.5);
      for (int i = 0; i < 8; i++) begin
        c[i] = RsTx;
        #(BIT_NS);
      end
      if (c == 8'h0A) begin
        $display("[UART] %s", line);
        $fdisplay(fd, "%s", line);
        $fflush(fd);
        if (line.len() >= 12 && line.substr(0, 11) == "RESULT: PASS") begin pass = 1; done = 1; end
        if (line.len() >= 12 && line.substr(0, 11) == "RESULT: FAIL") begin pass = 0; done = 1; end
        line = "";
      end else if (c != 8'h0D) begin
        line = {line, string'(c)};
      end
    end
  end

  initial begin
    fork
      wait (done);
      #(`TIMEOUT_MS * 1.0e6);
    join_any
    #(BIT_NS * 20);
    $display("LEDs at end: %b (LD1 PASS=%b, LD2 FAIL=%b, LD15..8 windows=%0d)", led, led[1], led[2], led[15:8]);
    if (done && pass && led[1] && !led[2]) $display("COSIM PASS");
    else begin
      if (!done) $display("ERROR: timeout after %0d ms of simulated time", `TIMEOUT_MS);
      $display("COSIM FAIL");
    end
    $fclose(fd);
    $finish;
  end

endmodule
