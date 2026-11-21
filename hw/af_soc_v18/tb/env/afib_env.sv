// =============================================================================
// Class: afib_env
//
// Top-level environment (vPlan Figure 1): serial agent, probe monitor,
// checkpoint scoreboard and coverage collector.
//
// Analysis connections:
//   agent.mon.ap      -> scoreboard.mon_imp, coverage.mon_imp
//   probe_mon.cp_ap   -> scoreboard.cp_imp,  coverage.cp_imp
//   probe_mon.fsm_ap  -> coverage.fsm_imp
//   agent.sqr.ctx_ap  -> scoreboard.ctx_imp, coverage.ctx_imp
// =============================================================================
class afib_env extends uvm_env;
  `uvm_component_utils(afib_env)

  afib_env_cfg       cfg;
  afib_agent         agent;
  afib_probe_monitor probe_mon;
  afib_scoreboard    sb;
  afib_cov           cov;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(afib_env_cfg)::get(this, "", "env_cfg", cfg))
      `uvm_fatal("NOCFG", "afib_env_cfg not found")
    uvm_config_db#(afib_agent_cfg)::set(this, "agent", "cfg", cfg.agt_cfg);
    uvm_config_db#(afib_env_cfg)::set(this, "*", "env_cfg", cfg);
    agent     = afib_agent::type_id::create("agent", this);
    probe_mon = afib_probe_monitor::type_id::create("probe_mon", this);
    if (cfg.has_scoreboard) sb  = afib_scoreboard::type_id::create("sb", this);
    if (cfg.has_coverage)   cov = afib_cov::type_id::create("cov", this);
  endfunction

  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if (sb != null) begin
      agent.mon.ap.connect(sb.mon_imp);
      probe_mon.cp_ap.connect(sb.cp_imp);
      if (agent.sqr != null) agent.sqr.ctx_ap.connect(sb.ctx_imp);
    end
    if (cov != null) begin
      agent.mon.ap.connect(cov.mon_imp);
      probe_mon.cp_ap.connect(cov.cp_imp);
      probe_mon.fsm_ap.connect(cov.fsm_imp);
      if (agent.sqr != null) agent.sqr.ctx_ap.connect(cov.ctx_imp);
    end
  endfunction
endclass : afib_env
