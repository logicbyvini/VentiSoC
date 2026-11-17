// =============================================================================
// Class: afib_probe_monitor
//
// White-box monitor (vPlan Table 6): samples CP0-CP8 from <afib_probe_if>
// (bound by afib_dv_bind, never hierarchical paths) and publishes them with
// (layer, channel, position) tags, plus FSM/protocol events for coverage.
//
// Sampling points (vPlan Table 3):
//   CP0      first edge after SHIFT_IN is left (deser_q holds the full byte).
//   CP1/3/5  INTER_PROC of a conv layer (`proc_en`, relu_q), position counted
//            per layer: one position = C_out INTER_PROC cycles.
//   CP2/4/6  `pool_vld[l]` (same cycle), pool position = conv position / 3.
//   CP7/CP8  INTER_PROC of the FC (gap_sum final, acc_q = logit).
// Window counters restart on TX_OUT and on core reset.
// =============================================================================
class afib_probe_monitor extends uvm_monitor;
  `uvm_component_utils(afib_probe_monitor)

  uvm_analysis_port #(afib_cp_txn)  cp_ap;
  uvm_analysis_port #(afib_fsm_txn) fsm_ap;

  afib_env_cfg          cfg;
  virtual afib_probe_if vif;

  protected int unsigned m_n_cp;

  // State of the FSM at the asynchronous reset assertion (cg_fsm.cp_rst_state).
  // Captured on the rst_n falling edge in the active region: the DUT clears its
  // synchroniser with a nonblocking assignment, so `state` still holds the
  // pre-reset value here. The #1step sample of the next rising edge cannot be
  // used: it would report the state of the edge *before* the reset, i.e. the
  // predecessor of 1-cycle states such as FLUSH and TX_OUT.
  protected state_t m_rst_state = IDLE;
  protected bit     m_rst_seen;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    cp_ap  = new("cp_ap", this);
    fsm_ap = new("fsm_ap", this);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(afib_env_cfg)::get(this, "", "env_cfg", cfg))
      `uvm_fatal("NOCFG", "afib_env_cfg not found")
    vif = cfg.probe_vif;
    if (vif == null) `uvm_fatal("NOVIF", "cfg.probe_vif is null (afib_dv_bind not bound?)")
  endfunction

  protected function void pub_fsm(afib_fsm_ev_e ev, state_t from, state_t to, int unsigned dwell);
    afib_fsm_txn t = afib_fsm_txn::type_id::create("fsm_txn");
    t.ev         = ev;
    t.from       = from;
    t.to         = to;
    t.dwell      = dwell;
    t.layer      = vif.mon_cb.layer_idx;
    t.sample_cnt = vif.mon_cb.sample_cnt;
    fsm_ap.write(t);
  endfunction

  protected function afib_cp_txn mk_cp(afib_cp_e cp, int layer, int ch, int pos, int value);
    afib_cp_txn t = afib_cp_txn::type_id::create("cp_txn");
    t.cp    = cp;
    t.layer = layer;
    t.ch    = ch;
    t.pos   = pos;
    t.value = value;
    m_n_cp++;
    return t;
  endfunction

  protected task capture_rst_state();
    forever begin
      @(negedge vif.rst_n);
      m_rst_state = state_t'(vif.state);
      m_rst_seen  = 1'b1;
    end
  endtask

  virtual task run_phase(uvm_phase phase);
    fork capture_rst_state(); join_none
    main_loop();
  endtask

  protected task main_loop();
    state_t      prev   = IDLE;
    state_t      st;
    int unsigned dwell  = 0;
    bit          in_rst = 1'b1;
    int          pos[3] = '{0, 0, 0};
    int          cp0_idx = 0;
    afib_cp_txn  t;

    forever begin
      @(vif.mon_cb);

      if (vif.mon_cb.rst_core_n !== 1'b1) begin
        if (!in_rst) pub_fsm(FSM_RESET, m_rst_seen ? m_rst_state : prev, IDLE, dwell);
        m_rst_seen = 1'b0;
        in_rst = 1'b1; prev = IDLE; dwell = 0; pos = '{0, 0, 0}; cp0_idx = 0;
        continue;
      end
      in_rst = 1'b0;
      st     = vif.mon_cb.state;

      // ---- FSM / protocol events -------------------------------------------
      if (st != prev) begin
        pub_fsm(FSM_TRANS, prev, st, dwell);
        dwell = 1;
      end else begin
        dwell++;
      end
      if (vif.mon_cb.valid_in === 1'b1 && !(st inside {IDLE, SHIFT_IN}))
        pub_fsm(FSM_VALID_BUSY, st, st, 0);
      if (st == IDLE && vif.mon_cb.valid_in === 1'b1 && vif.mon_cb.en !== 1'b1)
        pub_fsm(FSM_EN0_VALID, st, st, 0);

      // ---- CP0 ---------------------------------------------------------------
      if (prev == SHIFT_IN && st != SHIFT_IN) begin
        cp_ap.write(mk_cp(CP0, 0, 0, cp0_idx++, int'(vif.mon_cb.deser_q)));
      end

      // ---- CP1..CP8 ------------------------------------------------------------
      if (vif.mon_cb.proc_en === 1'b1) begin
        if (vif.mon_cb.layer_idx != LAYER_FC) begin
          int l, c;
          l = int'(vif.mon_cb.layer_idx);
          c = int'(vif.mon_cb.oc_idx);
          t = mk_cp(afib_cp_e'(1 + 2 * l), l, c, pos[l], int'(vif.mon_cb.relu_q));
          t.acc     = int'(vif.mon_cb.acc_q);
          t.shifted = int'(vif.mon_cb.shifted);
          t.sat     = int'(vif.mon_cb.sat_q);
          cp_ap.write(t);
          if (vif.mon_cb.pool_vld[l] === 1'b1)
            cp_ap.write(mk_cp(afib_cp_e'(2 + 2 * l), l, c, pos[l] / 3, int'(vif.mon_cb.pool_q)));
          if (c == C_OUT_L[l] - 1) pos[l]++;
        end else begin
          t = mk_cp(CP7, 3, 0, 0, 0);
          foreach (t.gap_sum[i]) t.gap_sum[i] = int'(vif.mon_cb.gap_sum[i]);
          cp_ap.write(t);
          cp_ap.write(mk_cp(CP8, 3, 0, 0, int'(vif.mon_cb.logit)));
        end
      end

      if (st == TX_OUT) begin
        pos     = '{0, 0, 0};
        cp0_idx = 0;
      end
      prev = st;
    end
  endtask

  virtual function void report_phase(uvm_phase phase);
    `uvm_info("PMON", $sformatf("checkpoints published=%0d", m_n_cp), UVM_LOW)
  endfunction
endclass : afib_probe_monitor
