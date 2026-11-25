// =============================================================================
// Class: afib_seq_item
//
// One INT8 sample plus its control knobs (vPlan Table 6): inter-byte gap,
// `en` value, protocol-violation and reset-injection points.
//
// All knobs default (soft constraints) to a protocol-compliant transfer per
// A1-A4, so a plain `randomize() with {data == x;}` is a legal byte. Tests and
// sequences relax them explicitly.
//
// Knobs:
//   data               - sample, serialised MSB first (F1).
//   gap_cycles         - idle cycles (valid_in = 0) after busy = 0 and before
//                        the byte (TP10, cg_input gap bins).
//   en                 - `en` during the byte. 0 = the byte must be ignored
//                        by the DUT (TP12, F15).
//   en_off_in_gap      - hold `en` low during the gap (en toggled between bytes).
//   en_off_busy_cycles - hold `en` low while busy after the byte (SPEC-10:
//                        processing must complete).
//   busy_viol_cycles   - drive `valid_in` = 1 with random data while busy after
//                        the byte (TP11: no capture, A4 violated on purpose).
//   stall_after_bit /  - drop `valid_in` inside the byte (SPEC-02 resolved as
//   stall_cycles         stall by the RTL; A3 forbids it, so off by default).
//   rst_*              - reset injection, see <afib_rst_kind_e>.
// =============================================================================
class afib_seq_item extends uvm_sequence_item;
  `uvm_object_utils(afib_seq_item)

  rand bit signed [7:0]   data;
  rand int unsigned       gap_cycles;
  rand bit                en;
  rand bit                en_off_in_gap;
  rand int unsigned       en_off_busy_cycles;
  rand int unsigned       busy_viol_cycles;
  rand int unsigned       stall_after_bit;
  rand int unsigned       stall_cycles;
  rand afib_rst_kind_e    rst_kind;
  rand int unsigned       rst_bit;
  rand int unsigned       rst_delay;
  rand afib_pkg::state_t  rst_state;
  rand int unsigned       rst_len;

  // Defaults: legal transfer (A1-A4), no reset.
  constraint c_gap_dflt   { soft gap_cycles dist {0 := 60, 1 := 15, [2:15] := 20, [16:64] := 5}; }
  constraint c_en_dflt    { soft en == 1'b1; soft en_off_in_gap == 1'b0; soft en_off_busy_cycles == 0; }
  constraint c_viol_dflt  { soft busy_viol_cycles == 0; }
  constraint c_stall_dflt { soft stall_cycles == 0; stall_after_bit inside {[0:6]}; }
  constraint c_rst_dflt   { soft rst_kind == RST_NONE; rst_bit inside {[0:7]};
                            rst_len inside {[1:16]}; soft rst_delay <= 1000; }
  constraint c_ranges     { gap_cycles <= 200_000; busy_viol_cycles <= 10_000;
                            en_off_busy_cycles <= 10_000; stall_cycles <= 64; }

  function new(string name = "afib_seq_item");
    super.new(name);
  endfunction

  virtual function void do_copy(uvm_object rhs);
    afib_seq_item r;
    if (!$cast(r, rhs)) `uvm_fatal("CAST", "do_copy: rhs is not an afib_seq_item")
    super.do_copy(rhs);
    data               = r.data;
    gap_cycles         = r.gap_cycles;
    en                 = r.en;
    en_off_in_gap      = r.en_off_in_gap;
    en_off_busy_cycles = r.en_off_busy_cycles;
    busy_viol_cycles   = r.busy_viol_cycles;
    stall_after_bit    = r.stall_after_bit;
    stall_cycles       = r.stall_cycles;
    rst_kind           = r.rst_kind;
    rst_bit            = r.rst_bit;
    rst_delay          = r.rst_delay;
    rst_state          = r.rst_state;
    rst_len            = r.rst_len;
  endfunction

  virtual function bit do_compare(uvm_object rhs, uvm_comparer comparer);
    afib_seq_item r;
    if (!$cast(r, rhs)) return 0;
    return super.do_compare(rhs, comparer) && (data == r.data) && (en == r.en);
  endfunction

  virtual function string convert2string();
    string s;
    s = $sformatf("data=0x%02h(%0d) gap=%0d en=%0b", data, data, gap_cycles, en);
    if (en_off_in_gap)      s = {s, " en_off_gap"};
    if (en_off_busy_cycles) s = {s, $sformatf(" en_off_busy=%0d", en_off_busy_cycles)};
    if (busy_viol_cycles)   s = {s, $sformatf(" busy_viol=%0d", busy_viol_cycles)};
    if (stall_cycles)       s = {s, $sformatf(" stall=%0d@bit%0d", stall_cycles, stall_after_bit)};
    if (rst_kind != RST_NONE)
      s = {s, $sformatf(" rst=%s(bit=%0d delay=%0d state=%s len=%0d)",
                        rst_kind.name(), rst_bit, rst_delay, rst_state.name(), rst_len)};
    return s;
  endfunction
endclass : afib_seq_item
