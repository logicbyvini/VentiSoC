// =============================================================================
// Class: afib_env_cfg
//
// Environment configuration. Every knob can be overridden from the command
// line by <afib_base_test> (plusargs listed there).
// =============================================================================
class afib_env_cfg extends uvm_object;
  `uvm_object_utils(afib_env_cfg)

  afib_agent_cfg        agt_cfg;
  virtual afib_probe_if probe_vif;

  bit has_scoreboard = 1;
  bit has_coverage   = 1;

  // Variable: vec_dir
  // M1 golden-vector directory (manifest.json, windows.list, win_NNN/).
  string vec_dir = "build/gen/tb_vectors";

  // Variable: m2_xcheck
  // In file mode, also run M2 on the same window and require M1 == M2
  // bit-exactly (vPlan 2.2: "M1 and M2 are cross-checked").
  bit m2_xcheck = 1;

  // Variable: allow_no_ctx
  // Accept window results without a context (DPI mode assumed).
  bit allow_no_ctx = 0;

  // Variable: max_mismatch_print
  // Detailed mismatch messages per window (the remainder is summarised).
  int unsigned max_mismatch_print = 8;

  // Variable: stop_on_mismatch
  // vPlan 6.1 "fails at the first mismatch (configurable)": uvm_fatal on the
  // first checkpoint mismatch.
  bit stop_on_mismatch = 0;

  // Variable: expect_open_window
  // End of test with an incomplete window is legal (TP01, TP04, TP13 tails).
  bit expect_open_window = 0;

  // Variable: min_results
  // Vacuity guard: minimum number of compared windows.
  int unsigned min_results = 0;

  // Variable: long_idle_cycles
  // IDLE dwell that counts as "long" for cg_power (TP15).
  int unsigned long_idle_cycles = 1000;

  function new(string name = "afib_env_cfg");
    super.new(name);
  endfunction

  virtual function string convert2string();
    return $sformatf("vec_dir=%s m2_xcheck=%0b stop_on_mismatch=%0b expect_open_window=%0b min_results=%0d",
                     vec_dir, m2_xcheck, stop_on_mismatch, expect_open_window, min_results);
  endfunction
endclass : afib_env_cfg
