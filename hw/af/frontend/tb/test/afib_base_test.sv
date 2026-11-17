// =============================================================================
// Class: afib_base_test
//
// Base of every top-level test: builds the configuration objects, the
// environment, owns the run-phase objection and the end-of-test drain, and
// prints the pass/fail verdict from the UVM report server.
//
// Plusargs:
//   +AFIB_VEC_DIR=<dir>       M1 vector set (default build/gen/tb_vectors).
//   +AFIB_NUM_WIN=<n>         windows per randomized test (default per test).
//   +AFIB_MAX_WIN=<n>         cap on file windows (TP05, TP17).
//   +AFIB_STOP_ON_MISMATCH    uvm_fatal on the first checkpoint mismatch.
//   +AFIB_NO_M2_XCHECK        skip the M1 == M2 cross-check in file mode.
//   +AFIB_NO_COV              build without the coverage collector.
// =============================================================================
class afib_base_test extends uvm_test;
  `uvm_component_utils(afib_base_test)

  afib_env              env;
  afib_env_cfg          cfg;
  afib_agent_cfg        acfg;
  virtual afib_if       vif;
  virtual afib_probe_if pvif;

  int unsigned num_win = 0;           // 0 = test default
  int unsigned max_win = 0;           // 0 = no cap
  int unsigned drain_idle_cycles = 50;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual function void build_phase(uvm_phase phase);
    string s;
    super.build_phase(phase);
    if (!uvm_config_db#(virtual afib_if)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "virtual afib_if 'vif' not set by the top")
    if (!uvm_config_db#(virtual afib_probe_if)::get(this, "", "probe_vif", pvif))
      `uvm_fatal("NOVIF", "virtual afib_probe_if 'probe_vif' not set by the top")

    acfg           = afib_agent_cfg::type_id::create("acfg");
    acfg.vif       = vif;
    acfg.probe_vif = pvif;
    cfg            = afib_env_cfg::type_id::create("cfg");
    cfg.agt_cfg    = acfg;
    cfg.probe_vif  = pvif;
    if ($value$plusargs("AFIB_VEC_DIR=%s", s)) cfg.vec_dir = s;
    void'($value$plusargs("AFIB_NUM_WIN=%d", num_win));
    void'($value$plusargs("AFIB_MAX_WIN=%d", max_win));
    if ($test$plusargs("AFIB_STOP_ON_MISMATCH")) cfg.stop_on_mismatch = 1;
    if ($test$plusargs("AFIB_NO_M2_XCHECK"))     cfg.m2_xcheck = 0;
    if ($test$plusargs("AFIB_NO_COV"))           cfg.has_coverage = 0;

    configure();   // test-specific knobs

    uvm_config_db#(afib_env_cfg)::set(this, "env", "env_cfg", cfg);
    env = afib_env::type_id::create("env", this);
    uvm_root::get().set_timeout(64'd20_000_000_000, 1);   // 20 s simulated, +UVM_TIMEOUT overrides
  endfunction

  // Function: configure
  // Hook for test-specific configuration (called before the env is built).
  virtual function void configure();
  endfunction

  virtual function void end_of_elaboration_phase(uvm_phase phase);
    `uvm_info("TEST", {"env cfg: ", cfg.convert2string(), " | agent cfg: ", acfg.convert2string()}, UVM_LOW)
    if (uvm_report_enabled(UVM_HIGH)) uvm_root::get().print_topology();
  endfunction

  virtual task run_phase(uvm_phase phase);
    phase.raise_objection(this, "stimulus");
    wait (vif.rst_n === 1'b1);
    repeat (acfg.rst_sync_stages + acfg.post_rst_idle) @(posedge vif.clk);
    stimulus();
    wait_dut_idle();
    phase.drop_objection(this, "stimulus done, DUT idle");
  endtask

  // Task: stimulus
  // Test body (override).
  virtual task stimulus();
  endtask

  // Task: wait_dut_idle
  // End-of-test drain: busy low and reset released for drain_idle_cycles.
  virtual task wait_dut_idle();
    int unsigned n = 0;
    while (n < drain_idle_cycles) begin
      @(posedge vif.clk);
      n = (vif.rst_n === 1'b1 && vif.busy === 1'b0) ? n + 1 : 0;
    end
  endtask

  // ---------------------------------------------------------------------------
  // Group: Vector-set helpers
  // ---------------------------------------------------------------------------

  // Function: windows
  // Window directories listed in <vec_dir>/windows.list.
  function void windows(output string dirs[$]);
    int    fd;
    string line;
    dirs.delete();
    fd = $fopen({cfg.vec_dir, "/windows.list"}, "r");
    if (fd == 0) begin
      `uvm_error("TEST", {"cannot open ", cfg.vec_dir, "/windows.list (run 'make vectors' or set +AFIB_VEC_DIR)"})
      return;
    end
    while ($fgets(line, fd) > 0) begin
      line = afib_win_exp::trim(line);
      if (line.len() != 0) dirs.push_back({cfg.vec_dir, "/", line});
    end
    $fclose(fd);
  endfunction

  function string meta(string dir, string key);
    return afib_win_exp::json_field({dir, "/meta.json"}, key);
  endfunction

  // Function: windows_with
  // Windows whose meta.json field `key` equals `val` ("" = any).
  function void windows_with(string key, string val, output string dirs[$]);
    string all[$];
    windows(all);
    dirs.delete();
    foreach (all[i]) if (val == "" || meta(all[i], key) == val) dirs.push_back(all[i]);
  endfunction

  // Task: run_file_window
  // Drives one M1 window in file mode.
  task run_file_window(string dir, afib_gap_prof_e gp = GAP_TYPICAL);
    afib_file_window_seq s = afib_file_window_seq::type_id::create("file_win");
    if (!s.load(dir)) return;
    s.gap_prof = gp;
    s.start(env.agent.sqr);
  endtask

  // Task: run_window
  // Drives one patterned window in DPI mode.
  task run_window(afib_pat_e p, afib_gap_prof_e gp = GAP_TYPICAL);
    afib_window_seq s = afib_window_seq::type_id::create($sformatf("win_%s", p.name()));
    s.pattern  = p;
    s.gap_prof = gp;
    s.start(env.agent.sqr);
  endtask

  // ---------------------------------------------------------------------------
  virtual function void report_phase(uvm_phase phase);
    uvm_report_server rs = uvm_report_server::get_server();
    int n_err = rs.get_severity_count(UVM_ERROR) + rs.get_severity_count(UVM_FATAL);
    if (n_err == 0)
      `uvm_info("RESULT", $sformatf("** TEST PASSED ** %s", get_type_name()), UVM_NONE)
    else
      `uvm_info("RESULT", $sformatf("** TEST FAILED ** %s (%0d errors)", get_type_name(), n_err), UVM_NONE)
  endfunction
endclass : afib_base_test
