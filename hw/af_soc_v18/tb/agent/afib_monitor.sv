// =============================================================================
// Class: afib_monitor
//
// Passive pin monitor (vPlan Table 6). Black box: uses only the 8 pins.
//
// Reconstruction rules (rising edge, #1step samples = what the DUT flops see):
//   - Core reset: the pins are ignored while rst_n = 0 and during the
//     cfg.rst_sync_stages edges after its release (DUT synchroniser, SPEC-12).
//   - Wake-up: `busy` = 0 && `en` && `valid_in` starts a byte. With
//     first_bit_offset = 0 that edge samples bit 7 (SPEC-01, MSB_ON_WAKE).
//   - Inside a byte each edge with `valid_in` = 1 samples the next bit, MSB
//     first; `valid_in` = 0 stalls (SPEC-02). The byte is *accepted* after 8
//     bits -> MON_SAMPLE.
//   - `valid_in` while busy outside a byte, or with `en` = 0 in IDLE, is not a
//     capture (F15) and produces no sample.
//   - `valid_out` = 1 -> MON_RESULT with `pred_out`; window counters restart.
//   - Falling `busy` -> MON_BUSY_DONE with the busy-period length (F17).
//
// The accepted samples are the stimulus of the DPI-C reference model (vPlan
// 6.1, DPI mode): the scoreboard predicts from what the DUT accepted, not
// from what the sequence intended.
// =============================================================================
class afib_monitor extends uvm_monitor;
  `uvm_component_utils(afib_monitor)

  uvm_analysis_port #(afib_mon_txn) ap;

  afib_agent_cfg  cfg;
  virtual afib_if vif;

  protected int unsigned m_n_samples, m_n_results, m_n_resets;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    ap = new("ap", this);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(afib_agent_cfg)::get(this, "", "cfg", cfg))
      `uvm_fatal("NOCFG", "afib_agent_cfg not found")
    vif = cfg.vif;
    if (vif == null) `uvm_fatal("NOVIF", "cfg.vif is null")
  endfunction

  protected function afib_mon_txn mk(afib_mon_kind_e k);
    afib_mon_txn t = afib_mon_txn::type_id::create("mon_txn");
    t.kind = k;
    return t;
  endfunction

  virtual task run_phase(uvm_phase phase);
    bit              in_rst      = 1'b1;
    int unsigned     rel_edges   = 0;      // edges since rst_n release
    bit              in_byte     = 1'b0;
    int              arm         = 0;      // pending arming cycles (SPEC-01)
    int unsigned     nbits       = 0;
    bit [7:0]        sh          = '0;
    int unsigned     idle_cnt    = 0;
    int unsigned     busy_len    = 0;
    logic            busy_prev   = 1'b0;
    int unsigned     win_samples = 0;
    int unsigned     win_idx     = 0;
    afib_mon_txn     t;

    forever begin
      @(vif.mon_cb);

      // ---- reset and synchroniser -------------------------------------------
      if (vif.mon_cb.rst_n !== 1'b1) begin
        if (!in_rst) begin
          t = mk(MON_RESET);
          t.window_idx = win_idx;
          t.sample_idx = win_samples;
          `uvm_info("MON", t.convert2string(), UVM_MEDIUM)
          ap.write(t);
          m_n_resets++;
          if (win_samples != 0) win_idx++;
        end
        in_rst = 1'b1; rel_edges = 0; in_byte = 1'b0; nbits = 0;
        win_samples = 0; idle_cnt = 0; busy_len = 0; busy_prev = 1'b0;
        continue;
      end
      if (rel_edges < cfg.rst_sync_stages) begin
        rel_edges++;
        continue;
      end
      in_rst = 1'b0;

      // ---- result ------------------------------------------------------------
      if (vif.mon_cb.valid_out === 1'b1) begin
        t = mk(MON_RESULT);
        t.window_idx = win_idx;
        t.sample_idx = win_samples;
        t.pred       = vif.mon_cb.pred_out;
        `uvm_info("MON", t.convert2string(), UVM_MEDIUM)
        ap.write(t);
        m_n_results++;
        win_idx++;
        win_samples = 0;
      end

      // ---- byte reconstruction ----------------------------------------------
      if (!in_byte) begin
        if (vif.mon_cb.busy === 1'b0 && vif.mon_cb.en === 1'b1 && vif.mon_cb.valid_in === 1'b1) begin
          in_byte = 1'b1;
          nbits   = 0;
          arm     = cfg.first_bit_offset;
          if (arm == 0) begin
            sh[7] = vif.mon_cb.data_in;
            nbits = 1;
          end else begin
            arm--;
          end
        end else if (vif.mon_cb.busy === 1'b0) begin
          idle_cnt++;
        end
      end else if (vif.mon_cb.valid_in === 1'b1) begin
        if (arm > 0) begin
          arm--;
        end else begin
          sh[7 - nbits] = vif.mon_cb.data_in;
          nbits++;
        end
      end
      if (in_byte && nbits == 8) begin
        t = mk(MON_SAMPLE);
        t.data       = sh;
        t.sample_idx = win_samples;
        t.window_idx = win_idx;
        t.gap_cycles = idle_cnt;
        `uvm_info("MON", t.convert2string(), UVM_HIGH)
        ap.write(t);
        m_n_samples++;
        win_samples++;
        in_byte  = 1'b0;
        idle_cnt = 0;
      end

      // ---- busy period ---------------------------------------------------------
      if (vif.mon_cb.busy === 1'b1) begin
        busy_len++;
      end else if (busy_prev === 1'b1) begin
        t = mk(MON_BUSY_DONE);
        t.busy_cycles = busy_len;
        t.window_idx  = win_idx;
        ap.write(t);
        busy_len = 0;
      end
      busy_prev = vif.mon_cb.busy;
    end
  endtask

  virtual function void report_phase(uvm_phase phase);
    `uvm_info("MON", $sformatf("accepted samples=%0d results=%0d resets=%0d",
                               m_n_samples, m_n_results, m_n_resets), UVM_LOW)
  endfunction
endclass : afib_monitor
