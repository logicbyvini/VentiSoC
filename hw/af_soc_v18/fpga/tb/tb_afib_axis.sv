// =============================================================================
// Copyright (c) 2026 VentiSoC Project
// SPDX-License-Identifier: Apache-2.0
// =============================================================================
// tb_afib_axis: self-checking testbench of afib_axis_top / afib_axis_wrapper.
//   - Streams every window of <VEC_DIR>/stimulus_ecg_int8.hex (4 INT8 per beat)
//     with random tvalid gaps; random tready backpressure on m_axis.
//   - Checks tdata[0] (pred) against <VEC_DIR>/expected_outputs.hex and, through
//     a simulation-only hierarchical probe, the core's 21-bit logit against
//     <VEC_DIR>/win_NNN/cp8_logit.hex (bit-exact with simulate_asic_bit_true).
//   - Directed framing cases: early tlast (error result + resync, then the next
//     window must be correct) and missing tlast (result flagged, pred correct).
// Plusargs: +VEC_DIR=<dir> +NWIN=<n> +SEED=<n> +GAP_PCT=<0..100> +BP_PCT=<0..100>
// Prints "TB_AXIS PASS" / "TB_AXIS FAIL".
// =============================================================================
`timescale 1ns / 1ps
module tb_afib_axis;

  localparam int NS = 1500, NB = 375, MAXW = 64;

  logic        aclk = 1'b0;
  logic        aresetn = 1'b0;
  logic [31:0] s_tdata = '0;
  logic        s_tvalid = 1'b0, s_tlast = 1'b0, s_tready;
  logic [31:0] m_tdata;
  logic        m_tvalid, m_tlast, m_tready = 1'b0;

  always #5 aclk = ~aclk;   // clock period is irrelevant for the cycle-based check

  afib_axis_top dut (
    .aclk(aclk), .aresetn(aresetn),
    .s_axis_tdata(s_tdata), .s_axis_tvalid(s_tvalid), .s_axis_tlast(s_tlast), .s_axis_tready(s_tready),
    .m_axis_tdata(m_tdata), .m_axis_tvalid(m_tvalid), .m_axis_tlast(m_tlast), .m_axis_tready(m_tready)
  );

  logic [7:0]  stim [0:MAXW*NS-1];
  logic [0:0]  exp_pred [0:MAXW-1];
  logic [20:0] exp_logit [0:MAXW-1];
  logic [20:0] tmp_logit [0:0];

  string vec_dir;
  int    nwin, seed, gap_pct, bp_pct;
  int    errors = 0, checked = 0;
  int    cyc_min = 32'h7fffffff, cyc_max = 0;

  // Result side: random backpressure, compares every result against the queue.
  typedef struct { int win; bit exp_err; } exp_t;
  exp_t exp_q[$];
  logic [20:0] logit_at_vo [$];

  // Simulation-only probe of the core's FC accumulator at valid_out (DV hook net `logit`).
  always @(posedge aclk)
    if (dut.u_wrapper.u_core.valid_out) logit_at_vo.push_back(dut.u_wrapper.u_core.logit);

  // Latency decomposition (core pins only, Spec Table 13 convention):
  //   span   = first byte-start edge (IDLE && en && valid_in) .. TX_OUT edge, inclusive
  //   idle   = edges with busy = 0 inside the span (IDLE cycles)
  //   wakes  = IDLE edges that start a byte (1 per sample, part of the 8-cycle byte budget)
  //   host   = idle - wakes : cycles the core waited for the host (wrapper-induced)
  //   core   = span - host  : intrinsic core cycles, to compare with 239 925
  int lat_span, lat_idle, lat_wakes, lat_first = 1, lat_on = 0;
  int lat_core_min = 32'h7fffffff, lat_core_max = 0, lat_host_min = 32'h7fffffff, lat_host_max = 0;
  always @(posedge aclk) begin
    automatic logic c_busy = dut.u_wrapper.u_core.busy;
    automatic logic c_wake = !c_busy && dut.u_wrapper.u_core.en && dut.u_wrapper.u_core.valid_in;
    if (!lat_on && c_wake) begin lat_on = 1; lat_span = 0; lat_idle = 0; lat_wakes = 0; end
    if (lat_on) begin
      lat_span++;
      if (!c_busy) lat_idle++;
      if (c_wake)  lat_wakes++;
      if (dut.u_wrapper.u_core.valid_out) begin
        lat_on = 0;
        if (lat_wakes == NS) begin   // complete windows only (skips the early-tlast case)
          if (lat_first) $display("LATENCY span %0d = core %0d + host %0d (idle %0d, wakes %0d)",
                                  lat_span, lat_span - (lat_idle - lat_wakes), lat_idle - lat_wakes, lat_idle, lat_wakes);
          lat_first = 0;
          if (lat_span - (lat_idle - lat_wakes) < lat_core_min) lat_core_min = lat_span - (lat_idle - lat_wakes);
          if (lat_span - (lat_idle - lat_wakes) > lat_core_max) lat_core_max = lat_span - (lat_idle - lat_wakes);
          if (lat_idle - lat_wakes < lat_host_min) lat_host_min = lat_idle - lat_wakes;
          if (lat_idle - lat_wakes > lat_host_max) lat_host_max = lat_idle - lat_wakes;
        end
      end
    end
  end
  final $display("LATENCY summary: core %0d..%0d, host(wrapper) %0d..%0d cycles/window",
                 lat_core_min, lat_core_max, lat_host_min, lat_host_max);

  always @(posedge aclk) begin
    m_tready <= ($urandom_range(99) >= bp_pct);
    if (m_tvalid && m_tready) begin
      exp_t e;
      logic [20:0] lg;
      int cyc;
      if (exp_q.size() == 0) begin
        $display("ERROR unexpected result %08h", m_tdata); errors++;
      end else begin
        e = exp_q.pop_front();
        cyc = m_tdata[31:8];
        if (!m_tlast) begin $display("ERROR m_axis_tlast low"); errors++; end
        if (e.win < 0) begin
          // early-tlast error result: err = 1, pred = 0, no core result
          if (m_tdata[1:0] !== 2'b10) begin
            $display("ERROR early-tlast result %08h (expected err=1 pred=0)", m_tdata); errors++;
          end else $display("OK    early-tlast -> error result %08h", m_tdata);
        end else begin
          lg = (logit_at_vo.size() != 0) ? logit_at_vo.pop_front() : 'x;
          if (m_tdata[0] !== exp_pred[e.win] || m_tdata[1] !== e.exp_err || lg !== exp_logit[e.win]) begin
            $display("ERROR win %0d: pred %0d/%0d err %0d/%0d logit %0d/%0d", e.win, m_tdata[0], exp_pred[e.win],
                     m_tdata[1], e.exp_err, $signed(lg), $signed(exp_logit[e.win]));
            errors++;
          end else begin
            $display("OK    win %0d pred=%0d logit=%0d err=%0d cycles=%0d", e.win, m_tdata[0], $signed(lg), m_tdata[1], cyc);
          end
          if (!e.exp_err) begin
            if (cyc < cyc_min) cyc_min = cyc;
            if (cyc > cyc_max) cyc_max = cyc;
          end
          checked++;
        end
      end
    end
  end

  task automatic send_beat(input logic [31:0] d, input bit last);
    while ($urandom_range(99) < gap_pct) @(posedge aclk);   // tvalid gaps
    s_tdata  <= d; s_tlast <= last; s_tvalid <= 1'b1;
    @(posedge aclk);
    while (!s_tready) @(posedge aclk);
    s_tvalid <= 1'b0; s_tlast <= 1'b0; s_tdata <= 'x;
  endtask

  task automatic send_window(input int w, input bit with_tlast, input int nbeats = NB);
    for (int b = 0; b < nbeats; b++)
      send_beat({stim[w*NS+4*b+3], stim[w*NS+4*b+2], stim[w*NS+4*b+1], stim[w*NS+4*b]},
                with_tlast && (b == nbeats - 1));
  endtask

  initial begin
    if (!$value$plusargs("VEC_DIR=%s", vec_dir)) vec_dir = "tb_vectors";
    if (!$value$plusargs("NWIN=%d", nwin))       nwin = 48;
    if (!$value$plusargs("SEED=%d", seed))       seed = 1;
    if (!$value$plusargs("GAP_PCT=%d", gap_pct)) gap_pct = 30;
    if (!$value$plusargs("BP_PCT=%d", bp_pct))   bp_pct = 50;
    void'($urandom(seed));
    $readmemh({vec_dir, "/stimulus_ecg_int8.hex"}, stim);
    $readmemh({vec_dir, "/expected_outputs.hex"}, exp_pred);
    for (int w = 0; w < nwin; w++) begin
      $readmemh($sformatf("%s/win_%03d/cp8_logit.hex", vec_dir, w), tmp_logit);
      exp_logit[w] = tmp_logit[0];
    end
    $display("TB_AXIS: %0d windows from %s, seed %0d, gap %0d%%, backpressure %0d%%",
             nwin, vec_dir, seed, gap_pct, bp_pct);

    repeat (5) @(posedge aclk);
    aresetn <= 1'b1;

    // 1. All windows, normal framing.
    for (int w = 0; w < nwin; w++) begin
      exp_q.push_back('{win: w, exp_err: 1'b0});
      send_window(w, 1'b1);
    end
    // 2. Early tlast after 100 beats -> error result, core resynchronized.
    exp_q.push_back('{win: -1, exp_err: 1'b1});
    send_window(1, 1'b1, 100);
    // 3. The next window after the resync must be bit-exact again.
    exp_q.push_back('{win: 0, exp_err: 1'b0});
    send_window(0, 1'b1);
    // 4. Missing tlast on beat 375: result flagged, decision still correct.
    exp_q.push_back('{win: 1, exp_err: 1'b1});
    send_window(1, 1'b0);
    // 5. And one more clean window.
    exp_q.push_back('{win: 2, exp_err: 1'b0});
    send_window(2, 1'b1);

    fork
      wait (exp_q.size() == 0);
      begin repeat (2_000_000) @(posedge aclk); $display("ERROR timeout waiting for results"); errors++; end
    join_any
    repeat (10) @(posedge aclk);

    $display("TB_AXIS: %0d results checked, %0d errors, core cycles/window min %0d max %0d",
             checked, errors, cyc_min, cyc_max);
    if (errors == 0 && checked == nwin + 3) $display("TB_AXIS PASS");
    else                                    $display("TB_AXIS FAIL");
    $finish;
  end

endmodule
