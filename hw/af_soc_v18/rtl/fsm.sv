// =============================================================================
// Copyright (c) 2026 VentiSoC Project
// SPDX-License-Identifier: Apache-2.0
// =============================================================================

/*
   Module: fsm

   Master control FSM of the accelerator ("Control FSM", Spec Figure 1 and
   Section 5). It schedules the whole 3-layer CNN, the GAP and the FC on the
   single folded MAC, streaming: every incoming sample advances the network as
   far as the data dependencies allow (depth-first cascade), so no feature map
   is stored beyond the K = 5 line buffers.

   Author:
      Vinícius Eduardo Lopes da Silva

   States (Spec Table 3, completed per vPlan SPEC-04):
      IDLE       - busy = 0, accumulator zero, datapath clock gated.
                   Waits for `en && valid_in`; with <afib_pkg::MSB_ON_WAKE>
                   that cycle already captures bit 7 (SPEC-01).
      SHIFT_IN   - Captures the remaining bits MSB first. A low `valid_in`
                   stalls the byte (SPEC-02). On the LSB the byte is pushed
                   into LB1.
      MAC_CALC   - C_in x K product cycles of one output value
                   (Conv1: 5, Conv2: 20, Conv3: 40, FC: 16; SPEC-05).
      INTER_PROC - Shift / saturation / ReLU / MaxPool / GAP update of one
                   output channel; then next channel, cascade to the next
                   layer, or end of the sample event.
      FLUSH      - Pushes one zero column into LB[l] (Spec 4.1, F9);
                   FLUSH_CYCLES per layer once the window is complete.
      TX_OUT     - valid_out = 1 for one cycle, window state cleared (F12, F14).

   Arcs (complete list, SPEC-04):
      : IDLE       -> SHIFT_IN    en && valid_in
      : SHIFT_IN   -> SHIFT_IN    byte incomplete (or stalled)
      : SHIFT_IN   -> MAC_CALC    byte complete, LB1 warm (>= 3 pushes)
      : SHIFT_IN   -> IDLE        byte complete, LB1 warming up (samples 1, 2)
      : MAC_CALC   -> MAC_CALC    MAC count < C_in*K
      : MAC_CALC   -> INTER_PROC  MAC count = C_in*K
      : INTER_PROC -> MAC_CALC    next channel / cascade layer / start of FC
      : INTER_PROC -> IDLE        event done, window not complete (win_done = 0)
      : INTER_PROC -> FLUSH       event done, window complete, flush pending
      : INTER_PROC -> TX_OUT      FC done (win_done = 1)
      : FLUSH      -> MAC_CALC    zero column produced a position
      : FLUSH      -> FLUSH       (only if a layer were still warming up)
      : TX_OUT     -> IDLE        always (1 cycle)

   Scheduling rules (bit-exact with `afib_export_ext/sched_model.py`):
      - Layer l produces position p after its (p + PAD + 1)-th push; the 2
        leading pad zeros come from the cleared line buffer.
      - Every 3rd position of layer l completes a pool window; its column is
        pushed into LB[l+1] (l < 3) or added to the GAP (l = 3).
      - After sample 1500 the FSM flushes Conv1, Conv2, Conv3 in this order,
        2 zero pushes each, every push cascading as above.
      - SPEC-18: the flush positions Conv2 498-499 and Conv3 165 *are*
        computed (CP3/CP5 hooks see them) but never close a pool window, so
        they are discarded by the pool phase (ceil_mode = False, F6) and never
        raise `pool_vld`.
      - Then 16 FC MAC cycles, INTER_PROC (classification), TX_OUT.

   Host inputs (SPEC-09, SPEC-10, F15):
      - A window is the 1500 accepted samples since reset or the last TX_OUT.
      - `en` is sampled only in IDLE: it gates the acceptance of a new byte.
        Dropping `en` mid-window keeps the window state; the event in progress
        completes. `valid_in` is ignored in MAC_CALC, INTER_PROC, FLUSH and
        TX_OUT.

   Latency (F17): `busy` high time <= <afib_pkg::MAX_SAMPLE_CYC> (855) per
   sample and <= <afib_pkg::MAX_EOW_CYC> after the last sample.

   Ports:
      clk_i         - Free-running system clock.
      rst_ni        - Asynchronous active-low reset.
      en_i          - Module enable / wake-up.
      valid_in_i    - Serial bit valid.
      shift_en_o    - Deserializer shift enable.
      push_o        - Line-buffer push, one-hot per layer.
      flush_o       - Pushed column is a zero-flush column.
      win_clr_o     - Window clear (line buffers, GAP).
      acc_clr_o     - Accumulator clear (before every output and entering IDLE).
      mac_en_o      - MAC enable (`acc_en`).
      mac_first_o   - First MAC of an output (bias preload).
      proc_en_o     - INTER_PROC strobe (requant / pool / GAP).
      pool_first_o  - Current conv position opens a pool window.
      pool_last_o   - Current conv position closes a pool window.
      pred_en_o     - Classification strobe (`shift_val`, Spec Figure 1).
      cnt_idx_o     - Control word to the ROM / operand muxes (`count_idx`).
      busy_d_o      - Next value of `busy` (registered in <out_reg>).
      valid_d_o     - Next value of `valid_out` (registered in <out_reg>).
      clk_gate_en_o - DV hook `clk_gate_en`: datapath clock is gated (IDLE).
      state_o       - DV hook `state`.
      sample_cnt_o  - DV hook `sample_cnt`.
      win_done_o    - DV hook `win_done`: all 1500 samples accepted.
      flush_act_o   - DV hook `flush_act`: trailing flush phase in progress.
*/
module fsm
  import afib_pkg::*;
(
  input  logic                 clk_i,
  input  logic                 rst_ni,
  input  logic                 en_i,
  input  logic                 valid_in_i,
  // Datapath control
  output logic                 shift_en_o,
  output logic [N_CONV-1:0]    push_o,
  output logic                 flush_o,
  output logic                 win_clr_o,
  output logic                 acc_clr_o,
  output logic                 mac_en_o,
  output logic                 mac_first_o,
  output logic                 proc_en_o,
  output logic                 pool_first_o,
  output logic                 pool_last_o,
  output logic                 pred_en_o,
  output cnt_idx_t             cnt_idx_o,
  // Registered-output requests
  output logic                 busy_d_o,
  output logic                 valid_d_o,
  // Clock gating and DV hooks
  output logic                 clk_gate_en_o,
  output state_t               state_o,
  output logic [SMP_CNT_W-1:0] sample_cnt_o,
  output logic                 win_done_o,
  output logic                 flush_act_o
);

  // ---------------------------------------------------------------------------
  // Group: Local Constants
  // ---------------------------------------------------------------------------
  localparam logic [BIT_CNT_W-1:0] BIT_LAST  = BIT_CNT_W'(DATA_WIDTH - 1);
  localparam logic [BIT_CNT_W-1:0] BIT_WAKE  = MSB_ON_WAKE ? BIT_CNT_W'(1) : '0;
  localparam int unsigned          WARM_W    = $clog2(PAD + 2);
  localparam logic [WARM_W-1:0]    WARM_FULL = WARM_W'(PAD + 1);  // pushes before 1st output
  localparam logic [WARM_W-1:0]    WARM_GO   = WARM_W'(PAD);      // this push yields an output
  localparam logic [PH_W-1:0]      PH_LAST   = PH_W'(POOL_K - 1);
  localparam logic [FL_CNT_W-1:0]  FL_LAST   = FL_CNT_W'(FLUSH_CYCLES - 1);
  localparam logic [1:0]           FL_DONE   = 2'(N_CONV);        // flush pointer past Conv3
  localparam logic [SMP_CNT_W-1:0] SMP_FULL  = SMP_CNT_W'(N_SAMPLES);

  // Function: start_idx
  // Control word of the first MAC cycle of `layer`.
  function automatic cnt_idx_t start_idx(layer_e layer);
    cnt_idx_t idx;
    idx       = '0;
    idx.layer = layer;
    return idx;
  endfunction

  // Function: warm_inc
  // Saturating increment of a warm-up counter.
  function automatic logic [WARM_W-1:0] warm_inc(logic [WARM_W-1:0] w);
    return (w == WARM_FULL) ? w : w + 1'b1;
  endfunction

  // ---------------------------------------------------------------------------
  // Group: State and Counter Registers (free-running clock)
  // ---------------------------------------------------------------------------

  // Variable: state_q
  // Current FSM state (DV hook `state`).
  state_t state_q, state_d;

  // Variable: bit_cnt_q
  // Serial bit index of the byte being received (0 = MSB).
  logic [BIT_CNT_W-1:0] bit_cnt_q, bit_cnt_d;

  // Variable: idx_q
  // MAC/ROM control word (DV hooks `layer_idx` = idx_q.layer, `oc_idx` = idx_q.oc).
  cnt_idx_t idx_q, idx_d;

  // Variable: phase_q
  // MaxPool phase (0..2) of each conv layer = position index mod 3.
  logic [N_CONV-1:0][PH_W-1:0] phase_q, phase_d;

  // Variable: warm_q
  // Saturating push counter of each line buffer (0..PAD+1).
  logic [N_CONV-1:0][WARM_W-1:0] warm_q, warm_d;

  // Variable: smp_cnt_q
  // Samples accepted in the current window (DV hook `sample_cnt`).
  logic [SMP_CNT_W-1:0] smp_cnt_q, smp_cnt_d;

  // Variable: fl_layer_q, fl_cnt_q
  // Flush pointer: next layer to flush (N_CONV = done) and push index.
  logic [1:0]          fl_layer_q, fl_layer_d;
  logic [FL_CNT_W-1:0] fl_cnt_q,   fl_cnt_d;

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni) begin
      state_q    <= IDLE;
      bit_cnt_q  <= '0;
      idx_q      <= start_idx(LAYER_CONV1);
      phase_q    <= '0;
      warm_q     <= '0;
      smp_cnt_q  <= '0;
      fl_layer_q <= '0;
      fl_cnt_q   <= '0;
    end else begin
      state_q    <= state_d;
      bit_cnt_q  <= bit_cnt_d;
      idx_q      <= idx_d;
      phase_q    <= phase_d;
      warm_q     <= warm_d;
      smp_cnt_q  <= smp_cnt_d;
      fl_layer_q <= fl_layer_d;
      fl_cnt_q   <= fl_cnt_d;
    end
  end

  // ---------------------------------------------------------------------------
  // Group: Decoded Status
  // ---------------------------------------------------------------------------
  layer_e cur_layer;
  layer_e nxt_layer;
  logic   cur_is_conv;
  logic   pool_first, pool_last;
  logic   mac_last;
  logic   wake;

  assign cur_layer   = idx_q.layer;
  assign nxt_layer   = layer_e'(idx_q.layer + 2'd1);
  assign cur_is_conv = (cur_layer != LAYER_FC);
  assign pool_first  = cur_is_conv && (phase_q[cur_layer] == '0);
  assign pool_last   = cur_is_conv && (phase_q[cur_layer] == PH_LAST);
  assign mac_last    = (idx_q.k  == layer_k_last(cur_layer)) &&
                       (idx_q.ic == layer_ic_last(cur_layer));
  assign wake        = (state_q == IDLE) && en_i && valid_in_i;

  // ---------------------------------------------------------------------------
  // Group: Next-State and Output Logic
  // ---------------------------------------------------------------------------
  logic evt_done;   // the current sample / flush event has no more work

  always_comb begin
    // Hold by default (no latches, clock-gating friendly).
    state_d    = state_q;
    bit_cnt_d  = bit_cnt_q;
    idx_d      = idx_q;
    phase_d    = phase_q;
    warm_d     = warm_q;
    smp_cnt_d  = smp_cnt_q;
    fl_layer_d = fl_layer_q;
    fl_cnt_d   = fl_cnt_q;

    shift_en_o = 1'b0;
    push_o     = '0;
    flush_o    = 1'b0;
    win_clr_o  = 1'b0;
    mac_en_o   = 1'b0;
    proc_en_o  = 1'b0;
    pred_en_o  = 1'b0;
    evt_done   = 1'b0;

    unique case (state_q)
      // -----------------------------------------------------------------------
      IDLE: begin
        if (wake) begin
          shift_en_o = MSB_ON_WAKE;          // SPEC-01: bit 7 on the wake edge
          bit_cnt_d  = BIT_WAKE;
          state_d    = SHIFT_IN;
        end
      end

      // -----------------------------------------------------------------------
      SHIFT_IN: begin
        if (valid_in_i) begin                // SPEC-02: low valid_in stalls
          shift_en_o = 1'b1;
          bit_cnt_d  = bit_cnt_q + 1'b1;     // wraps to 0 after the LSB
          if (bit_cnt_q == BIT_LAST) begin
            push_o[LAYER_CONV1] = 1'b1;      // LB1 <= complete byte (bypass)
            smp_cnt_d           = smp_cnt_q + 1'b1;
            warm_d[LAYER_CONV1] = warm_inc(warm_q[LAYER_CONV1]);
            if (warm_q[LAYER_CONV1] >= WARM_GO) begin
              idx_d   = start_idx(LAYER_CONV1);
              state_d = MAC_CALC;
            end else begin
              evt_done = 1'b1;               // warm-up: no output position yet
            end
          end
        end
      end

      // -----------------------------------------------------------------------
      MAC_CALC: begin
        mac_en_o = 1'b1;
        if (mac_last) begin
          idx_d.k  = '0;
          idx_d.ic = '0;
          state_d  = INTER_PROC;
        end else if (idx_q.k == layer_k_last(cur_layer)) begin
          idx_d.k  = '0;
          idx_d.ic = idx_q.ic + 1'b1;
        end else begin
          idx_d.k  = idx_q.k + 1'b1;
        end
      end

      // -----------------------------------------------------------------------
      INTER_PROC: begin
        proc_en_o = 1'b1;
        if (cur_layer == LAYER_FC) begin
          pred_en_o = 1'b1;                  // logit complete -> pred_out
          state_d   = TX_OUT;
        end else if (idx_q.oc != layer_oc_last(cur_layer)) begin
          idx_d.oc = idx_q.oc + 1'b1;        // next output channel
          state_d  = MAC_CALC;
        end else begin
          // Output position of cur_layer complete: advance the pool phase.
          idx_d.oc           = '0;
          phase_d[cur_layer] = pool_last ? '0 : phase_q[cur_layer] + 1'b1;
          if (pool_last && (cur_layer != LAYER_CONV3)) begin
            push_o[nxt_layer] = 1'b1;        // pooled column -> next LB
            warm_d[nxt_layer] = warm_inc(warm_q[nxt_layer]);
            if (warm_q[nxt_layer] >= WARM_GO) begin
              idx_d   = start_idx(nxt_layer);
              state_d = MAC_CALC;            // depth-first cascade
            end else begin
              evt_done = 1'b1;
            end
          end else begin
            evt_done = 1'b1;
          end
        end
      end

      // -----------------------------------------------------------------------
      FLUSH: begin
        push_o[fl_layer_q] = 1'b1;
        flush_o            = 1'b1;
        warm_d[fl_layer_q] = warm_inc(warm_q[fl_layer_q]);
        if (fl_cnt_q == FL_LAST) begin
          fl_cnt_d   = '0;
          fl_layer_d = fl_layer_q + 1'b1;
        end else begin
          fl_cnt_d   = fl_cnt_q + 1'b1;
        end
        if (warm_q[fl_layer_q] >= WARM_GO) begin
          idx_d   = start_idx(layer_e'(fl_layer_q));
          state_d = MAC_CALC;
        end else begin
          evt_done = 1'b1;
        end
      end

      // -----------------------------------------------------------------------
      TX_OUT: begin
        win_clr_o  = 1'b1;                   // F14: no state leaks to next window
        phase_d    = '0;
        warm_d     = '0;
        smp_cnt_d  = '0;
        fl_layer_d = '0;
        fl_cnt_d   = '0;
        idx_d      = start_idx(LAYER_CONV1);
        state_d    = IDLE;
      end

      // -----------------------------------------------------------------------
      default: begin                         // illegal encoding: safe recovery
        idx_d   = start_idx(LAYER_CONV1);
        state_d = IDLE;
      end
    endcase

    // End of a sample / flush event: next sample, next flush, or the FC.
    if (evt_done) begin
      if (smp_cnt_d != SMP_FULL) begin
        idx_d   = start_idx(LAYER_CONV1);
        state_d = IDLE;
      end else if (fl_layer_d != FL_DONE) begin
        state_d = FLUSH;
      end else begin
        idx_d   = start_idx(LAYER_FC);
        state_d = MAC_CALC;
      end
    end
  end

  // Accumulator clear (vPlan SVA_ACC_CLR / SVA_MAC_DEPTH): in the cycle that
  // precedes every MAC_CALC run, and on entry to IDLE (Spec Table 3), so the
  // accumulator is zero at the start of each output and during IDLE without
  // re-loading its flops on every idle cycle.
  assign acc_clr_o = ((state_d == MAC_CALC) && (state_q != MAC_CALC)) ||
                     ((state_d == IDLE)     && (state_q != IDLE));

  assign mac_first_o  = (state_q == MAC_CALC) && (idx_q.k == '0) && (idx_q.ic == '0);
  assign pool_first_o = pool_first;
  assign pool_last_o  = pool_last;
  assign cnt_idx_o    = idx_q;

  // Moore outputs, registered in <out_reg> so they align with state_q.
  assign busy_d_o  = (state_d != IDLE);
  assign valid_d_o = (state_d == TX_OUT);

  // Datapath clock gating (F16, SPEC-11): the datapath writes nothing while
  // state_q == IDLE, so its clock is stopped exactly then. The FSM and the
  // deserializer stay on the free-running clock to detect the wake-up.
  assign clk_gate_en_o = (state_q == IDLE);

  // DV hooks.
  assign state_o      = state_q;
  assign sample_cnt_o = smp_cnt_q;
  assign win_done_o   = (smp_cnt_q == SMP_FULL);
  assign flush_act_o  = win_done_o && (fl_layer_q != FL_DONE);

  // ---------------------------------------------------------------------------
  // Group: Assertions and Coverage (simulation / formal only)
  // ---------------------------------------------------------------------------
`ifndef SYNTHESIS
  if (N_CONV != 3) begin : gen_nconv_chk
    $error("fsm: flush pointer encoding assumes N_CONV == 3");
  end

  default clocking cb @(posedge clk_i); endclocking
  default disable iff (!rst_ni);

  FSM_STATE_LEGAL_A: assert property (state_q inside {IDLE, SHIFT_IN, MAC_CALC,
                                                      INTER_PROC, TX_OUT, FLUSH});

  FSM_SMP_RANGE_A: assert property (smp_cnt_q <= SMP_FULL);

  // SVA_IDLE_WAKE / SVA_SHIFT_ENTRY (F2, F15).
  FSM_IDLE_WAKE_A:   assert property (wake |=> state_q == SHIFT_IN);
  FSM_SHIFT_ENTRY_A: assert property ($rose(state_q == SHIFT_IN) |->
                                      $past(state_q == IDLE && en_i && valid_in_i));

  // SVA_SHIFT_LEN (F1), parameterized by SPEC-01: without stalls a byte stays
  // SHIFT_IN_CYCLES cycles in SHIFT_IN, then leaves (MAC_CALC, or IDLE during
  // the warm-up of LB1).
  FSM_SHIFT_LEN_A: assert property ($rose(state_q == SHIFT_IN) ##0
                                    (valid_in_i && state_q == SHIFT_IN)[*SHIFT_IN_CYCLES]
                                    |=> state_q inside {MAC_CALC, IDLE});

  // F15: valid_in outside IDLE/SHIFT_IN never captures a bit.
  FSM_NO_CAPTURE_BUSY_A: assert property (!(state_q inside {IDLE, SHIFT_IN}) |-> !shift_en_o);
  FSM_NO_CAPTURE_EN0_A:  assert property ((state_q == IDLE && !en_i) |-> !shift_en_o);

  // F14: samples only while the window is open; flush/FC only after it is full.
  FSM_NO_SAMPLE_AFTER_FULL_A: assert property (push_o[LAYER_CONV1] && !flush_o |-> !win_done_o);
  FSM_FLUSH_AFTER_WIN_A:      assert property (state_q == FLUSH |-> win_done_o);
  FSM_FC_AFTER_FLUSH_A:       assert property ((state_q == MAC_CALC && cur_layer == LAYER_FC)
                                               |-> fl_layer_q == FL_DONE);

  // F12: TX_OUT lasts exactly one cycle and always returns to IDLE.
  FSM_TX_ONE_CYCLE_A: assert property (state_q == TX_OUT |=> state_q == IDLE);

  // F16 / SVA_CG_IDLE.
  FSM_CG_IDLE_A: assert property (clk_gate_en_o |-> state_q == IDLE);

  // SVA_MAC_DEPTH (aux counter): acc_en cycles between two clears = C_in * K.
  int unsigned mac_cnt;
  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni)        mac_cnt <= 0;
    else if (acc_clr_o) mac_cnt <= 0;
    else if (mac_en_o)  mac_cnt <= mac_cnt + 1;
  end

  function automatic int unsigned mac_depth(layer_e layer);
    return (int'(layer_ic_last(layer)) + 1) * (int'(layer_k_last(layer)) + 1);
  endfunction

  FSM_MAC_DEPTH_A: assert property ((state_q == INTER_PROC) |-> mac_cnt == mac_depth(cur_layer))
    else $error("fsm: MAC depth %0d != C_in*K for layer %0d", mac_cnt, cur_layer);

  // Transition coverage (cg_fsm arcs).
  FSM_IDLE_SHIFT_C:  cover property (state_q == IDLE       ##1 state_q == SHIFT_IN);
  FSM_SHIFT_MAC_C:   cover property (state_q == SHIFT_IN   ##1 state_q == MAC_CALC);
  FSM_SHIFT_IDLE_C:  cover property (state_q == SHIFT_IN   ##1 state_q == IDLE);
  FSM_SHIFT_STALL_C: cover property (state_q == SHIFT_IN && !valid_in_i);
  FSM_MAC_PROC_C:    cover property (state_q == MAC_CALC   ##1 state_q == INTER_PROC);
  FSM_PROC_MAC_C:    cover property (state_q == INTER_PROC ##1 state_q == MAC_CALC);
  FSM_PROC_IDLE_C:   cover property (state_q == INTER_PROC ##1 state_q == IDLE);
  FSM_PROC_FLUSH_C:  cover property (state_q == INTER_PROC ##1 state_q == FLUSH);
  FSM_FLUSH_MAC_C:   cover property (state_q == FLUSH      ##1 state_q == MAC_CALC);
  FSM_PROC_TX_C:     cover property (state_q == INTER_PROC ##1 state_q == TX_OUT);
  FSM_TX_IDLE_C:     cover property (state_q == TX_OUT     ##1 state_q == IDLE);
  FSM_CASCADE_L3_C:  cover property (state_q == INTER_PROC && pool_last &&
                                     cur_layer == LAYER_CONV2 ##1 cur_layer == LAYER_CONV3);
  FSM_VALID_BUSY_C:  cover property (!(state_q inside {IDLE, SHIFT_IN}) && valid_in_i);
`endif

endmodule : fsm
