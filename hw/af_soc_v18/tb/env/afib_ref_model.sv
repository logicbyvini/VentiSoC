// =============================================================================
// Class: afib_win_exp
//
// Expected checkpoints CP1-CP9 of one window, from either reference model
// (vPlan 2.2):
//   <load_files> - M1, golden-vector files of one window directory
//                  (format of afib_golden.write_test_vectors, App. A);
//   <run_dpi>    - M2, DPI-C model afib_ref_model.c (afib_ref_pkg).
//
// Storage order is the RTL production order, position-major / channel-minor:
// index = pos * C_out + ch. Only consumed conv positions are stored (SPEC-18).
// =============================================================================
class afib_win_exp extends uvm_object;
  `uvm_object_utils(afib_win_exp)

  string src;
  int    in_s [N_SAMPLES];
  int    conv [3][];
  int    pool [3][];
  int    gap_sum [16];
  int    gap_int8[16];
  int    logit;
  int    pred;
  // meta.json fields (file mode)
  int    label = -1;
  string tag;
  string hash32;

  function new(string name = "afib_win_exp");
    super.new(name);
    for (int l = 0; l < 3; l++) begin
      conv[l] = new[CONSUMED_L[l] * C_OUT_L[l]];
      pool[l] = new[POOL_LEN_L[l] * C_OUT_L[l]];
    end
  endfunction

  // ---------------------------------------------------------------------------
  // Group: File helpers (static, reused by tests)
  // ---------------------------------------------------------------------------

  static function string trim(string s);
    int b = 0, e = s.len() - 1;
    while (b <= e && (s[b] == " " || s[b] == "\t" || s[b] == "\n" || s[b] == "\r")) b++;
    while (e >= b && (s[e] == " " || s[e] == "\t" || s[e] == "\n" || s[e] == "\r" || s[e] == ",")) e--;
    return (b > e) ? "" : s.substr(b, e);
  endfunction

  static function int find(string s, string sub);
    for (int i = 0; i + sub.len() <= s.len(); i++)
      if (s.substr(i, i + sub.len() - 1) == sub) return i;
    return -1;
  endfunction

  // Function: read_hex
  // Reads `n` values of a $readmemh-style file (`//` comments allowed).
  // `bits` > 0 sign-extends from that width.
  static function bit read_hex(string path, int n, int bits, ref int vals[], output string err);
    int    fd, k, v;
    string line;
    fd = $fopen(path, "r");
    if (fd == 0) begin err = {"cannot open ", path}; return 0; end
    vals = new[n];
    k = 0;
    while ($fgets(line, fd) > 0) begin
      line = trim(line);
      if (line.len() == 0 || (line.len() >= 2 && line.substr(0, 1) == "//")) continue;
      if ($sscanf(line, "%h", v) != 1) begin
        err = $sformatf("%s: bad line '%s'", path, line); $fclose(fd); return 0;
      end
      if (k >= n) begin err = $sformatf("%s: more than %0d values", path, n); $fclose(fd); return 0; end
      if (bits > 0 && v[bits-1]) v = v - (1 << bits);
      vals[k++] = v;
    end
    $fclose(fd);
    if (k != n) begin err = $sformatf("%s: %0d values, expected %0d", path, k, n); return 0; end
    return 1;
  endfunction

  // Function: json_field
  // Minimal reader for the flat meta.json / manifest.json written by
  // afib_golden.py: returns the value of the first `"key": value` line,
  // without quotes. Returns "" when absent.
  static function string json_field(string path, string key);
    int    fd, p;
    string line, val;
    fd = $fopen(path, "r");
    if (fd == 0) return "";
    while ($fgets(line, fd) > 0) begin
      p = find(line, {"\"", key, "\""});
      if (p < 0) continue;
      val = trim(line.substr(p + key.len() + 2, line.len() - 1));
      if (val.len() > 0 && val[0] == ":") val = trim(val.substr(1, val.len() - 1));
      if (val.len() >= 2 && val[0] == "\"") val = val.substr(1, val.len() - 2);
      $fclose(fd);
      return val;
    end
    $fclose(fd);
    return "";
  endfunction

  // ---------------------------------------------------------------------------
  // Group: Model M1 (golden-vector files)
  // ---------------------------------------------------------------------------
  function bit load_files(string dir, output string err);
    int    v[];
    string f;
    string cpf[3][2] = '{'{"cp1_conv1.hex", "cp2_pool1.hex"},
                         '{"cp3_conv2.hex", "cp4_pool2.hex"},
                         '{"cp5_conv3.hex", "cp6_pool3.hex"}};
    src = {"M1:", dir};
    if (!read_hex({dir, "/in.hex"}, N_SAMPLES, 8, v, err)) return 0;
    foreach (in_s[i]) in_s[i] = v[i];
    for (int l = 0; l < 3; l++) begin
      if (!read_hex({dir, "/", cpf[l][0]}, conv[l].size(), 0, v, err)) return 0;
      conv[l] = v;
      if (!read_hex({dir, "/", cpf[l][1]}, pool[l].size(), 0, v, err)) return 0;
      pool[l] = v;
    end
    if (!read_hex({dir, "/cp7_gap_sum.hex"}, 16, 0, v, err)) return 0;
    foreach (gap_sum[i]) gap_sum[i] = v[i];
    if (!read_hex({dir, "/cp7_gap_int8.hex"}, 16, 0, v, err)) return 0;
    foreach (gap_int8[i]) gap_int8[i] = v[i];
    if (!read_hex({dir, "/cp8_logit.hex"}, 1, ACC_WIDTH, v, err)) return 0;
    logit = v[0];
    if (!read_hex({dir, "/cp9_pred.hex"}, 1, 0, v, err)) return 0;
    pred = v[0];
    f      = {dir, "/meta.json"};
    tag    = json_field(f, "tag");
    hash32 = json_field(f, "param_hash32");
    if (json_field(f, "label") != "") label = json_field(f, "label").atoi();
    return 1;
  endfunction

  // ---------------------------------------------------------------------------
  // Group: Model M2 (DPI-C)
  // ---------------------------------------------------------------------------
  function bit run_dpi(const ref int samples[N_SAMPLES], output string err);
    byte x[1500];
    int  rc;
    src = "M2:DPI-C";
    foreach (x[i]) begin
      x[i]    = byte'(samples[i]);
      in_s[i] = samples[i];
    end
    rc = afib_ref_pkg::afib_dpi_run_window(x);
    if (rc < 0) begin
      err = $sformatf("afib_dpi_run_window returned %0d (21-bit overflow in layer %0d / FC)", rc, -rc);
      return 0;
    end
    for (int l = 0; l < 3; l++) begin
      for (int p = 0; p < CONSUMED_L[l]; p++)
        for (int c = 0; c < C_OUT_L[l]; c++)
          conv[l][p * C_OUT_L[l] + c] = afib_ref_pkg::afib_dpi_conv(l, c, p);
      for (int p = 0; p < POOL_LEN_L[l]; p++)
        for (int c = 0; c < C_OUT_L[l]; c++)
          pool[l][p * C_OUT_L[l] + c] = afib_ref_pkg::afib_dpi_pool(l, c, p);
    end
    foreach (gap_sum[i]) begin
      gap_sum[i]  = afib_ref_pkg::afib_dpi_gap_sum(i);
      gap_int8[i] = afib_ref_pkg::afib_dpi_gap_int8(i);
    end
    logit = afib_ref_pkg::afib_dpi_logit();
    pred  = afib_ref_pkg::afib_dpi_pred();
    return 1;
  endfunction

  // Function: diff
  // First difference with another expectation (M1 vs M2 cross-check), "" if equal.
  function string diff(afib_win_exp o);
    for (int l = 0; l < 3; l++) begin
      foreach (conv[l][i]) if (conv[l][i] != o.conv[l][i])
        return $sformatf("CP%0d L%0d pos=%0d ch=%0d: %0d vs %0d", 1 + 2 * l, l + 1,
                         i / C_OUT_L[l], i % C_OUT_L[l], conv[l][i], o.conv[l][i]);
      foreach (pool[l][i]) if (pool[l][i] != o.pool[l][i])
        return $sformatf("CP%0d L%0d pos=%0d ch=%0d: %0d vs %0d", 2 + 2 * l, l + 1,
                         i / C_OUT_L[l], i % C_OUT_L[l], pool[l][i], o.pool[l][i]);
    end
    foreach (gap_sum[i]) if (gap_sum[i] != o.gap_sum[i] || gap_int8[i] != o.gap_int8[i])
      return $sformatf("CP7 ch=%0d: %0d vs %0d", i, gap_sum[i], o.gap_sum[i]);
    if (logit != o.logit) return $sformatf("CP8 logit: %0d vs %0d", logit, o.logit);
    if (pred != o.pred)   return $sformatf("CP9 pred: %0d vs %0d", pred, o.pred);
    return "";
  endfunction
endclass : afib_win_exp
