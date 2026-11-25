// =============================================================================
// Class: afib_scoreboard
//
// Checkpoint scoreboard CP0-CP9 (vPlan 2.3, 6.1).
//
// Inputs:
//   mon_imp - pin monitor: accepted samples, results, resets, busy periods.
//   cp_imp  - probe monitor: CP0-CP8 with (layer, channel, position) tags.
//   ctx_imp - window contexts from the sequences (oracle selection).
//
// Checking:
//   CP0     immediately: deserialised byte == byte reconstructed from the pins.
//   CP1-CP9 at the window result (`valid_out`), against
//           - file mode: M1 vectors of the window (in.hex must equal the
//             accepted samples, otherwise the stimulus is reported broken;
//             optional M1 == M2 cross-check);
//           - DPI mode:  M2 run on the samples actually accepted.
//           Checkpoints are compared in pipeline order, so the first reported
//           mismatch localises the first divergence; every mismatch reports
//           checkpoint, layer, channel, position, expected and actual.
//           Completeness: every consumed position observed exactly once; no
//           pool output for a discarded (incomplete) window (F6).
//   F14     exactly one result per 1500 accepted samples.
//   F17     longest busy period per sample and at end of window (reported;
//           the bound itself is SVA_SAMPLE_LAT).
//   TP23    at start of simulation: DPI-C header hash == RTL AFIB_PARAM_HASH32;
//           every loaded vector window carries the same hash.
//
// End of test: no pending context, no pending CP0, no unexpected open window,
// results == completed windows, vacuity guard (cfg.min_results).
// =============================================================================
`uvm_analysis_imp_decl(_mon)
`uvm_analysis_imp_decl(_cp)
`uvm_analysis_imp_decl(_ctx)

class afib_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(afib_scoreboard)

  uvm_analysis_imp_mon #(afib_mon_txn,    afib_scoreboard) mon_imp;
  uvm_analysis_imp_cp  #(afib_cp_txn,     afib_scoreboard) cp_imp;
  uvm_analysis_imp_ctx #(afib_window_ctx, afib_scoreboard) ctx_imp;

  afib_env_cfg cfg;

  // ---- current window ----------------------------------------------------
  protected int             m_samples[$];
  protected int             m_cp0_pend[$];
  protected int             m_act_conv[3][];
  protected int             m_act_pool[3][];
  protected int unsigned    m_discard[3];
  protected int             m_act_gap[16];
  protected int             m_act_logit;
  protected bit             m_have_cp7, m_have_cp8;
  protected afib_window_ctx m_ctx_q[$];
  protected bit             m_after_result;

  // ---- statistics (public: read by tests) ---------------------------------
  int unsigned n_samples, n_results, n_full_windows, n_aborted, n_aborted_full;
  int unsigned n_win_pass, n_win_fail, n_cp0_ok, n_cp0_err, n_file, n_dpi;
  int unsigned n_busy_periods;
  int unsigned cp_cmp[10], cp_err[10];
  int unsigned max_busy_sample, max_busy_eow;
  int unsigned n_discard_total;
  int          last_logit;
  logic        last_pred;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    mon_imp = new("mon_imp", this);
    cp_imp  = new("cp_imp", this);
    ctx_imp = new("ctx_imp", this);
    if (!uvm_config_db#(afib_env_cfg)::get(this, "", "env_cfg", cfg))
      `uvm_fatal("NOCFG", "afib_env_cfg not found")
    for (int l = 0; l < 3; l++) begin
      m_act_conv[l] = new[CONSUMED_L[l] * C_OUT_L[l]];
      m_act_pool[l] = new[POOL_LEN_L[l] * C_OUT_L[l]];
    end
    clear_window();
  endfunction

  // TP23: parameter identity of RTL and M2 (time 0).
  virtual function void start_of_simulation_phase(uvm_phase phase);
    int unsigned h_dpi = afib_ref_pkg::afib_dpi_param_hash32();
    if (h_dpi != AFIB_PARAM_HASH32)
      `uvm_fatal("TP23", $sformatf("afib_params.h hash %08h != RTL AFIB_PARAM_HASH32 %08h: RTL and M2 come from different exports",
                                   h_dpi, AFIB_PARAM_HASH32))
    `uvm_info("TP23", $sformatf("parameter hash RTL == M2 == %08h", AFIB_PARAM_HASH32), UVM_LOW)
  endfunction

  protected function void clear_window();
    m_samples.delete();
    m_cp0_pend.delete();
    for (int l = 0; l < 3; l++) begin
      foreach (m_act_conv[l][i]) m_act_conv[l][i] = -1;
      foreach (m_act_pool[l][i]) m_act_pool[l][i] = -1;
      m_discard[l] = 0;
    end
    m_have_cp7 = 0;
    m_have_cp8 = 0;
  endfunction

  // ===========================================================================
  // Pin monitor
  // ===========================================================================
  virtual function void write_mon(afib_mon_txn t);
    case (t.kind)
      MON_SAMPLE: begin
        n_samples++;
        m_after_result = 0;
        m_samples.push_back(int'(t.data));
        m_cp0_pend.push_back(int'(t.data));
        if (m_samples.size() == N_SAMPLES) n_full_windows++;
        if (m_samples.size() > N_SAMPLES)
          `uvm_error("SB_F14", $sformatf("sample %0d accepted in a window without a result", m_samples.size()))
      end
      MON_RESULT: begin
        n_results++;
        finalize_window(t);
        m_after_result = 1;
      end
      MON_RESET: begin
        if (m_samples.size() > 0) begin
          n_aborted++;
          if (m_samples.size() == N_SAMPLES) n_aborted_full++;
          `uvm_info("SB", $sformatf("reset: window with %0d accepted samples aborted", m_samples.size()), UVM_MEDIUM)
        end
        clear_window();
        m_after_result = 0;
      end
      MON_BUSY_DONE: begin
        n_busy_periods++;
        if (m_after_result) begin
          if (t.busy_cycles > max_busy_eow) max_busy_eow = t.busy_cycles;
        end else if (t.busy_cycles > max_busy_sample) begin
          max_busy_sample = t.busy_cycles;
        end
        m_after_result = 0;
      end
    endcase
  endfunction

  // ===========================================================================
  // Probe monitor
  // ===========================================================================
  virtual function void write_cp(afib_cp_txn t);
    int l, idx;
    case (t.cp)
      CP0: begin
        int exp;
        if (m_cp0_pend.size() == 0) begin
          n_cp0_err++;
          `uvm_error("SB_CP0", $sformatf("deser_q=0x%02h at SHIFT_IN exit, but no byte was accepted on the pins", t.value))
          return;
        end
        exp = m_cp0_pend.pop_front();
        if (8'(t.value) !== 8'(exp)) begin
          n_cp0_err++;
          mismatch($sformatf("CP0 sample=%0d: expected 0x%02h actual 0x%02h", t.pos, 8'(exp), 8'(t.value)));
        end else begin
          n_cp0_ok++;
        end
      end
      CP1, CP3, CP5: begin
        l = t.layer;
        if (t.pos >= CONSUMED_L[l]) begin
          if (t.pos >= CONV_LEN_L[l])
            `uvm_error("SB_CPX", $sformatf("%s position %0d beyond the %0d computed positions", t.cp.name(), t.pos, CONV_LEN_L[l]))
          m_discard[l]++;
          n_discard_total++;
          return;
        end
        idx = t.pos * C_OUT_L[l] + t.ch;
        if (m_act_conv[l][idx] != -1)
          `uvm_error("SB_DUP", $sformatf("%s L%0d pos=%0d ch=%0d produced twice", t.cp.name(), l + 1, t.pos, t.ch))
        m_act_conv[l][idx] = t.value;
      end
      CP2, CP4, CP6: begin
        l = t.layer;
        if (t.pos >= POOL_LEN_L[l]) begin
          `uvm_error("SB_F6", $sformatf("%s L%0d: pool output at position %0d (incomplete trailing window not discarded)",
                                        t.cp.name(), l + 1, t.pos))
          return;
        end
        idx = t.pos * C_OUT_L[l] + t.ch;
        if (m_act_pool[l][idx] != -1)
          `uvm_error("SB_DUP", $sformatf("%s L%0d pos=%0d ch=%0d produced twice", t.cp.name(), l + 1, t.pos, t.ch))
        m_act_pool[l][idx] = t.value;
      end
      CP7: begin
        m_act_gap  = t.gap_sum;
        m_have_cp7 = 1;
      end
      CP8: begin
        m_act_logit = t.value;
        m_have_cp8  = 1;
      end
      default: ;
    endcase
  endfunction

  virtual function void write_ctx(afib_window_ctx c);
    m_ctx_q.push_back(c);
  endfunction

  // ===========================================================================
  // Window comparison
  // ===========================================================================
  protected int unsigned m_win_err;

  protected function void mismatch(string msg);
    m_win_err++;
    if (cfg.stop_on_mismatch) `uvm_fatal("SB_MISMATCH", msg)
    if (m_win_err <= cfg.max_mismatch_print) `uvm_error("SB_MISMATCH", msg)
  endfunction

  // `produced` is explicit: -1 is only a safe "not observed" marker for the
  // unsigned conv/pool activations (0..127); the CP8 logit is signed and -1 is
  // a legal value (e.g. TP17 boundary windows), so CP7/CP8 pass their flags.
  protected function void cmp(afib_cp_e cp, int l, int pos, int ch, int exp, int act, bit produced);
    cp_cmp[cp]++;
    if (!produced) begin
      cp_err[cp]++;
      mismatch($sformatf("%s L%0d pos=%0d ch=%0d: expected %0d, never produced", cp.name(), l + 1, pos, ch, exp));
    end else if (act != exp) begin
      cp_err[cp]++;
      mismatch($sformatf("%s L%0d pos=%0d ch=%0d: expected %0d actual %0d", cp.name(), l + 1, pos, ch, exp, act));
    end
  endfunction

  protected function void finalize_window(afib_mon_txn r);
    afib_window_ctx ctx;
    afib_win_exp    exp, m2;
    string          err, d;
    int             smp[N_SAMPLES];
    bit             ok_exp;

    m_win_err = 0;
    if (m_samples.size() != N_SAMPLES) begin
      `uvm_error("SB_F14", $sformatf("valid_out after %0d accepted samples (expected %0d)", m_samples.size(), N_SAMPLES))
      clear_window();
      return;
    end
    if ($isunknown(r.pred)) `uvm_error("SB_CP9", "pred_out is X/Z at valid_out")
    foreach (smp[i]) smp[i] = m_samples[i];

    // ---- oracle selection ------------------------------------------------------
    if (m_ctx_q.size() > 0) begin
      ctx = m_ctx_q.pop_front();
    end else begin
      if (!cfg.allow_no_ctx)
        `uvm_error("SB_CTX", "window result without a window context (sequence contract broken)")
      ctx = afib_window_ctx::type_id::create("ctx");
      ctx.name = "anonymous";
    end
    exp = afib_win_exp::type_id::create("exp");
    if (ctx.mode == SB_FILE) begin
      n_file++;
      ok_exp = exp.load_files(ctx.vec_dir, err);
      if (ok_exp && exp.hash32 != "" && exp.hash32.atohex() != AFIB_PARAM_HASH32) begin
        `uvm_error("TP23", $sformatf("%s: vector hash %s != RTL %08h", ctx.vec_dir, exp.hash32, AFIB_PARAM_HASH32))
      end
      if (ok_exp) begin
        foreach (smp[i]) if (8'(smp[i]) !== 8'(exp.in_s[i])) begin
          `uvm_error("SB_STIM", $sformatf("%s: accepted sample %0d = %0d, in.hex = %0d (stimulus does not match the vector window)",
                                          ctx.name, i, 8'(smp[i]), 8'(exp.in_s[i])))
          ok_exp = 0;
          break;
        end
      end
      if (ok_exp && cfg.m2_xcheck) begin
        m2 = afib_win_exp::type_id::create("m2");
        if (!m2.run_dpi(smp, err)) `uvm_error("SB_M2", err)
        else if ((d = exp.diff(m2)) != "") `uvm_error("SB_M1M2", $sformatf("%s: M1 != M2 at %s", ctx.name, d))
      end
    end else begin
      n_dpi++;
      ok_exp = exp.run_dpi(smp, err);
    end
    if (!ok_exp) begin
      `uvm_error("SB_REF", $sformatf("%s: no expected values (%s)", ctx.name, err))
      n_win_fail++;
      clear_window();
      return;
    end

    // ---- compare in pipeline order ---------------------------------------------
    for (int l = 0; l < 3; l++) begin
      for (int i = 0; i < CONSUMED_L[l] * C_OUT_L[l]; i++)
        cmp(afib_cp_e'(1 + 2 * l), l, i / C_OUT_L[l], i % C_OUT_L[l], exp.conv[l][i], m_act_conv[l][i],
            m_act_conv[l][i] != -1);
      for (int i = 0; i < POOL_LEN_L[l] * C_OUT_L[l]; i++)
        cmp(afib_cp_e'(2 + 2 * l), l, i / C_OUT_L[l], i % C_OUT_L[l], exp.pool[l][i], m_act_pool[l][i],
            m_act_pool[l][i] != -1);
    end
    for (int c = 0; c < 16; c++)
      cmp(CP7, 3, 0, c, exp.gap_sum[c], m_act_gap[c], m_have_cp7);
    cmp(CP8, 3, 0, 0, exp.logit, m_act_logit, m_have_cp8);
    cp_cmp[CP9]++;
    if (r.pred !== exp.pred[0]) begin
      cp_err[CP9]++;
      mismatch($sformatf("CP9 pred_out: expected %0d actual %0b (logit %0d)", exp.pred, r.pred, exp.logit));
    end
    if (m_have_cp8 && (r.pred !== (m_act_logit >= 0)))
      mismatch($sformatf("F7: pred_out=%0b inconsistent with DUT logit %0d", r.pred, m_act_logit));

    last_logit = m_have_cp8 ? m_act_logit : exp.logit;
    last_pred  = r.pred;
    if (m_win_err == 0) begin
      n_win_pass++;
      `uvm_info("SB", $sformatf("window %0d %s [%s] PASS: logit=%0d pred=%0b (%s)",
                                r.window_idx, ctx.name, ctx.tag, exp.logit, r.pred, exp.src), UVM_LOW)
    end else begin
      n_win_fail++;
      `uvm_error("SB", $sformatf("window %0d %s [%s] FAIL: %0d mismatches (%s)",
                                 r.window_idx, ctx.name, ctx.tag, m_win_err, exp.src))
    end
    clear_window();
  endfunction

  // ===========================================================================
  // End of test
  // ===========================================================================
  virtual function void check_phase(uvm_phase phase);
    super.check_phase(phase);
    if (m_ctx_q.size() != 0)
      `uvm_error("SB_EOT", $sformatf("%0d window contexts never consumed (missing results)", m_ctx_q.size()))
    if (m_cp0_pend.size() != 0)
      `uvm_error("SB_EOT", $sformatf("%0d accepted samples without CP0", m_cp0_pend.size()))
    if (m_samples.size() != 0 && !cfg.expect_open_window)
      `uvm_error("SB_EOT", $sformatf("test ended inside a window (%0d accepted samples)", m_samples.size()))
    if (n_results != n_full_windows - n_aborted_full)
      `uvm_error("SB_F14", $sformatf("%0d results for %0d complete windows (%0d aborted by reset)",
                                     n_results, n_full_windows, n_aborted_full))
    if (n_win_pass + n_win_fail < cfg.min_results)
      `uvm_error("SB_VACUOUS", $sformatf("only %0d windows compared, test requires %0d",
                                         n_win_pass + n_win_fail, cfg.min_results))
  endfunction

  virtual function void report_phase(uvm_phase phase);
    string s;
    afib_cp_e cpn;
    s = $sformatf("\n  ---------------- AFIB SCOREBOARD ----------------\n");
    s = {s, $sformatf("  accepted samples     : %0d\n", n_samples)};
    s = {s, $sformatf("  windows pass / fail  : %0d / %0d  (file %0d, dpi %0d)\n", n_win_pass, n_win_fail, n_file, n_dpi)};
    s = {s, $sformatf("  windows aborted      : %0d (full %0d)\n", n_aborted, n_aborted_full)};
    s = {s, $sformatf("  CP0 ok / err         : %0d / %0d\n", n_cp0_ok, n_cp0_err)};
    for (int i = 1; i < 10; i++) begin
      cpn = afib_cp_e'(i);
      s = {s, $sformatf("  %s compared / err    : %0d / %0d\n", cpn.name(), cp_cmp[i], cp_err[i])};
    end
    s = {s, $sformatf("  discarded conv outs  : %0d (SPEC-18, not compared)\n", n_discard_total)};
    s = {s, $sformatf("  max busy per sample  : %0d cycles (bound %0d)\n", max_busy_sample, MAX_SAMPLE_CYC)};
    s = {s, $sformatf("  max busy end-of-win  : %0d cycles (bound %0d)\n", max_busy_eow, MAX_EOW_CYC)};
    s = {s, "  ------------------------------------------------"};
    `uvm_info("SB_REPORT", s, UVM_NONE)
  endfunction
endclass : afib_scoreboard
