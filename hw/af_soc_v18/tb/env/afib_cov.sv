// =============================================================================
// Class: afib_cov
//
// Functional coverage model of vPlan Section 7 (Table 10). One covergroup per
// table row, names verbatim. Event-based sampling: the probe monitor publishes
// FSM transitions and checkpoints, which carry the same information as
// per-clock sampling of the hooks at a fraction of the cost.
//
// Reachability rule (vPlan 7): cg_acc bins are derived from the *reachable*
// accumulator range of each layer, computed here from the hardwired
// parameters of afib_pkg:
//    A_max = max_c ( b_c + sum_i max(w_i x_max, w_i x_min) ), A_min symmetric,
// with x in [-128, 127] for Conv1, [0, 127] for Conv2/3 (post-ReLU) and
// [0, 109] for the FC (GAP >> 6). Conv1 extremes are reachable through the
// pins (weight-matched patterns, TP07); for Conv2/Conv3/FC the analytic bound
// is not necessarily reachable; unreachable 5 % bins are waived with evidence in
// tb/cov/afib_cov_waivers.el + tb/cov/README.md (AFIB-COV-W1..W5, `make prove-acc`).
// =============================================================================
`uvm_analysis_imp_decl(_cov_mon)
`uvm_analysis_imp_decl(_cov_cp)
`uvm_analysis_imp_decl(_cov_fsm)
`uvm_analysis_imp_decl(_cov_ctx)

class afib_cov extends uvm_component;
  `uvm_component_utils(afib_cov)

  uvm_analysis_imp_cov_mon #(afib_mon_txn,    afib_cov) mon_imp;
  uvm_analysis_imp_cov_cp  #(afib_cp_txn,     afib_cov) cp_imp;
  uvm_analysis_imp_cov_fsm #(afib_fsm_txn,    afib_cov) fsm_imp;
  uvm_analysis_imp_cov_ctx #(afib_window_ctx, afib_cov) ctx_imp;

  afib_env_cfg cfg;

  typedef enum {ACC_LOW5, ACC_NEG, ACC_ZERO, ACC_POS, ACC_TOP5} acc_bin_e;
  typedef enum {OUT_TP, OUT_TN, OUT_FP, OUT_FN} outcome_e;
  typedef enum {PEV_VALID_BUSY, PEV_EN0_VALID, PEV_BACK2BACK, PEV_RST_MID_WIN} prot_ev_e;
  typedef enum {PWR_GATE_ON, PWR_GATE_OFF, PWR_WAKE_LONG_IDLE} pwr_ev_e;

  // Reachable accumulator range per layer (0..2 conv, 3 FC).
  longint acc_min[4], acc_max[4];

  // Pool-window history and last pooled value per (layer, channel).
  protected int m_hist[3][16][3];
  protected int m_last_pool[3][16];
  protected afib_window_ctx m_ctx_q[$];
  protected int  m_last_logit;
  protected bit  m_after_result;

  // ===========================================================================
  // Group: Covergroups (vPlan Table 10)
  // ===========================================================================

  // F1, F15
  covergroup cg_input with function sample(int v, int unsigned gap);
    option.per_instance = 1;
    cp_value: coverpoint v {
      bins min      = {-128};
      bins neg      = {[-127:-1]};
      bins zero     = {0};
      bins pos      = {[1:126]};
      bins max      = {127};
    }
    cp_gap: coverpoint gap {
      bins g0       = {0};
      bins g1       = {1};
      bins short_g  = {[2:15]};
      bins medium_g = {[16:1023]};
      bins long_g   = {[1024:$]};
    }
  endgroup

  // F2, F13 (FSM completed per SPEC-04: FLUSH state added by the RTL)
  covergroup cg_fsm with function sample(afib_fsm_txn t);
    option.per_instance = 1;
    cp_state: coverpoint t.to iff (t.ev == FSM_TRANS) {
      bins st[] = {IDLE, SHIFT_IN, MAC_CALC, INTER_PROC, TX_OUT, FLUSH};
    }
    cp_arc: coverpoint {t.from, t.to} iff (t.ev == FSM_TRANS) {
      bins idle_shift   = {{IDLE,       SHIFT_IN}};
      bins shift_mac    = {{SHIFT_IN,   MAC_CALC}};
      bins shift_idle   = {{SHIFT_IN,   IDLE}};
      bins mac_proc     = {{MAC_CALC,   INTER_PROC}};
      bins proc_mac     = {{INTER_PROC, MAC_CALC}};
      bins proc_idle    = {{INTER_PROC, IDLE}};
      bins proc_flush   = {{INTER_PROC, FLUSH}};
      bins proc_tx      = {{INTER_PROC, TX_OUT}};
      bins flush_mac    = {{FLUSH,      MAC_CALC}};
      bins tx_idle      = {{TX_OUT,     IDLE}};
    }
    cp_self_loop: coverpoint t.from iff (t.ev == FSM_TRANS && t.dwell > 1) {
      bins shift_in = {SHIFT_IN};
      bins mac_calc = {MAC_CALC};
      bins idle     = {IDLE};
    }
    cp_rst_state: coverpoint t.from iff (t.ev == FSM_RESET) {
      bins st[] = {IDLE, SHIFT_IN, MAC_CALC, INTER_PROC, TX_OUT, FLUSH};
    }
  endgroup

  // F3, F4
  covergroup cg_acc with function sample(int layer, acc_bin_e b);
    option.per_instance = 1;
    cp_layer: coverpoint layer { bins conv1 = {0}; bins conv2 = {1}; bins conv3 = {2}; bins fc = {3}; }
    cp_bin:   coverpoint b;
    x_layer_bin: cross cp_layer, cp_bin;
  endgroup

  // F5, F10
  covergroup cg_requant with function sample(int layer, int shifted);
    option.per_instance = 1;
    cp_layer: coverpoint layer { bins conv[] = {[0:2]}; }
    cp_pre: coverpoint shifted {
      bins below_m128 = {[$:-129]};
      bins neg        = {[-128:-1]};
      bins zero       = {0};
      bins pos        = {[1:127]};
      bins above_127  = {[128:$]};
    }
    x_layer_pre: cross cp_layer, cp_pre;
  endgroup

  // F6
  covergroup cg_pool with function sample(int layer, int winner, int ties, bit all_zero);
    option.per_instance = 1;
    cp_layer:  coverpoint layer  { bins conv[] = {[0:2]}; }
    cp_winner: coverpoint winner { bins w[] = {[0:2]}; }
    cp_ties:   coverpoint ties   { bins none = {1}; bins two_way = {2}; bins three_way = {3}; }
    cp_all_zero: coverpoint all_zero { bins all_zero = {1}; }
    x_layer_winner: cross cp_layer, cp_winner;
  endgroup

  // F6, F9. kind: 0 = conv output at a boundary position, 1 = flush, 2 = discard.
  covergroup cg_boundary with function sample(int kind, int layer, int pcls, bit disc_wins);
    option.per_instance = 1;
    cp_pos: coverpoint (layer * 4 + pcls) iff (kind == 0) {
      bins l1_pos0 = {0}; bins l1_pos1 = {1}; bins l1_n2 = {2};  bins l1_n1 = {3};
      bins l2_pos0 = {4}; bins l2_pos1 = {5}; bins l2_n2 = {6};  bins l2_n1 = {7};
      bins l3_pos0 = {8}; bins l3_pos1 = {9}; bins l3_n2 = {10}; bins l3_n1 = {11};
    }
    cp_flush: coverpoint layer iff (kind == 1) { bins conv1 = {0}; bins conv2 = {1}; bins conv3 = {2}; }
    cp_discard: coverpoint pcls iff (kind == 2) {
      bins conv2_pos498 = {0}; bins conv2_pos499 = {1}; bins conv3_pos165 = {2};
    }
    cp_discard_wins: coverpoint disc_wins iff (kind == 2) { bins would_win = {1}; }
  endgroup

  // F11
  covergroup cg_gap with function sample(int sum, int shifted);
    option.per_instance = 1;
    cp_sum: coverpoint sum {
      bins zero = {0}; bins low = {[1:2047]}; bins mid = {[2048:6399]}; bins high = {[6400:$]};
    }
    cp_shifted: coverpoint shifted { bins zero = {0}; bins mid = {[1:99]}; bins ge100 = {[100:$]}; }
  endgroup

  // F7, F8
  covergroup cg_classifier with function sample(int logit, bit pred, int outcome);
    option.per_instance = 1;
    cp_logit: coverpoint logit {
      bins very_neg = {[$:-65]};
      bins neg      = {[-64:-1]};
      bins zero     = {0};
      bins pos      = {[1:64]};
      bins very_pos = {[65:$]};
    }
    cp_pred: coverpoint pred;
    cp_outcome: coverpoint outcome iff (outcome >= 0) {
      bins tp = {OUT_TP}; bins tn = {OUT_TN}; bins fp = {OUT_FP}; bins fn = {OUT_FN};
    }
  endgroup

  // F14, F15
  covergroup cg_protocol with function sample(prot_ev_e ev, state_t st);
    option.per_instance = 1;
    cp_valid_busy: coverpoint st iff (ev == PEV_VALID_BUSY) {
      bins mac_calc = {MAC_CALC}; bins inter_proc = {INTER_PROC}; bins tx_out = {TX_OUT}; bins flush = {FLUSH};
    }
    cp_event: coverpoint ev {
      bins en0_valid = {PEV_EN0_VALID}; bins back2back = {PEV_BACK2BACK}; bins rst_mid_win = {PEV_RST_MID_WIN};
    }
  endgroup

  // F16
  covergroup cg_power with function sample(pwr_ev_e ev);
    option.per_instance = 1;
    cp_ev: coverpoint ev;
  endgroup

  // ===========================================================================
  function new(string name, uvm_component parent);
    super.new(name, parent);
    cg_input      = new();
    cg_fsm        = new();
    cg_acc        = new();
    cg_requant    = new();
    cg_pool       = new();
    cg_boundary   = new();
    cg_gap        = new();
    cg_classifier = new();
    cg_protocol   = new();
    cg_power      = new();
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    mon_imp = new("mon_imp", this);
    cp_imp  = new("cp_imp", this);
    fsm_imp = new("fsm_imp", this);
    ctx_imp = new("ctx_imp", this);
    if (!uvm_config_db#(afib_env_cfg)::get(this, "", "env_cfg", cfg))
      `uvm_fatal("NOCFG", "afib_env_cfg not found")
    compute_reachable();
  endfunction

  // Reachable accumulator bounds from the hardwired parameters (vPlan 7).
  protected function void compute_reachable();
    longint lo, hi, w, p1, p2;
    for (int l = 0; l < 4; l++) begin
      acc_min[l] = 64'sh7fff_ffff_ffff_ffff;
      acc_max[l] = -64'sh7fff_ffff_ffff_ffff;
    end
    for (int o = 0; o < C_OUT1; o++) begin
      lo = B_CONV1[o]; hi = B_CONV1[o];
      for (int k = 0; k < KERNEL_K; k++) begin
        w = W_CONV1[o][0][k]; p1 = w * -128; p2 = w * 127;
        lo += (p1 < p2) ? p1 : p2; hi += (p1 > p2) ? p1 : p2;
      end
      if (lo < acc_min[0]) acc_min[0] = lo;
      if (hi > acc_max[0]) acc_max[0] = hi;
    end
    for (int o = 0; o < C_OUT2; o++) begin
      lo = B_CONV2[o]; hi = B_CONV2[o];
      for (int i = 0; i < C_IN2; i++) for (int k = 0; k < KERNEL_K; k++) begin
        w = W_CONV2[o][i][k];
        if (w < 0) lo += w * 127; else hi += w * 127;
      end
      if (lo < acc_min[1]) acc_min[1] = lo;
      if (hi > acc_max[1]) acc_max[1] = hi;
    end
    for (int o = 0; o < C_OUT3; o++) begin
      lo = B_CONV3[o]; hi = B_CONV3[o];
      for (int i = 0; i < C_IN3; i++) for (int k = 0; k < KERNEL_K; k++) begin
        w = W_CONV3[o][i][k];
        if (w < 0) lo += w * 127; else hi += w * 127;
      end
      if (lo < acc_min[2]) acc_min[2] = lo;
      if (hi > acc_max[2]) acc_max[2] = hi;
    end
    lo = B_FC; hi = B_FC;
    for (int j = 0; j < N_FC; j++) begin
      w = W_FC[j];
      if (w < 0) lo += w * 109; else hi += w * 109;
    end
    acc_min[3] = lo; acc_max[3] = hi;
    for (int l = 0; l < 4; l++)
      `uvm_info("COV", $sformatf("reachable accumulator range layer %0d: [%0d, %0d]", l + 1, acc_min[l], acc_max[l]), UVM_MEDIUM)
  endfunction

  function acc_bin_e acc_bin(int layer, int acc);
    longint span = acc_max[layer] - acc_min[layer];
    if (acc <= acc_min[layer] + span / 20) return ACC_LOW5;
    if (acc >= acc_max[layer] - span / 20) return ACC_TOP5;
    if (acc < 0)  return ACC_NEG;
    if (acc == 0) return ACC_ZERO;
    return ACC_POS;
  endfunction

  // ===========================================================================
  // Group: Subscribers
  // ===========================================================================
  virtual function void write_cov_mon(afib_mon_txn t);
    case (t.kind)
      MON_SAMPLE: begin
        cg_input.sample(int'(t.data), t.gap_cycles);
        if (t.sample_idx == 0 && m_after_result) cg_protocol.sample(PEV_BACK2BACK, IDLE);
        m_after_result = 0;
      end
      MON_RESULT: begin
        afib_window_ctx ctx;
        int outcome = -1;
        if (m_ctx_q.size() > 0) ctx = m_ctx_q.pop_front();
        if (ctx != null && ctx.label >= 0) begin
          if (ctx.label == 1) outcome = t.pred ? OUT_TP : OUT_FN;
          else                outcome = t.pred ? OUT_FP : OUT_TN;
        end
        cg_classifier.sample(m_last_logit, t.pred, outcome);
        m_after_result = 1;
      end
      MON_RESET: begin
        if (t.sample_idx > 0 && t.sample_idx < N_SAMPLES) cg_protocol.sample(PEV_RST_MID_WIN, IDLE);
        m_after_result = 0;
      end
      default: ;
    endcase
  endfunction

  virtual function void write_cov_cp(afib_cp_txn t);
    int l, n, pcls, mx, winner, ties;
    case (t.cp)
      CP1, CP3, CP5: begin
        l = t.layer;
        n = CONV_LEN_L[l];
        cg_acc.sample(l, acc_bin(l, t.acc));
        cg_requant.sample(l, t.shifted);
        pcls = (t.pos == 0) ? 0 : (t.pos == 1) ? 1 : (t.pos == n - 2) ? 2 : (t.pos == n - 1) ? 3 : -1;
        if (pcls >= 0) cg_boundary.sample(0, l, pcls, 0);
        if (t.pos < 3 * POOL_LEN_L[l]) m_hist[l][t.ch][t.pos % 3] = t.value;
        else begin
          pcls = (l == 1) ? (t.pos - 498) : 2;
          cg_boundary.sample(2, l, pcls, t.value > m_last_pool[l][t.ch]);
        end
      end
      CP2, CP4, CP6: begin
        l  = t.layer;
        mx = m_hist[l][t.ch][0];
        winner = 0;
        for (int i = 1; i < 3; i++) if (m_hist[l][t.ch][i] > mx) begin mx = m_hist[l][t.ch][i]; winner = i; end
        ties = 0;
        for (int i = 0; i < 3; i++) if (m_hist[l][t.ch][i] == mx) ties++;
        cg_pool.sample(l, winner, ties, mx == 0);
        m_last_pool[l][t.ch] = t.value;
      end
      CP7: foreach (t.gap_sum[i]) cg_gap.sample(t.gap_sum[i], t.gap_sum[i] >> SHIFT_GAP);
      CP8: begin
        m_last_logit = t.value;
        cg_acc.sample(3, acc_bin(3, t.value));
      end
      default: ;
    endcase
  endfunction

  virtual function void write_cov_fsm(afib_fsm_txn t);
    cg_fsm.sample(t);
    case (t.ev)
      FSM_VALID_BUSY: cg_protocol.sample(PEV_VALID_BUSY, t.from);
      FSM_EN0_VALID:  cg_protocol.sample(PEV_EN0_VALID, t.from);
      FSM_TRANS: begin
        if (t.from == FLUSH && t.to == MAC_CALC) cg_boundary.sample(1, int'(t.layer), 0, 0);
        if (t.to == IDLE) cg_power.sample(PWR_GATE_ON);
        if (t.from == IDLE) begin
          cg_power.sample(PWR_GATE_OFF);
          if (t.dwell >= cfg.long_idle_cycles) cg_power.sample(PWR_WAKE_LONG_IDLE);
        end
      end
      default: ;
    endcase
  endfunction

  virtual function void write_cov_ctx(afib_window_ctx c);
    m_ctx_q.push_back(c);
  endfunction

  // ===========================================================================
  virtual function void report_phase(uvm_phase phase);
    string s;
    s = "\n  ---------------- AFIB FUNCTIONAL COVERAGE ----------------\n";
    s = {s, $sformatf("  cg_input      : %6.2f %%\n", cg_input.get_inst_coverage())};
    s = {s, $sformatf("  cg_fsm        : %6.2f %%\n", cg_fsm.get_inst_coverage())};
    s = {s, $sformatf("  cg_acc        : %6.2f %%\n", cg_acc.get_inst_coverage())};
    s = {s, $sformatf("  cg_requant    : %6.2f %%\n", cg_requant.get_inst_coverage())};
    s = {s, $sformatf("  cg_pool       : %6.2f %%\n", cg_pool.get_inst_coverage())};
    s = {s, $sformatf("  cg_boundary   : %6.2f %%\n", cg_boundary.get_inst_coverage())};
    s = {s, $sformatf("  cg_gap        : %6.2f %%\n", cg_gap.get_inst_coverage())};
    s = {s, $sformatf("  cg_classifier : %6.2f %%\n", cg_classifier.get_inst_coverage())};
    s = {s, $sformatf("  cg_protocol   : %6.2f %%\n", cg_protocol.get_inst_coverage())};
    s = {s, $sformatf("  cg_power      : %6.2f %%\n", cg_power.get_inst_coverage())};
    s = {s, "  (per-test numbers; sign-off coverage is the merged regression database)\n"};
    s = {s, "  ----------------------------------------------------------"};
    `uvm_info("COV_REPORT", s, UVM_NONE)
  endfunction
endclass : afib_cov
