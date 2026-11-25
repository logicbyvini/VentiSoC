// =============================================================================
// Class: afib_window_ctx
//
// Expectation context of one *complete* window, written by the window
// sequence through <afib_sequencer::ctx_ap> before its first byte, consumed
// in order by the scoreboard and the coverage collector at the window result.
//
// Contract: every sequence that drives a complete 1500-sample window sends
// exactly one context; sequences that deliberately abort a window (reset,
// TP13) send none. File-mode windows are additionally cross-checked sample by
// sample against `in.hex`, so a broken contract is detected, never masked.
//
// Fields:
//   mode     - SB_FILE (expected checkpoints from M1 vector files) or SB_DPI
//              (M2 computed from the samples actually accepted, vPlan 6.1).
//   vec_dir  - window directory (`.../win_NNN`) in file mode.
//   name     - window name for messages.
//   tag      - "balanced", "boundary", "zero", "impulse", pattern name ...
//   label    - dataset label (0 Normal, 1 AFib, -1 unknown). Coverage only,
//              never a pass/fail oracle (TP05).
//   exp_pred - prediction recorded in meta.json (-1 unknown), sanity only.
// =============================================================================
class afib_window_ctx extends uvm_object;
  `uvm_object_utils(afib_window_ctx)

  afib_sb_mode_e mode = SB_DPI;
  string         vec_dir;
  string         name;
  string         tag;
  int            label    = -1;
  int            exp_pred = -1;

  function new(string name = "afib_window_ctx");
    super.new(name);
  endfunction

  virtual function string convert2string();
    return $sformatf("%s mode=%s tag=%s label=%0d dir=%s", name, mode.name(), tag, label, vec_dir);
  endfunction
endclass : afib_window_ctx
