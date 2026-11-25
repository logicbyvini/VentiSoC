// =============================================================================
// File: afib_vseq_lib.sv
//
// Window-level sequence library (vPlan Table 6, `afib_vseq_lib`): golden,
// random, extreme, impulse, protocol and reset stimulus. All sequences run on
// <afib_sequencer>; window sequences publish one <afib_window_ctx> per complete
// window through p_sequencer.ctx_ap (contract in afib_window_ctx.sv).
//
// Objections are owned by the test (IEEE 1800.2 recommends against raising
// them in sequences), so sequences are reusable as sub-sequences.
// =============================================================================

typedef enum {
  PAT_ZERO,            // TP02
  PAT_UNIFORM,         // TP06
  PAT_GAUSS,           // TP06
  PAT_SPARSE,          // TP06
  PAT_ECG_LIKE,        // TP06, synthetic ECG-like (regular / irregular RR)
  PAT_ALL_MIN,         // TP07
  PAT_ALL_MAX,         // TP07
  PAT_ALT_EXT,         // TP07, alternating -128 / +127
  PAT_SQUARE,          // TP07, square waves of random period
  PAT_W_MATCHED,       // TP07, Conv1 weight-matched extremes (reachable acc limits)
  PAT_IMPULSE_EDGES,   // TP08, non-zero only at 0, 1, 1498, 1499
  PAT_POOL_REMAINDER,  // TP09, large activations at the window tail
  PAT_FILE             // TP03/05/14/17, M1 vector window
} afib_pat_e;

typedef enum {
  GAP_ZERO,            // back-to-back bytes
  GAP_TYPICAL,         // item default distribution
  GAP_MIXED,           // TP10: 0, 1, short, long (> 10^4)
  GAP_LONG_IDLE        // TP15: periodic long IDLE periods
} afib_gap_prof_e;

// =============================================================================
// Class: afib_base_seq
// Common helpers. Abstract.
// =============================================================================
class afib_base_seq extends uvm_sequence #(afib_seq_item);
  `uvm_object_utils(afib_base_seq)
  `uvm_declare_p_sequencer(afib_sequencer)

  function new(string name = "afib_base_seq");
    super.new(name);
  endfunction

  // Gaussian sample (Box-Muller), random-stable through the sequence RNG.
  protected function real gauss(real sigma);
    real u1, u2;
    u1 = (real'($urandom_range(1_000_000, 1)) ) / 1_000_001.0;
    u2 = (real'($urandom_range(1_000_000, 0)) ) / 1_000_001.0;
    return sigma * $sqrt(-2.0 * $ln(u1)) * $cos(6.283185307 * u2);
  endfunction

  protected function int clip8(real v);
    int r = $rtoi(v < 0 ? v - 0.5 : v + 0.5);
    return (r > 127) ? 127 : (r < -128) ? -128 : r;
  endfunction
endclass : afib_base_seq

// =============================================================================
// Class: afib_byte_seq
// Directed list of bytes (TP01, TP04). No window context: the window stays open.
// =============================================================================
class afib_byte_seq extends afib_base_seq;
  `uvm_object_utils(afib_byte_seq)

  bit signed [7:0] bytes[$];
  int              gap        = -1;   // fixed gap, -1 = item default
  int unsigned     stall_pct  = 0;    // SPEC-02 stalls inside the byte
  bit              en         = 1'b1;

  function new(string name = "afib_byte_seq");
    super.new(name);
  endfunction

  virtual task body();
    foreach (bytes[i]) begin
      bit stall = ($urandom_range(99) < stall_pct);
      req = afib_seq_item::type_id::create($sformatf("byte_%0d", i));
      start_item(req);
      if (!req.randomize() with {
            data == local::bytes[i];
            en   == local::en;
            (local::gap >= 0) -> gap_cycles == local::gap;
            local::stall  -> stall_cycles inside {[1:6]};
            !local::stall -> stall_cycles == 0;
          })
        `uvm_fatal("RAND", "afib_byte_seq item randomization failed")
      finish_item(req);
    end
  endtask
endclass : afib_byte_seq

// =============================================================================
// Class: afib_window_seq
// One window of `n_samples` accepted samples (N_SAMPLES for a complete window)
// with a data pattern and timing / protocol / reset knobs.
// =============================================================================
class afib_window_seq extends afib_base_seq;
  `uvm_object_utils(afib_window_seq)

  // ---- data --------------------------------------------------------------
  afib_pat_e       pattern   = PAT_ECG_LIKE;
  int              samples[N_SAMPLES];
  int unsigned     n_samples = N_SAMPLES;

  // ---- timing / protocol knobs (percent per sample) ----------------------
  afib_gap_prof_e  gap_prof        = GAP_TYPICAL;
  int unsigned     first_gap       = 0;    // gap before the first byte
  int unsigned     viol_pct        = 0;    // TP11 valid_in while busy
  int unsigned     viol_max        = 40;
  bit              last_viol_long  = 0;    // TP11: cover FLUSH / FC / TX_OUT
  int unsigned     en0_pct         = 0;    // TP12 extra en = 0 bytes (ignored)
  int unsigned     en_off_gap_pct  = 0;    // TP12 en low in the gap
  int unsigned     en_off_busy_pct = 0;    // TP12 en low while busy (SPEC-10)
  int unsigned     stall_pct       = 0;    // SPEC-02

  // ---- reset on the last byte (TP13) --------------------------------------
  afib_rst_kind_e  last_rst_kind  = RST_NONE;
  state_t          last_rst_state = IDLE;
  int unsigned     last_rst_bit   = 4;
  int unsigned     last_rst_delay = 0;

  // ---- expectation context -----------------------------------------------
  bit              send_ctx = 1;
  afib_sb_mode_e   mode     = SB_DPI;
  string           vec_dir;
  string           win_name;
  string           tag;
  int              label    = -1;
  int              exp_pred = -1;

  function new(string name = "afib_window_seq");
    super.new(name);
  endfunction

  // ---------------------------------------------------------------------------
  // Group: Patterns
  // ---------------------------------------------------------------------------
  protected function void put_wmatched(int at, int ch, bit pos_sign);
    for (int k = 0; k < KERNEL_K; k++) begin
      if (at + k < N_SAMPLES) begin
        bit wpos = (W_CONV1[ch][0][k] >= 0);
        samples[at + k] = (wpos == pos_sign) ? 127 : -128;
      end
    end
  endfunction

  protected function void fill_ecg_like(bit regular);
    real x[N_SAMPLES];
    real m = 0.0;
    int  c = $urandom_range(40, 0);
    foreach (x[i]) x[i] = gauss(4.0);
    while (c < N_SAMPLES) begin
      real a = 80.0 + $urandom_range(40);
      for (int i = (c > 12 ? c - 12 : 0); i < c + 30 && i < N_SAMPLES; i++) begin
        real d = i - c;
        x[i] += a * $exp(-0.5 * (d / 1.2) ** 2);                       // QRS
        x[i] -= 0.2 * a * $exp(-0.5 * ((d - 2.0) / 1.0) ** 2);         // S
        x[i] += 0.25 * a * $exp(-0.5 * ((d - 18.0) / 4.0) ** 2);       // T
        if (regular) x[i] += 0.12 * a * $exp(-0.5 * ((d + 9.0) / 2.0) ** 2); // P
      end
      c += regular ? $urandom_range(57, 45) : $urandom_range(84, 21);
    end
    foreach (x[i]) m += x[i];
    m /= N_SAMPLES;
    foreach (x[i]) samples[i] = clip8(x[i] - m);
  endfunction

  virtual function void fill();
    case (pattern)
      PAT_ZERO:     foreach (samples[i]) samples[i] = 0;
      PAT_UNIFORM:  foreach (samples[i]) samples[i] = int'($urandom_range(255)) - 128;
      PAT_GAUSS: begin
        real s = 8.0 + $urandom_range(52);
        foreach (samples[i]) samples[i] = clip8(gauss(s));
      end
      PAT_SPARSE:   foreach (samples[i])
                      samples[i] = ($urandom_range(99) < 5) ? (int'($urandom_range(255)) - 128) : 0;
      PAT_ECG_LIKE: fill_ecg_like($urandom_range(1));
      PAT_ALL_MIN:  foreach (samples[i]) samples[i] = -128;
      PAT_ALL_MAX:  foreach (samples[i]) samples[i] = 127;
      PAT_ALT_EXT:  foreach (samples[i]) samples[i] = (i % 2) ? -128 : 127;
      PAT_SQUARE: begin
        int periods[] = '{2, 3, 4, 6, 10, 30, 100, 250};
        int p = periods[$urandom_range(periods.size() - 1)];
        foreach (samples[i]) samples[i] = ((i / p) % 2) ? -128 : 127;
      end
      PAT_W_MATCHED: begin
        foreach (samples[i]) samples[i] = 0;
        for (int at = 0; at + KERNEL_K <= N_SAMPLES; at += 2 * KERNEL_K)
          put_wmatched(at, $urandom_range(C_OUT1 - 1), $urandom_range(1));
      end
      PAT_IMPULSE_EDGES: begin
        int pos[4] = '{0, 1, N_SAMPLES - 2, N_SAMPLES - 1};
        foreach (samples[i]) samples[i] = 0;
        foreach (pos[j]) begin
          int v;
          do v = int'($urandom_range(255)) - 128; while (v == 0);
          if ($urandom_range(1)) v = $urandom_range(1) ? 127 : -128;
          samples[pos[j]] = v;
        end
      end
      PAT_POOL_REMAINDER: begin
        foreach (samples[i]) samples[i] = clip8(gauss(6.0));
        for (int at = N_SAMPLES - 30; at < N_SAMPLES; at += KERNEL_K)
          put_wmatched(at, $urandom_range(C_OUT1 - 1), 1'b1);
      end
      default: ;
    endcase
  endfunction

  // ---------------------------------------------------------------------------
  // Group: Timing knobs
  // ---------------------------------------------------------------------------
  protected function int unsigned pick_gap(int k);
    if (k == 0) return first_gap;
    case (gap_prof)
      GAP_ZERO:      return 0;
      GAP_MIXED:     randcase
                       30: return 0;
                       20: return 1;
                       25: return $urandom_range(15, 2);
                       20: return $urandom_range(1023, 16);
                        4: return $urandom_range(4000, 1024);
                        1: return $urandom_range(12000, 10001);
                     endcase
      GAP_LONG_IDLE: return (k % 100 == 0) ? $urandom_range(6000, 2000) : $urandom_range(3);
      default:       randcase
                       60: return 0;
                       15: return 1;
                       20: return $urandom_range(15, 2);
                        5: return $urandom_range(64, 16);
                     endcase
    endcase
    return 0;
  endfunction

  protected task send_sample(int k);
    int unsigned g      = pick_gap(k);
    bit          last   = (k == int'(n_samples) - 1);
    int unsigned viol   = 0;
    int unsigned en_off = 0;
    bit          eog    = ($urandom_range(99) < en_off_gap_pct);
    bit          stall  = ($urandom_range(99) < stall_pct);
    if ($urandom_range(99) < viol_pct)        viol   = $urandom_range(viol_max, 1);
    if (last && last_viol_long)               viol   = 6000;
    if ($urandom_range(99) < en_off_busy_pct) en_off = $urandom_range(200, 1);
    if (eog && g == 0)                        g      = $urandom_range(8, 1);

    req = afib_seq_item::type_id::create($sformatf("s%0d", k));
    start_item(req);
    if (!req.randomize() with {
          data               == local::samples[k];
          gap_cycles         == local::g;
          en                 == 1'b1;
          en_off_in_gap      == local::eog;
          busy_viol_cycles   == local::viol;
          en_off_busy_cycles == local::en_off;
          local::stall -> stall_cycles inside {[1:4]};
          !local::stall -> stall_cycles == 0;
          if (local::last && local::last_rst_kind != RST_NONE) {
            rst_kind  == local::last_rst_kind;
            rst_state == local::last_rst_state;
            rst_bit   == local::last_rst_bit;
            rst_delay == local::last_rst_delay;
          } else {
            rst_kind  == RST_NONE;
          }
        })
      `uvm_fatal("RAND", $sformatf("sample %0d: item randomization failed", k))
    finish_item(req);
  endtask

  // An extra byte with en = 0: the DUT must ignore it (F15, TP12).
  protected task send_en0_byte();
    req = afib_seq_item::type_id::create("en0");
    start_item(req);
    if (!req.randomize() with { en == 1'b0; gap_cycles inside {[0:4]}; })
      `uvm_fatal("RAND", "en0 item randomization failed")
    finish_item(req);
  endtask

  // ---------------------------------------------------------------------------
  virtual task body();
    afib_window_ctx ctx;
    if (pattern != PAT_FILE) fill();
    if (n_samples > N_SAMPLES) `uvm_fatal("SEQ", "n_samples > N_SAMPLES")
    if (send_ctx && n_samples == N_SAMPLES) begin
      ctx          = afib_window_ctx::type_id::create("ctx");
      ctx.mode     = mode;
      ctx.vec_dir  = vec_dir;
      ctx.name     = (win_name != "") ? win_name : get_name();
      ctx.tag      = (tag != "") ? tag : pattern.name();
      ctx.label    = label;
      ctx.exp_pred = exp_pred;
      p_sequencer.ctx_ap.write(ctx);
    end
    `uvm_info("SEQ", $sformatf("%s: %0d samples, pattern=%s mode=%s gaps=%s%s", get_name(), n_samples,
                               pattern.name(), mode.name(), gap_prof.name(),
                               (last_rst_kind != RST_NONE) ? {" reset=", last_rst_kind.name(), "/", last_rst_state.name()} : ""),
              UVM_LOW)
    for (int k = 0; k < int'(n_samples); k++) begin
      if (en0_pct != 0 && $urandom_range(99) < en0_pct) send_en0_byte();
      send_sample(k);
    end
  endtask
endclass : afib_window_seq

// =============================================================================
// Class: afib_file_window_seq
// Drives the `in.hex` of one M1 vector window and selects file mode
// (expected checkpoints from the window's cp*.hex files).
// =============================================================================
class afib_file_window_seq extends afib_window_seq;
  `uvm_object_utils(afib_file_window_seq)

  function new(string name = "afib_file_window_seq");
    super.new(name);
    pattern = PAT_FILE;
    mode    = SB_FILE;
  endfunction

  // Function: load
  // Reads in.hex and meta.json of `dir`. Returns 0 (with an error) on failure.
  function bit load(string dir);
    int    v[];
    string err, f;
    vec_dir = dir;
    if (!afib_win_exp::read_hex({dir, "/in.hex"}, N_SAMPLES, 8, v, err)) begin
      `uvm_error("SEQ", err)
      return 0;
    end
    foreach (samples[i]) samples[i] = v[i];
    f        = {dir, "/meta.json"};
    win_name = afib_win_exp::json_field(f, "window");
    tag      = afib_win_exp::json_field(f, "tag");
    if (afib_win_exp::json_field(f, "label") != "") label    = afib_win_exp::json_field(f, "label").atoi();
    if (afib_win_exp::json_field(f, "pred")  != "") exp_pred = afib_win_exp::json_field(f, "pred").atoi();
    if (win_name == "") win_name = dir;
    return 1;
  endfunction
endclass : afib_file_window_seq
