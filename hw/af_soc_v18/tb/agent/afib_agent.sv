// =============================================================================
// Class: afib_agent
//
// Serial host agent: sequencer + driver when active, monitor always.
// Configuration: <afib_agent_cfg> under key "cfg" (propagated to children).
// =============================================================================
class afib_agent extends uvm_agent;
  `uvm_component_utils(afib_agent)

  afib_agent_cfg  cfg;
  afib_sequencer  sqr;
  afib_driver     drv;
  afib_monitor    mon;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(afib_agent_cfg)::get(this, "", "cfg", cfg))
      `uvm_fatal("NOCFG", "afib_agent_cfg not found")
    is_active = cfg.is_active;
    uvm_config_db#(afib_agent_cfg)::set(this, "*", "cfg", cfg);
    mon = afib_monitor::type_id::create("mon", this);
    if (get_is_active() == UVM_ACTIVE) begin
      sqr = afib_sequencer::type_id::create("sqr", this);
      drv = afib_driver::type_id::create("drv", this);
    end
  endfunction

  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if (get_is_active() == UVM_ACTIVE) begin
      drv.seq_item_port.connect(sqr.seq_item_export);
      sqr.cfg = cfg;
    end
  endfunction
endclass : afib_agent
