// =============================================================================
// Class: afib_sequencer
//
// Standard sequencer plus an analysis port through which window sequences
// publish their <afib_window_ctx> (p_sequencer.ctx_ap.write(ctx)). This keeps
// sequences free of component handles while the scoreboard stays the only
// owner of the expected values.
// =============================================================================
class afib_sequencer extends uvm_sequencer #(afib_seq_item);
  `uvm_component_utils(afib_sequencer)

  uvm_analysis_port #(afib_window_ctx) ctx_ap;
  afib_agent_cfg                       cfg;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    ctx_ap = new("ctx_ap", this);
  endfunction
endclass : afib_sequencer
