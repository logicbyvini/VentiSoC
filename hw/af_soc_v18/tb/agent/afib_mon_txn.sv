// =============================================================================
// Class: afib_mon_txn
//
// Transaction published by <afib_monitor> (pins only, black box).
//
// Fields:
//   kind        - see <afib_mon_kind_e>.
//   data        - accepted byte (MON_SAMPLE).
//   sample_idx  - index of the byte inside its window, 0..1499 (MON_SAMPLE);
//                 accepted samples of the window (MON_RESULT / MON_RESET).
//   window_idx  - window counter since the start of simulation.
//   gap_cycles  - idle cycles with busy = 0 before the byte (MON_SAMPLE).
//   pred        - pred_out at valid_out (MON_RESULT).
//   busy_cycles - length of the busy period (MON_BUSY_DONE).
// =============================================================================
class afib_mon_txn extends uvm_sequence_item;
  `uvm_object_utils(afib_mon_txn)

  afib_mon_kind_e   kind;
  bit signed [7:0]  data;
  int unsigned      sample_idx;
  int unsigned      window_idx;
  int unsigned      gap_cycles;
  logic             pred;
  int unsigned      busy_cycles;

  function new(string name = "afib_mon_txn");
    super.new(name);
  endfunction

  virtual function void do_copy(uvm_object rhs);
    afib_mon_txn r;
    if (!$cast(r, rhs)) `uvm_fatal("CAST", "do_copy: rhs is not an afib_mon_txn")
    super.do_copy(rhs);
    kind        = r.kind;
    data        = r.data;
    sample_idx  = r.sample_idx;
    window_idx  = r.window_idx;
    gap_cycles  = r.gap_cycles;
    pred        = r.pred;
    busy_cycles = r.busy_cycles;
  endfunction

  virtual function string convert2string();
    case (kind)
      MON_SAMPLE:    return $sformatf("SAMPLE win=%0d idx=%0d data=0x%02h gap=%0d",
                                      window_idx, sample_idx, data, gap_cycles);
      MON_RESULT:    return $sformatf("RESULT win=%0d samples=%0d pred=%0b", window_idx, sample_idx, pred);
      MON_RESET:     return $sformatf("RESET  win=%0d samples=%0d", window_idx, sample_idx);
      default:       return $sformatf("BUSY_DONE cycles=%0d", busy_cycles);
    endcase
  endfunction
endclass : afib_mon_txn
