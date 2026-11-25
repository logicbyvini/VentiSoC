// =============================================================================
// Class: afib_driver
//
// Serial host driver (vPlan Table 6, assumptions A1-A4).
//
// Protocol per item:
//   1. Wait until `busy` = 0 (A4). The decision is taken on the falling edge
//      (afib_if.drv_cb), where `busy` already reflects the state produced by
//      the last rising edge, so the byte is guaranteed to start in IDLE.
//   2. Idle gap of `gap_cycles` (valid_in = 0, optional `en` = 0).
//   3. Optional arming cycle (first_bit_offset, SPEC-01), then 8 bits MSB
//      first with valid_in = 1 on consecutive cycles (A2/A3), optional
//      SPEC-02 stall.
//   4. Post-byte knobs while busy: protocol violation (valid_in garbage,
//      TP11) and/or `en` low (SPEC-10). They stop as soon as busy = 0 is
//      observed, so garbage can never be sampled in IDLE (would be a wake-up).
//   5. Optional reset injection (TP13).
//
// Resets:
//   - injected by the item: asserted on a falling edge (asynchronous for the
//     DUT), held `rst_len` cycles, released, then the driver waits for the
//     synchroniser (cfg.rst_sync_stages + cfg.post_rst_idle);
//   - external (top-level): the current item is abandoned, outputs go idle.
// =============================================================================
class afib_driver extends uvm_driver #(afib_seq_item);
  `uvm_component_utils(afib_driver)

  afib_agent_cfg        cfg;
  virtual afib_if       vif;
  virtual afib_probe_if pvif;

  protected bit     m_injecting;      // a reset is being driven by this driver
  protected longint m_edge_time = -1; // time of the last falling edge consumed
  protected int unsigned m_n_items, m_n_resets, m_n_viol;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(afib_agent_cfg)::get(this, "", "cfg", cfg))
      `uvm_fatal("NOCFG", "afib_agent_cfg not found")
    vif  = cfg.vif;
    pvif = cfg.probe_vif;
    if (vif == null) `uvm_fatal("NOVIF", "cfg.vif is null")
  endfunction

  virtual task run_phase(uvm_phase phase);
    // Known values from time 0 (before the first falling edge).
    vif.en       = 1'b0;
    vif.valid_in = 1'b0;
    vif.data_in  = 1'b0;
    forever begin
      seq_item_port.get_next_item(req);
      `uvm_info("DRV", req.convert2string(), UVM_HIGH)
      wait_reset_released();
      fork
        drive_item(req);
        begin
          @(negedge vif.rst_n iff !m_injecting);
          `uvm_info("DRV", "external reset: item abandoned", UVM_MEDIUM)
        end
      join_any
      disable fork;
      drive_idle(1'b1);
      m_n_items++;
      seq_item_port.item_done();
    end
  endtask

  // ---------------------------------------------------------------------------
  // Task: tick
  // Advances to the next falling edge (drv_cb event) and records it.
  protected task tick();
    @(vif.drv_cb);
    m_edge_time = $time;
  endtask

  // Task: sync_edge
  // Makes sure the caller stands on a falling edge (no extra cycle when the
  // previous item ended on this very edge, so gap = 0 is reachable).
  protected task sync_edge();
    if (m_edge_time != longint'($time)) tick();
  endtask

  protected task drive_idle(bit en_val);
    vif.drv_cb.valid_in <= 1'b0;
    vif.drv_cb.data_in  <= 1'b0;
    vif.drv_cb.en       <= en_val;
  endtask

  protected task wait_reset_released();
    if (vif.rst_n !== 1'b1) begin
      drive_idle(1'b0);
      wait (vif.rst_n === 1'b1);
      repeat (cfg.rst_sync_stages + cfg.post_rst_idle) tick();
    end
  endtask

  // Waits (on falling edges) until the DUT is idle. valid_in is low meanwhile.
  protected task wait_idle();
    while (vif.drv_cb.busy !== 1'b0) tick();
  endtask

  protected task do_reset(int unsigned len, string where);
    `uvm_info("DRV", $sformatf("injecting reset (%s), %0d cycles", where, len), UVM_MEDIUM)
    m_injecting = 1'b1;
    vif.rst_n  <= 1'b0;
    drive_idle(1'b1);
    repeat (len) tick();
    vif.rst_n  <= 1'b1;
    repeat (cfg.rst_sync_stages + cfg.post_rst_idle) tick();
    m_injecting = 1'b0;
    m_n_resets++;
  endtask

  // ---------------------------------------------------------------------------
  protected task drive_item(afib_seq_item it);
    int unsigned n_post;

    // 1. A4: never start a byte while busy.
    sync_edge();
    wait_idle();

    // 2. Inter-byte gap.
    repeat (it.gap_cycles) begin
      vif.drv_cb.valid_in <= 1'b0;
      vif.drv_cb.en       <= !it.en_off_in_gap;
      tick();
    end

    // 3. Byte, MSB first. The FSM is in IDLE here: valid_in has been low since
    //    busy was last observed low.
    vif.drv_cb.en <= it.en;
    if (cfg.first_bit_offset != 0) begin
      repeat (cfg.first_bit_offset) begin
        vif.drv_cb.valid_in <= 1'b1;      // arming cycle(s), data ignored
        vif.drv_cb.data_in  <= 1'b0;
        tick();
      end
    end
    for (int b = 7; b >= 0; b--) begin
      if (it.rst_kind == RST_MID_BYTE && (7 - b) == it.rst_bit && it.rst_bit != 0) begin
        do_reset(it.rst_len, $sformatf("mid-byte after %0d bits", it.rst_bit));
        return;
      end
      vif.drv_cb.valid_in <= 1'b1;
      vif.drv_cb.data_in  <= it.data[b];
      tick();
      if (it.stall_cycles != 0 && b != 0 && (7 - b) == it.stall_after_bit) begin
        repeat (it.stall_cycles) begin
          vif.drv_cb.valid_in <= 1'b0;
          tick();
        end
      end
    end
    vif.drv_cb.valid_in <= 1'b0;
    vif.drv_cb.data_in  <= 1'b0;
    vif.drv_cb.en       <= 1'b1;

    // 4. Post-byte knobs, only while busy is observed high.
    n_post = (it.busy_viol_cycles > it.en_off_busy_cycles) ? it.busy_viol_cycles : it.en_off_busy_cycles;
    for (int unsigned k = 0; k < n_post; k++) begin
      if (it.en == 1'b0 || vif.drv_cb.busy !== 1'b1) break;
      vif.drv_cb.valid_in <= (k < it.busy_viol_cycles);
      vif.drv_cb.data_in  <= $urandom_range(1, 0);
      vif.drv_cb.en       <= !(k < it.en_off_busy_cycles);
      if (k < it.busy_viol_cycles) m_n_viol++;
      tick();
    end
    drive_idle(1'b1);

    // 5. Reset injection after the byte.
    case (it.rst_kind)
      RST_MID_BYTE: if (it.rst_bit == 0) do_reset(it.rst_len, "right after the byte");
      RST_AFTER_BYTE: begin
        repeat (it.rst_delay) tick();
        do_reset(it.rst_len, $sformatf("%0d cycles after the byte", it.rst_delay));
      end
      RST_AT_STATE: reset_at_state(it);
      default: ;
    endcase
  endtask

  // State-targeted reset: waits (falling edges) for the FSM to be in
  // it.rst_state, skipping it.rst_delay cycles of that state, then resets.
  protected task reset_at_state(afib_seq_item it);
    int unsigned seen = 0;
    if (pvif == null) begin
      `uvm_error("DRV", "RST_AT_STATE requires cfg.probe_vif")
      return;
    end
    for (int unsigned t = 0; t < cfg.rst_state_timeout; t++) begin
      tick();
      // Raw read on the falling edge: the FSM state register is stable here.
      if (pvif.state == it.rst_state) begin
        if (seen++ >= it.rst_delay) begin
          do_reset(it.rst_len, $sformatf("in state %s", it.rst_state.name()));
          return;
        end
      end else if (it.rst_state != afib_pkg::IDLE && vif.drv_cb.busy !== 1'b1) begin
        break;   // the busy period ended without reaching the target state
      end
    end
    `uvm_warning("DRV", $sformatf("RST_AT_STATE: state %s not reached, no reset", it.rst_state.name()))
  endtask

  virtual function void report_phase(uvm_phase phase);
    `uvm_info("DRV", $sformatf("items=%0d injected_resets=%0d busy_violation_cycles=%0d",
                               m_n_items, m_n_resets, m_n_viol), UVM_LOW)
  endfunction
endclass : afib_driver
