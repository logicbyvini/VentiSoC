// =============================================================================
// Class: afib_fsm_txn
//
// FSM / protocol / power event from the probe monitor (cg_fsm, cg_protocol,
// cg_power, cg_boundary flush bins). Published on events only (not every
// clock); the information is equivalent to per-clock sampling of the state.
// =============================================================================
class afib_fsm_txn extends uvm_sequence_item;
  `uvm_object_utils(afib_fsm_txn)

  afib_fsm_ev_e      ev;
  afib_pkg::state_t  from;
  afib_pkg::state_t  to;
  afib_pkg::layer_e  layer;        // layer_idx after the event
  int unsigned       dwell;        // cycles spent in `from`
  int unsigned       sample_cnt;   // DUT sample counter at the event

  function new(string name = "afib_fsm_txn");
    super.new(name);
  endfunction

  virtual function string convert2string();
    return $sformatf("%s %s -> %s (dwell %0d) layer=%s", ev.name(), from.name(), to.name(),
                     dwell, layer.name());
  endfunction
endclass : afib_fsm_txn
