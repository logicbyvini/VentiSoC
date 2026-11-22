// =============================================================================
// File: afib_tests.sv
//
// Top-level tests, one class per testpoint of vPlan Table 8 (names verbatim).
// Every test runs the full checkpoint scoreboard and all SVA (vPlan 5).
// =============================================================================

// -----------------------------------------------------------------------------
// TP01 - afib_smoke_byte (V1, F1, F2)
// One sample 0xAA: CP0, busy rise/fall, return to IDLE, sample_cnt = 1, no
// valid_out.
// -----------------------------------------------------------------------------
class afib_smoke_byte extends afib_base_test;
  `uvm_component_utils(afib_smoke_byte)
  function new(string name, uvm_component parent); super.new(name, parent); endfunction

  virtual function void configure();
    cfg.expect_open_window = 1;
  endfunction

  virtual task stimulus();
    afib_byte_seq s = afib_byte_seq::type_id::create("smoke_byte");
    s.bytes.push_back(8'shAA);
    s.gap = 0;
    s.start(env.agent.sqr);
    wait_dut_idle();
    if (pvif.state !== IDLE)          `uvm_error("TP01", $sformatf("FSM not in IDLE: %s", pvif.state.name()))
    if (pvif.sample_cnt !== 1)        `uvm_error("TP01", $sformatf("sample_cnt = %0d, expected 1", pvif.sample_cnt))
  endtask

  virtual function void check_phase(uvm_phase phase);
    if (env.sb.n_cp0_ok != 1 || env.sb.n_cp0_err != 0)
      `uvm_error("TP01", $sformatf("CP0 ok=%0d err=%0d, expected 1/0", env.sb.n_cp0_ok, env.sb.n_cp0_err))
    if (env.sb.n_busy_periods != 1)
      `uvm_error("TP01", $sformatf("%0d busy periods, expected exactly one rise/fall", env.sb.n_busy_periods))
    if (env.sb.n_results != 0) `uvm_error("TP01", "valid_out after a single sample")
  endfunction
endclass

// -----------------------------------------------------------------------------
// TP02 - afib_smoke_zero_window (V1, F8, F12)
// 1500 zero samples, output depends only on biases. File mode when the vector
// set contains a "zero" window, DPI otherwise.
// -----------------------------------------------------------------------------
class afib_smoke_zero_window extends afib_base_test;
  `uvm_component_utils(afib_smoke_zero_window)
  function new(string name, uvm_component parent); super.new(name, parent); endfunction

  virtual function void configure();
    cfg.min_results = 1;
  endfunction

  virtual task stimulus();
    string d[$];
    windows_with("tag", "zero", d);
    if (d.size() > 0) run_file_window(d[0], GAP_ZERO);
    else              run_window(PAT_ZERO, GAP_ZERO);
  endtask
endclass

// -----------------------------------------------------------------------------
// TP03 - afib_smoke_ecg_window (V1, F8)
// One Normal and one AFib golden window (dataset label; prediction when the
// vector set carries no labels, e.g. the synthetic set).
// -----------------------------------------------------------------------------
class afib_smoke_ecg_window extends afib_base_test;
  `uvm_component_utils(afib_smoke_ecg_window)
  function new(string name, uvm_component parent); super.new(name, parent); endfunction

  virtual function void configure();
    cfg.min_results = 2;
  endfunction

  virtual task stimulus();
    string n[$], a[$];
    windows_with("label", "0", n);
    windows_with("label", "1", a);
    if (n.size() == 0 || a.size() == 0) begin
      `uvm_info("TP03", "vector set without labels: selecting by M1 prediction", UVM_LOW)
      windows_with("pred", "0", n);
      windows_with("pred", "1", a);
    end
    if (n.size() == 0 || a.size() == 0) begin
      `uvm_error("TP03", "vector set lacks a Normal or an AFib window")
      return;
    end
    run_file_window(n[0]);
    run_file_window(a[0]);
  endtask
endclass

// -----------------------------------------------------------------------------
// TP04 - afib_deser_patterns (V1, F1)
// 0x80 0x7F 0x01 0xFE 0xAA 0x55 0x00 0xFF, walking-1, walking-0. Second pass
// with random gaps and SPEC-02 stalls inside the byte.
// -----------------------------------------------------------------------------
class afib_deser_patterns extends afib_base_test;
  `uvm_component_utils(afib_deser_patterns)
  function new(string name, uvm_component parent); super.new(name, parent); endfunction

  int unsigned n_bytes;

  virtual function void configure();
    cfg.expect_open_window = 1;
  endfunction

  virtual task stimulus();
    afib_byte_seq s;
    bit signed [7:0] pat[$] = '{8'sh80, 8'sh7F, 8'sh01, 8'shFE, 8'shAA, 8'sh55, 8'sh00, 8'shFF};
    for (int b = 0; b < 8; b++) pat.push_back(8'(1 << b));
    for (int b = 0; b < 8; b++) pat.push_back(~8'(1 << b));
    for (int pass = 0; pass < 2; pass++) begin
      s = afib_byte_seq::type_id::create($sformatf("deser_pass%0d", pass));
      s.bytes     = pat;
      s.gap       = (pass == 0) ? 0 : -1;
      s.stall_pct = (pass == 0) ? 0 : 50;
      s.start(env.agent.sqr);
    end
    n_bytes = 2 * pat.size();
  endtask

  virtual function void check_phase(uvm_phase phase);
    if (env.sb.n_cp0_ok != n_bytes || env.sb.n_cp0_err != 0)
      `uvm_error("TP04", $sformatf("CP0 ok=%0d err=%0d, expected %0d/0", env.sb.n_cp0_ok, env.sb.n_cp0_err, n_bytes))
  endfunction
endclass

// -----------------------------------------------------------------------------
// TP05 - afib_golden_ecg (V2, F8)
// Every window of the vector set; oracle = M1 checkpoints and logit. The
// dataset label feeds cg_classifier only.
// -----------------------------------------------------------------------------
class afib_golden_ecg extends afib_base_test;
  `uvm_component_utils(afib_golden_ecg)
  function new(string name, uvm_component parent); super.new(name, parent); endfunction

  string dirs[$];

  virtual function void configure();
    windows(dirs);
    if (max_win != 0 && dirs.size() > max_win) dirs = dirs[0:max_win-1];
    cfg.min_results = dirs.size();
  endfunction

  virtual task stimulus();
    foreach (dirs[i]) run_file_window(dirs[i]);
  endtask
endclass

// -----------------------------------------------------------------------------
// TP06 - afib_random_window (V2, F3-F7, F10, F11)
// Constrained-random windows (uniform, Gaussian, sparse, ECG-like), M2 on the fly.
// -----------------------------------------------------------------------------
class afib_random_window extends afib_base_test;
  `uvm_component_utils(afib_random_window)
  function new(string name, uvm_component parent); super.new(name, parent); endfunction

  afib_pat_e pats[4] = '{PAT_UNIFORM, PAT_GAUSS, PAT_SPARSE, PAT_ECG_LIKE};

  virtual function void configure();
    if (num_win == 0) num_win = 4;
    cfg.min_results = num_win;
  endfunction

  virtual task stimulus();
    for (int i = 0; i < int'(num_win); i++) run_window(pats[i % 4]);
  endtask
endclass

// -----------------------------------------------------------------------------
// TP07 - afib_extreme_window (V2, F4, F5, F10)
// All -128, all +127, alternating extremes, square waves, Conv1 weight-matched
// extremes (reachable accumulator limits), plus the M1 "extreme" windows of
// the vector set (FC accumulator mined into its top-5 % bin by
// gen_tb_vectors.py; file mode, so the M1 checkpoints and the M1 == M2
// cross-check apply).
// -----------------------------------------------------------------------------
class afib_extreme_window extends afib_base_test;
  `uvm_component_utils(afib_extreme_window)
  function new(string name, uvm_component parent); super.new(name, parent); endfunction

  afib_pat_e pats[5] = '{PAT_ALL_MIN, PAT_ALL_MAX, PAT_ALT_EXT, PAT_SQUARE, PAT_W_MATCHED};
  string     dirs[$];

  virtual function void configure();
    windows_with("tag", "extreme", dirs);
    if (dirs.size() == 0)
      `uvm_warning("TP07", "vector set has no 'extreme' window (re-run 'make vectors'): cg_acc fc/ACC_TOP5 stays open")
    if (num_win == 0) num_win = 5;
    cfg.min_results = num_win + dirs.size();
  endfunction

  virtual task stimulus();
    for (int i = 0; i < int'(num_win); i++) run_window(pats[i % 5], GAP_ZERO);
    foreach (dirs[i]) run_file_window(dirs[i], GAP_ZERO);
  endtask
endclass

// -----------------------------------------------------------------------------
// TP08 - afib_pad_flush_impulse (V2, F9)
// Non-zero samples only at 0, 1, 1498, 1499: M1 "impulse" windows (file mode)
// and random impulse values (DPI mode).
// -----------------------------------------------------------------------------
class afib_pad_flush_impulse extends afib_base_test;
  `uvm_component_utils(afib_pad_flush_impulse)
  function new(string name, uvm_component parent); super.new(name, parent); endfunction

  string dirs[$];

  virtual function void configure();
    windows_with("tag", "impulse", dirs);
    if (num_win == 0) num_win = 2;
    cfg.min_results = dirs.size() + num_win;
  endfunction

  virtual task stimulus();
    foreach (dirs[i]) run_file_window(dirs[i], GAP_ZERO);
    repeat (num_win) run_window(PAT_IMPULSE_EDGES, GAP_ZERO);
  endtask
endclass

// -----------------------------------------------------------------------------
// TP09 - afib_pool_remainder (V2, F6)
// Large activations at the window tail: discarded conv positions would win the
// max if they were not discarded (cg_boundary.cp_discard_wins).
// -----------------------------------------------------------------------------
class afib_pool_remainder extends afib_base_test;
  `uvm_component_utils(afib_pool_remainder)
  function new(string name, uvm_component parent); super.new(name, parent); endfunction

  virtual function void configure();
    if (num_win == 0) num_win = 3;
    cfg.min_results = num_win;
  endfunction

  virtual task stimulus();
    repeat (num_win) run_window(PAT_POOL_REMAINDER, GAP_ZERO);
  endtask
endclass

// -----------------------------------------------------------------------------
// TP10 - afib_inter_byte_gap (V2, F15, F17)
// Random gaps between bytes: 0, 1, short, long (> 10^4 cycles).
// -----------------------------------------------------------------------------
class afib_inter_byte_gap extends afib_base_test;
  `uvm_component_utils(afib_inter_byte_gap)
  function new(string name, uvm_component parent); super.new(name, parent); endfunction

  virtual function void configure();
    if (num_win == 0) num_win = 1;
    cfg.min_results = num_win;
  endfunction

  virtual task stimulus();
    repeat (num_win) run_window(PAT_ECG_LIKE, GAP_MIXED);
  endtask
endclass

// -----------------------------------------------------------------------------
// TP11 - afib_valid_in_while_busy (V2, F2, F15)
// valid_in asserted during MAC_CALC, INTER_PROC, FLUSH and TX_OUT. No capture
// and no counter change: SVA_DESER_STABLE, SVA_NO_CNT_CHG_BUSY, CP0 and the
// end-to-end comparison (any spurious capture shifts every checkpoint).
// -----------------------------------------------------------------------------
class afib_valid_in_while_busy extends afib_base_test;
  `uvm_component_utils(afib_valid_in_while_busy)
  function new(string name, uvm_component parent); super.new(name, parent); endfunction

  virtual function void configure();
    if (num_win == 0) num_win = 2;
    cfg.min_results = num_win;
  endfunction

  virtual task stimulus();
    repeat (num_win) begin
      afib_window_seq s = afib_window_seq::type_id::create("viol_win");
      s.pattern        = PAT_ECG_LIKE;
      s.viol_pct       = 50;
      s.viol_max       = 700;
      s.last_viol_long = 1;
      s.start(env.agent.sqr);
    end
  endtask
endclass

// -----------------------------------------------------------------------------
// TP12 - afib_en_ctrl (V2, F15, F16)
// valid_in with en = 0 (no capture); en toggled between bytes and between
// windows; en low while busy (SPEC-10 as resolved by the RTL: `en` is only
// sampled in IDLE, the event in progress completes).
// -----------------------------------------------------------------------------
class afib_en_ctrl extends afib_base_test;
  `uvm_component_utils(afib_en_ctrl)
  function new(string name, uvm_component parent); super.new(name, parent); endfunction

  virtual function void configure();
    if (num_win == 0) num_win = 2;
    cfg.min_results = num_win;
  endfunction

  virtual task stimulus();
    for (int w = 0; w < int'(num_win); w++) begin
      afib_window_seq s;
      afib_byte_seq   j = afib_byte_seq::type_id::create("en0_between_windows");
      j.en = 1'b0;
      repeat (4) j.bytes.push_back(8'($urandom));
      j.start(env.agent.sqr);
      s = afib_window_seq::type_id::create("en_win");
      s.pattern         = PAT_GAUSS;
      s.en0_pct         = 5;
      s.en_off_gap_pct  = 20;
      s.en_off_busy_pct = 20;
      s.start(env.agent.sqr);
    end
  endtask
endclass

// -----------------------------------------------------------------------------
// TP13 - afib_reset_any_state (V2, F13, F14)
// Asynchronous reset in every FSM state (mid-byte, IDLE, MAC_CALC,
// INTER_PROC, mid-flush, TX_OUT) and at a random cycle; after each reset a
// full golden window must give exactly the clean-run checkpoints.
// -----------------------------------------------------------------------------
class afib_reset_any_state extends afib_base_test;
  `uvm_component_utils(afib_reset_any_state)
  function new(string name, uvm_component parent); super.new(name, parent); endfunction

  typedef struct {afib_rst_kind_e kind; state_t st;} tgt_t;
  tgt_t  tgts[$];
  string golden[$];

  virtual function void configure();
    tgts = '{'{RST_MID_BYTE, SHIFT_IN}, '{RST_AT_STATE, IDLE}, '{RST_AT_STATE, MAC_CALC},
             '{RST_AT_STATE, INTER_PROC}, '{RST_AT_STATE, FLUSH}, '{RST_AT_STATE, TX_OUT},
             '{RST_AFTER_BYTE, IDLE}};
    windows_with("tag", "balanced", golden);
    if (golden.size() == 0) windows(golden);
    cfg.min_results = tgts.size();
  endfunction

  virtual task stimulus();
    foreach (tgts[i]) begin
      afib_window_seq r = afib_window_seq::type_id::create($sformatf("rst_%s_%s", tgts[i].kind.name(), tgts[i].st.name()));
      bit end_of_win = tgts[i].st inside {FLUSH, TX_OUT};
      r.pattern        = PAT_ECG_LIKE;
      r.send_ctx       = 0;
      r.gap_prof       = GAP_ZERO;
      r.n_samples      = end_of_win ? N_SAMPLES : $urandom_range(400, 3);
      r.last_rst_kind  = tgts[i].kind;
      r.last_rst_state = tgts[i].st;
      r.last_rst_bit   = $urandom_range(7, 1);
      r.last_rst_delay = (tgts[i].kind == RST_AFTER_BYTE) ? $urandom_range(300) :
                         (tgts[i].st == FLUSH) ? $urandom_range(2) : 0;
      r.start(env.agent.sqr);
      if (golden.size() > 0) run_file_window(golden[i % golden.size()], GAP_ZERO);
    end
  endtask

  virtual function void check_phase(uvm_phase phase);
    if (env.sb.n_aborted < tgts.size())
      `uvm_error("TP13", $sformatf("%0d windows aborted by reset, expected %0d", env.sb.n_aborted, tgts.size()))
  endfunction
endclass

// -----------------------------------------------------------------------------
// TP14 - afib_multi_window (V2, F12, F14)
// >= 3 back-to-back windows, alternating classes, no reset in between.
// -----------------------------------------------------------------------------
class afib_multi_window extends afib_base_test;
  `uvm_component_utils(afib_multi_window)
  function new(string name, uvm_component parent); super.new(name, parent); endfunction

  virtual function void configure();
    if (num_win < 3) num_win = 4;
    cfg.min_results = num_win;
  endfunction

  virtual task stimulus();
    string c0[$], c1[$];
    windows_with("pred", "0", c0);
    windows_with("pred", "1", c1);
    if (c0.size() == 0 || c1.size() == 0) begin
      `uvm_error("TP14", "vector set lacks windows of both classes")
      return;
    end
    for (int i = 0; i < int'(num_win); i++)
      run_file_window((i % 2) ? c1[(i / 2) % c1.size()] : c0[(i / 2) % c0.size()], GAP_ZERO);
  endtask
endclass

// -----------------------------------------------------------------------------
// TP15 - afib_clock_gating (V2, F16)
// Long IDLE periods, wake-up on the first byte, no bit lost. Gating checked by
// SVA_CG_IDLE / SVA_CG_GATED, coverage cg_power.
// -----------------------------------------------------------------------------
class afib_clock_gating extends afib_base_test;
  `uvm_component_utils(afib_clock_gating)
  function new(string name, uvm_component parent); super.new(name, parent); endfunction

  virtual function void configure();
    if (num_win == 0) num_win = 1;
    cfg.min_results      = num_win;
    cfg.long_idle_cycles = 1000;
  endfunction

  virtual task stimulus();
    repeat (num_win) begin
      afib_window_seq s = afib_window_seq::type_id::create("cg_win");
      s.pattern   = PAT_ECG_LIKE;
      s.gap_prof  = GAP_LONG_IDLE;
      s.first_gap = 5000;
      s.start(env.agent.sqr);
    end
  endtask
endclass

// -----------------------------------------------------------------------------
// TP16 - afib_latency_budget (V2, F17)
// Back-to-back samples; worst-case cascade (Conv1 + Conv2 + Conv3) and end of
// window. Busy duration measured from the pins against afib_pkg bounds.
// -----------------------------------------------------------------------------
class afib_latency_budget extends afib_base_test;
  `uvm_component_utils(afib_latency_budget)
  function new(string name, uvm_component parent); super.new(name, parent); endfunction

  virtual function void configure();
    if (num_win == 0) num_win = 1;
    cfg.min_results = num_win;
  endfunction

  virtual task stimulus();
    repeat (num_win) run_window(PAT_ECG_LIKE, GAP_ZERO);
  endtask

  virtual function void check_phase(uvm_phase phase);
    `uvm_info("TP16", $sformatf("max busy: sample %0d cycles (bound %0d), end of window %0d cycles (bound %0d)",
                                env.sb.max_busy_sample, MAX_SAMPLE_CYC, env.sb.max_busy_eow, MAX_EOW_CYC), UVM_LOW)
    if (env.sb.max_busy_sample > MAX_SAMPLE_CYC)
      `uvm_error("TP16", "per-sample busy time exceeds MAX_SAMPLE_CYC")
    if (env.sb.max_busy_sample <= POS_CYC_L3)
      `uvm_error("TP16", "worst-case Conv1->Conv2->Conv3 cascade never observed")
    if (env.sb.max_busy_eow == 0 || env.sb.max_busy_eow > MAX_EOW_CYC)
      `uvm_error("TP16", "end-of-window busy time not observed or above MAX_EOW_CYC")
  endfunction
endclass

// -----------------------------------------------------------------------------
// TP17 - afib_logit_boundary (V3, F7)
// Windows mined offline with M1 for logit in {-1, 0, +1} / smallest |logit|
// (meta tag "boundary").
// -----------------------------------------------------------------------------
class afib_logit_boundary extends afib_base_test;
  `uvm_component_utils(afib_logit_boundary)
  function new(string name, uvm_component parent); super.new(name, parent); endfunction

  string dirs[$];

  virtual function void configure();
    windows_with("tag", "boundary", dirs);
    if (max_win != 0 && dirs.size() > max_win) dirs = dirs[0:max_win-1];
    cfg.min_results = (dirs.size() > 0) ? dirs.size() : 1;
  endfunction

  virtual task stimulus();
    if (dirs.size() == 0) `uvm_error("TP17", "no 'boundary' windows in the vector set")
    foreach (dirs[i]) run_file_window(dirs[i]);
  endtask
endclass

// -----------------------------------------------------------------------------
// TP21 - static_param_check (V1, F4, F10)
// Elaboration-time checks of the localparam package: biases fit 21 bits and
// sum(|w|) * x_max + |b| < 2^20 for every output channel. The same proof
// runs at elaboration in afib_target_top and in afib_dv_bind
// (STATIC_PARAM_RANGE); this test reports the margins.
// -----------------------------------------------------------------------------
class static_param_check extends afib_base_test;
  `uvm_component_utils(static_param_check)
  function new(string name, uvm_component parent); super.new(name, parent); endfunction

  virtual task stimulus();
    layer_e ls[4] = '{LAYER_CONV1, LAYER_CONV2, LAYER_CONV3, LAYER_FC};
    foreach (ls[i]) begin
      longint b = conv_bound_max(ls[i]);
      `uvm_info("TP21", $sformatf("%-11s worst |acc| bound %8d / limit %0d (%5.1f %%)", ls[i].name(), b,
                                  ACC_LIMIT, 100.0 * real'(b) / real'(ACC_LIMIT)), UVM_LOW)
      if (b >= ACC_LIMIT) `uvm_error("TP21", $sformatf("%s may overflow the 21-bit accumulator", ls[i].name()))
    end
    if (!static_param_ok()) `uvm_error("TP21", "static_param_ok() = 0")
  endtask
endclass

// -----------------------------------------------------------------------------
// TP23 - param_consistency (V1, F8)
// Hash of the RTL localparam package == hash of the C header (M2) == hash of
// every window of the vector set (manifest and meta.json).
// -----------------------------------------------------------------------------
class param_consistency extends afib_base_test;
  `uvm_component_utils(param_consistency)
  function new(string name, uvm_component parent); super.new(name, parent); endfunction

  virtual task stimulus();
    string dirs[$], h;
    int unsigned h_c = afib_ref_pkg::afib_dpi_param_hash32();
    if (h_c != AFIB_PARAM_HASH32)
      `uvm_error("TP23", $sformatf("C header %08h != RTL %08h", h_c, AFIB_PARAM_HASH32))
    h = afib_win_exp::json_field({cfg.vec_dir, "/manifest.json"}, "param_hash32");
    if (h == "" || 32'(h.atohex()) != AFIB_PARAM_HASH32)
      `uvm_error("TP23", $sformatf("manifest.json param_hash32 '%s' != RTL %08h", h, AFIB_PARAM_HASH32))
    windows(dirs);
    if (dirs.size() == 0) `uvm_error("TP23", "empty vector set")
    foreach (dirs[i]) begin
      h = meta(dirs[i], "param_hash32");
      if (32'(h.atohex()) != AFIB_PARAM_HASH32)
        `uvm_error("TP23", $sformatf("%s: param_hash32 '%s' != RTL %08h", dirs[i], h, AFIB_PARAM_HASH32))
    end
    `uvm_info("TP23", $sformatf("RTL / C header / %0d vector windows: hash %08h", dirs.size(), AFIB_PARAM_HASH32), UVM_LOW)
  endtask
endclass

// -----------------------------------------------------------------------------
// afib_acc_witness (directed; NOT part of the V1/V2/V3 regression of 57 runs)
// The 9 INT8 windows that reach cg_acc conv2 ACC_TOP5 / ACC_LOW5 with the v18
// parameters (4EBF3FF6): MILP witnesses of tb/scripts/prove_acc_reach.py,
// re-checked on afib_golden and written as a SEPARATE M1 set by
// tb/scripts/gen_acc_witness_vectors.py (run with +AFIB_VEC_DIR=<that set>).
// Checks: the set holds exactly N_ACC_WITNESS windows, all tagged acc_witness;
// file mode with the M1 == M2 cross-check on (RTL == M1 == M2 per window);
// all N_ACC_WITNESS windows loaded, compared and passed.
// -----------------------------------------------------------------------------
class afib_acc_witness extends afib_base_test;
  `uvm_component_utils(afib_acc_witness)
  function new(string name, uvm_component parent); super.new(name, parent); endfunction

  localparam int unsigned N_ACC_WITNESS = 9;
  string dirs[$];

  virtual function void configure();
    string all[$];
    windows(all);
    windows_with("tag", "acc_witness", dirs);
    if (all.size() != N_ACC_WITNESS || dirs.size() != N_ACC_WITNESS)
      `uvm_fatal("ACCW", $sformatf("vector set has %0d windows, %0d tagged acc_witness; expected %0d, all tagged",
                                   all.size(), dirs.size(), N_ACC_WITNESS))
    if (!cfg.m2_xcheck)
      `uvm_fatal("ACCW", "M1 == M2 cross-check disabled (+AFIB_NO_M2_XCHECK): RTL == M2 would not be shown")
    cfg.min_results = N_ACC_WITNESS;
  endfunction

  virtual task stimulus();
    foreach (dirs[i]) run_file_window(dirs[i], GAP_ZERO);
  endtask

  virtual function void check_phase(uvm_phase phase);
    super.check_phase(phase);
    if (env.sb.n_file != N_ACC_WITNESS || env.sb.n_win_pass != N_ACC_WITNESS || env.sb.n_win_fail != 0)
      `uvm_error("ACCW", $sformatf("file windows %0d, pass %0d, fail %0d; expected %0d / %0d / 0",
                                   env.sb.n_file, env.sb.n_win_pass, env.sb.n_win_fail, N_ACC_WITNESS, N_ACC_WITNESS))
    else
      `uvm_info("ACCW", $sformatf("%0d / %0d witness windows loaded, compared (RTL == M1 == M2) and passed",
                                  env.sb.n_win_pass, N_ACC_WITNESS), UVM_NONE)
  endfunction
endclass
