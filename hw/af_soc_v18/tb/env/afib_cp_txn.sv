// =============================================================================
// Class: afib_cp_txn
//
// One architectural checkpoint observed through afib_probe_if (vPlan Table 3),
// tagged with (layer, channel, position) so the scoreboard can report the
// first divergence with its full coordinates.
//
//   CP0       value = deserialised byte (deser_q), pos = sample index.
//   CP1/3/5   value = relu_q (UINT7 activation); acc/shifted/sat carry the
//             requantizer stages for coverage (cg_acc, cg_requant).
//   CP2/4/6   value = pooled output, pos = pool position.
//   CP7       gap_sum[16].
//   CP8       value = 21-bit logit.
// =============================================================================
class afib_cp_txn extends uvm_sequence_item;
  `uvm_object_utils(afib_cp_txn)

  afib_cp_e    cp;
  int          layer;      // 0..2 conv layers, 3 = FC
  int          ch;
  int          pos;
  int          value;
  int          acc;
  int          shifted;
  int          sat;
  int          gap_sum[16];

  function new(string name = "afib_cp_txn");
    super.new(name);
  endfunction

  virtual function void do_copy(uvm_object rhs);
    afib_cp_txn r;
    if (!$cast(r, rhs)) `uvm_fatal("CAST", "do_copy: rhs is not an afib_cp_txn")
    super.do_copy(rhs);
    cp = r.cp; layer = r.layer; ch = r.ch; pos = r.pos; value = r.value;
    acc = r.acc; shifted = r.shifted; sat = r.sat; gap_sum = r.gap_sum;
  endfunction

  virtual function string convert2string();
    return $sformatf("%s L%0d ch=%0d pos=%0d value=%0d", cp.name(), layer + 1, ch, pos, value);
  endfunction
endclass : afib_cp_txn
