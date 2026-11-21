// =============================================================================
// Copyright (c) 2026 VentiSoC Project
// SPDX-License-Identifier: Apache-2.0
// =============================================================================
/*
   Module: afib_axis_wrapper

   AXI4-Stream encapsulation of the unmodified AFib accelerator core
   (`afib_target_top`, Spec Table 1) for the FPGA prototype (Basys 3 +
   NEORV32 SLINK). The core is instantiated as-is; this wrapper is the "host"
   of Spec 1.1 step 5 (serialization + sample counting) in hardware.

   Single clock domain (`aclk`), `aresetn` active low.

   s_axis (ECG input, 32 bit):
      tdata[8k+7:8k] = INT8 sample 4*beat+k (little endian, k = 0..3),
      375 beats per 1500-sample window, tlast on beat 375.
      tready is high only while the wrapper can take a new word: not while
      a word is being serialized, not while the core is still working on the
      window's tail, and not while a result is waiting on m_axis
      (so window n+1 never starts before result n was read).

   m_axis (result, 32 bit, one beat per window, tlast = 1):
      tdata[0]     pred_out (1 = AFib, 0 = Normal)
      tdata[1]     framing error (tlast early or missing)
      tdata[7:2]   0
      tdata[31:8]  core cycles, first beat of the window accepted -> valid_out (saturating)

   Framing (Spec 3.4, SPEC-09: implicit framing, rst_n resynchronizes):
      - tlast before beat 375: the beat is dropped, the core is reset
        (resynchronized) and an error result (tdata[1] = 1, pred 0) is emitted.
      - beat 375 without tlast: the window is still processed (the core counts
        samples) and its result carries tdata[1] = 1.

   Serial protocol towards the core (Spec 3.3, P1..P5):
      `en` is held high after reset. A byte starts only when `busy` = 0, and is
      sent as 8 consecutive cycles with valid_in = 1, MSB first. All core
      inputs are driven from rising-edge flops of `aclk` and captured by the
      core on the next rising edge. NOTE (approved interface deviation, Spec
      3.1): the ASIC spec has the host launching on the falling edge; here
      the host is a same-edge synchronous master. Cycle semantics are identical.
      After any (re)set the wrapper waits RST_WAIT (>= 4, Spec 8.2) cycles.
*/
module afib_axis_wrapper #(
  parameter int unsigned RST_WAIT = 8      // cycles after core reset release (Spec 8.2: >= 4)
) (
  input  logic        aclk,
  input  logic        aresetn,
  // ECG samples
  input  logic [31:0] s_axis_tdata,
  input  logic        s_axis_tvalid,
  input  logic        s_axis_tlast,
  output logic        s_axis_tready,
  // Result
  output logic [31:0] m_axis_tdata,
  output logic        m_axis_tvalid,
  output logic        m_axis_tlast,
  input  logic        m_axis_tready
);

  localparam int unsigned N_BEATS = 1500 / 4;   // 375
  localparam int unsigned CYC_W   = 24;

  typedef enum logic [2:0] {S_RST, S_IDLE, S_CHECK, S_SEND, S_WAITRES, S_RESYNC} st_t;
  st_t st_q;

  logic [31:0]          word_q;
  logic [1:0]           byte_q;        // byte of word_q being sent
  logic [3:0]           bit_q;         // bits already presented in S_SEND (1..8)
  logic [8:0]           beat_q;        // beats accepted in this window (0..374)
  logic                 last_beat_q;   // word_q is the window's 375th beat
  logic                 err_q;         // sticky framing error of this window
  logic [4:0]           wait_q;
  logic                 core_rst_q;    // 1 = hold core in reset (resync)
  logic                 cyc_run_q;
  logic [CYC_W-1:0]     cyc_q;

  logic                 en_q, vin_q, din_q;
  logic                 c_valid_out, c_pred_out, c_busy;

  logic                 out_full_q;
  logic [31:0]          out_data_q;

  wire core_rst_n = aresetn & ~core_rst_q;
  wire s_hs       = s_axis_tvalid & s_axis_tready;
  wire [7:0] cur_byte = word_q[8*byte_q +: 8];

  assign s_axis_tready = (st_q == S_IDLE) && !out_full_q;
  assign m_axis_tvalid = out_full_q;
  assign m_axis_tdata  = out_data_q;
  assign m_axis_tlast  = 1'b1;

  // ---------------------------------------------------------------------------
  // Unmodified accelerator core
  // ---------------------------------------------------------------------------
  afib_target_top u_core (
    .clk       (aclk),
    .rst_n     (core_rst_n),
    .en        (en_q),
    .valid_in  (vin_q),
    .data_in   (din_q),
    .valid_out (c_valid_out),
    .pred_out  (c_pred_out),
    .busy      (c_busy)
  );

  // ---------------------------------------------------------------------------
  // Host FSM
  // ---------------------------------------------------------------------------
  always_ff @(posedge aclk or negedge aresetn) begin
    if (!aresetn) begin
      st_q        <= S_RST;
      word_q      <= '0;
      byte_q      <= '0;
      bit_q       <= '0;
      beat_q      <= '0;
      last_beat_q <= 1'b0;
      err_q       <= 1'b0;
      wait_q      <= '0;
      core_rst_q  <= 1'b0;
      cyc_run_q   <= 1'b0;
      cyc_q       <= '0;
      en_q        <= 1'b0;
      vin_q       <= 1'b0;
      din_q       <= 1'b0;
      out_full_q  <= 1'b0;
      out_data_q  <= '0;
    end else begin
      // Cycle counter: first beat accepted -> valid_out, saturating.
      if (cyc_run_q && (cyc_q != {CYC_W{1'b1}})) cyc_q <= cyc_q + 1'b1;

      // Result capture (valid_out is a one-cycle pulse that cannot be stalled;
      // out_full_q is always 0 here because tready is low while it is 1).
      if (c_valid_out) begin
        out_full_q  <= 1'b1;
        out_data_q  <= {cyc_q, 6'b0, err_q, c_pred_out};
        cyc_run_q   <= 1'b0;
        err_q       <= 1'b0;
      end else if (out_full_q && m_axis_tready) begin
        out_full_q  <= 1'b0;
      end

      case (st_q)
        // Wait RST_WAIT cycles after (re)set before the first byte.
        S_RST: begin
          en_q  <= 1'b0;
          vin_q <= 1'b0;
          if (wait_q == RST_WAIT[4:0]) begin
            wait_q <= '0;
            en_q   <= 1'b1;
            st_q   <= S_IDLE;
          end else begin
            wait_q <= wait_q + 1'b1;
          end
        end

        S_IDLE: begin
          if (s_hs) begin
            if (s_axis_tlast && (beat_q != N_BEATS - 1)) begin
              // Early tlast: drop beat, resynchronize the core, report error.
              out_full_q  <= 1'b1;
              out_data_q  <= {cyc_q, 6'b0, 1'b1, 1'b0};
              cyc_run_q   <= 1'b0;
              err_q       <= 1'b0;
              beat_q      <= '0;
              core_rst_q  <= 1'b1;
              wait_q      <= '0;
              st_q        <= S_RESYNC;
            end else begin
              word_q      <= s_axis_tdata;
              byte_q      <= '0;
              last_beat_q <= (beat_q == N_BEATS - 1);
              if ((beat_q == N_BEATS - 1) && !s_axis_tlast) err_q <= 1'b1;  // missing tlast
              beat_q      <= (beat_q == N_BEATS - 1) ? '0 : beat_q + 1'b1;
              if (beat_q == 0) begin
                cyc_q     <= '0;
                cyc_run_q <= 1'b1;
              end
              st_q        <= S_CHECK;
            end
          end
        end

        // Start a byte only with the core idle (P4). busy is a flop that
        // mirrors the core state, so busy = 0 here means IDLE now and IDLE
        // on the next edge (valid_in is low).
        S_CHECK: begin
          if (!c_busy) begin
            vin_q <= 1'b1;
            din_q <= cur_byte[7];          // bit 7, captured in IDLE (P1)
            bit_q <= 4'd1;
            st_q  <= S_SEND;
          end
        end

        S_SEND: begin
          if (bit_q != 4'd8) begin
            din_q <= cur_byte[7 - bit_q[2:0]];
            bit_q <= bit_q + 1'b1;
          end else begin
            // Bit 0 is captured on this edge (P5); busy is valid from the next one.
            vin_q <= 1'b0;
            if (byte_q != 2'd3) begin
              byte_q <= byte_q + 1'b1;
              st_q   <= S_CHECK;
            end else if (last_beat_q) begin
              st_q   <= S_WAITRES;
            end else begin
              st_q   <= S_IDLE;
            end
          end
        end

        // 1500th sample sent: wait for the window result (flush + FC + TX_OUT).
        S_WAITRES: begin
          if (c_valid_out) st_q <= S_IDLE;
        end

        // Hold the core in reset a few cycles, then wait RST_WAIT (S_RST).
        S_RESYNC: begin
          en_q  <= 1'b0;
          vin_q <= 1'b0;
          if (wait_q == 5'd3) begin
            core_rst_q <= 1'b0;
            wait_q     <= '0;
            st_q       <= S_RST;
          end else begin
            wait_q <= wait_q + 1'b1;
          end
        end

        default: st_q <= S_RST;
      endcase
    end
  end

endmodule : afib_axis_wrapper
