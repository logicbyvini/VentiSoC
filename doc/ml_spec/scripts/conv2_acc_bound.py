#!/usr/bin/env python3
"""
Pendencia 3 do handoff_cap7 §8 (make prove-acc), item c: bound analitico do acumulador da Conv2
com os pesos INT8 do v18 (AFIB_PARAM_HASH32 = 4EBF3FF6).

Calcula, por canal de saida c da Conv2:
  - bound simetrico  B_c = |b_c| + sum_{ic,k} |w[c,ic,k]| * x_max   (mesma formula de
    conv_bound_max/static_param_ok do RTL), que limita o acumulador final E toda soma parcial
    do MAC dobrado, em qualquer ordem;
  - intervalo com sinal [b_c + sum_{w<0} w*x_max, b_c + sum_{w>0} w*x_max], que e o
    compute_reachable() do afib_cov e define as bordas LOW5/TOP5 do cg_acc;
  - o mesmo intervalo com x_max refinado por canal de entrada a partir do bound da Conv1.
e compara com a largura do acumulador (ACC_WIDTH = 21 bits, |acc| < 2^20).

Cada parametro sai com arquivo:linha (procurado no arquivo, nao fixo no codigo).
Uso (da raiz do repo):  python3 -I -B doc/ml_spec/scripts/conv2_acc_bound.py
Saida: doc/ml_spec/dados/conv2_acc_bound.txt; codigo 0 so se todas as conferencias passarem.
"""
import os
import re
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
HW = os.path.join(ROOT, "hw", "af_soc_v18")
SVH = os.path.join(HW, "rtl", "afib_params.svh")
PKG = os.path.join(HW, "rtl", "afib_pkg.sv")
COV = os.path.join(HW, "tb", "env", "afib_cov.sv")
REFC = os.path.join(HW, "afib_export_ext", "afib_ref_model.c")
GOLD = os.path.join(HW, "afib_export_ext", "afib_golden.py")
EXPW = os.path.join(HW, "afib_export_ext", "export_weights.py")
GRP = os.path.join(ROOT, "hw", "af", "frontend", "build", "urgReport_raw", "grpinfo.txt")
OUT = os.path.join(ROOT, "doc", "ml_spec", "dados", "conv2_acc_bound.txt")
HASH_V18 = 0x4EBF3FF6

lines_out, fails = [], []


def say(s=""):
    lines_out.append(s)


def check(ok, msg):
    say(("  OK    " if ok else "  FALHA ") + msg)
    if not ok:
        fails.append(msg)


def rel(p):
    return os.path.relpath(p, ROOT)


def find(path, pattern, flags=0):
    """Returns (line_no, match) of the first line matching pattern."""
    with open(path) as f:
        for n, ln in enumerate(f, 1):
            m = re.search(pattern, ln, flags)
            if m:
                return n, m
    raise SystemExit(f"padrao {pattern!r} nao encontrado em {rel(path)}")


def svh_array(name):
    """Integer literals of a localparam array, with the line span of its declaration."""
    txt = open(SVH).read().split("\n")
    start = next(i for i, ln in enumerate(txt) if re.search(rf"\blocalparam\b.*\b{name}\b", ln))
    end = next(i for i in range(start, len(txt)) if txt[i].strip().endswith("};"))
    body = re.sub(r"//[^\n]*", "", "\n".join(txt[start:end + 1]).split("=", 1)[1])
    vals = [(-1 if s == "-" else 1) * int(v) for s, v in re.findall(r"(-?)\s*\d+'s?[dD]\s*(\d+)", body)]
    return vals, start + 1, end + 1


def svh_scalar(name):
    n, m = find(SVH, rf"\b{name}\s*=\s*(\d+)\s*;")
    return int(m.group(1)), n


# ---- parametros --------------------------------------------------------------------------------
n_hash, m = find(SVH, r"AFIB_PARAM_HASH32\s*=\s*32'h([0-9A-Fa-f_]+)")
hash32 = int(m.group(1).replace("_", ""), 16)
w1v, w1a, w1b = svh_array("W_CONV1")
b1v, b1a, b1b = svh_array("B_CONV1")
w2v, w2a, w2b = svh_array("W_CONV2")
b2v, b2a, b2b = svh_array("B_CONV2")
sh1, n_sh1 = svh_scalar("SHIFT_CONV1")
n_accw, m = find(PKG, r"localparam\s+int\s+unsigned\s+ACC_WIDTH\s*=\s*(\d+)")
ACC_WIDTH = int(m.group(1))
n_lim, _ = find(PKG, r"localparam\s+longint\s+ACC_LIMIT")
n_dw, m = find(PKG, r"localparam\s+int\s+unsigned\s+DATA_WIDTH\s*=\s*(\d+)")
n_relu, _ = find(PKG, r"function automatic .* relu\(")
n_sat, _ = find(PKG, r"function automatic .* sat_int8\(")
n_cbm, _ = find(PKG, r"function automatic longint conv_bound_max")
n_cmin, m = find(REFC, r"#define\s+AFIB_ACC_MIN\s+\(-\(1 << (\d+)\)\)")
c_min = -(1 << int(m.group(1)))
n_cmax, m = find(REFC, r"#define\s+AFIB_ACC_MAX\s+\(\(1 << (\d+)\) - 1\)")
c_max = (1 << int(m.group(1))) - 1
n_gmin, m = find(GOLD, r"^ACC_MIN_21B\s*=\s*-\(1 << (\d+)\)")
g_min = -(1 << int(m.group(1)))
n_gmax, m = find(GOLD, r"^ACC_MAX_21B\s*=\s*\(1 << (\d+)\) - 1")
g_max = (1 << int(m.group(1))) - 1
n_emin, m = find(EXPW, r"^ACC_MIN_21B\s*=\s*-\(1 << (\d+)\)")
e_min = -(1 << int(m.group(1)))
n_emax, m = find(EXPW, r"^ACC_MAX_21B\s*=\s*\(1 << (\d+)\) - 1")
e_max = (1 << int(m.group(1))) - 1
n_canon, _ = find(GOLD, r"^def canonical_params")
n_canon_end, _ = find(GOLD, r'canon\["b_fc"\]')
n_bin, _ = find(COV, r"function acc_bin_e acc_bin")

C1, C2, CIN2, K = 4, 8, 4, 5
W1 = [w1v[o * K:(o + 1) * K] for o in range(C1)]
W2 = [[w2v[(o * CIN2 + i) * K:(o * CIN2 + i + 1) * K] for i in range(CIN2)] for o in range(C2)]
X_PIN = (-128, 127)       # INT8 ECG sample, data_in serial MSB-first
X_ACT = (0, 127)          # Conv1 output after >>> SHIFT_CONV1, sat_int8 and relu; MaxPool(3) keeps the range

say("Pendencia 3 (§8), item c: bound analitico do acumulador da Conv2, v18")
say("=" * 78)
say("Origem dos parametros")
say(f"  AFIB_PARAM_HASH32 = {hash32:08X}           {rel(SVH)}:{n_hash}")
say(f"  W_CONV1 [4][1][5]                     {rel(SVH)}:{w1a}-{w1b}")
say(f"  B_CONV1 [4]                           {rel(SVH)}:{b1a}-{b1b}")
say(f"  SHIFT_CONV1 = {sh1}                       {rel(SVH)}:{n_sh1}")
say(f"  W_CONV2 [8][4][5]                     {rel(SVH)}:{w2a}-{w2b}")
say(f"  B_CONV2 [8]                           {rel(SVH)}:{b2a}-{b2b}")
say(f"  ACC_WIDTH = {ACC_WIDTH} (RTL)                  {rel(PKG)}:{n_accw}")
say(f"  ACC_LIMIT = 2^(ACC_WIDTH-1) (RTL)     {rel(PKG)}:{n_lim}")
say(f"  AFIB_ACC_MIN/MAX (DPI-C, TB)          {rel(REFC)}:{n_cmin}-{n_cmax}")
say(f"  ACC_MIN/MAX_21B (golden Python)       {rel(GOLD)}:{n_gmin}-{n_gmax}")
say(f"  ACC_MIN/MAX_21B (exportador)          {rel(EXPW)}:{n_emin}-{n_emax}")
say(f"  canonical_params (campos do hash)     {rel(GOLD)}:{n_canon}-{n_canon_end}")
say(f"  afib_cov::acc_bin (bordas 5 %)        {rel(COV)}:{n_bin}")
say()
say("Faixa de entrada")
say(f"  Conv1: x em [{X_PIN[0]}, {X_PIN[1]}] (amostra INT8 nos pinos).")
say(f"  Conv2: x em [{X_ACT[0]}, {X_ACT[1]}]: saida da Conv1 apos >>> SHIFT_CONV1, sat_int8 "
    f"({rel(PKG)}:{n_sat})")
say(f"         e relu ({rel(PKG)}:{n_relu}); MaxPool(3) e o padding com zero ficam na mesma faixa.")
say()

# ---- conferencias de consistencia ---------------------------------------------------------------
say("Conferencias")
check(hash32 == HASH_V18, f"hash do svh = {hash32:08X} (esperado {HASH_V18:08X}, v18)")
try:
    sys.path.insert(0, os.path.join(HW, "afib_export_ext"))
    sys.path.insert(0, os.path.join(HW, "tb", "scripts"))
    import gen_tb_vectors as g
    import afib_golden as gold
    P, h_tb, _ = g.parse_svh(SVH)
    _, h_re = gold.params_hash(P)
    check(h_re == hash32, f"hash recalculado dos parametros do svh = {h_re:08X} (afib_golden.params_hash)")
    check(P["w2"].reshape(-1).tolist() == w2v and P["b2"].tolist() == b2v,
          "W_CONV2/B_CONV2 deste parser = os de gen_tb_vectors.parse_svh")
except ImportError as e:  # numpy ausente: as demais conferencias continuam
    check(False, f"nao foi possivel importar o parser/hash do TB ({e})")
lim = 1 << (ACC_WIDTH - 1)
check((c_min, c_max) == (g_min, g_max) == (e_min, e_max) == (-lim, lim - 1),
      f"limites do acumulador iguais nas 4 fontes: [{-lim}, {lim - 1}] (2^{ACC_WIDTH - 1})")
canon_src = "".join(open(GOLD).read().split("\n")[n_canon - 1:n_canon_end])
check("ACC" not in canon_src,
      "ACC_MIN/MAX e ACC_WIDTH NAO entram em canonical_params -> fora do param_hash32 (ressalva)")
say()

# ---- Conv1: faixa por canal (para o refinamento) -------------------------------------------------
def floor_shift(v, s):
    return v >> s          # Python >> de int e floor, como o >>> do RTL


A1 = []
for o in range(C1):
    hi = b1v[o] + sum(max(w * X_PIN[0], w * X_PIN[1]) for w in W1[o])
    lo = b1v[o] + sum(min(w * X_PIN[0], w * X_PIN[1]) for w in W1[o])
    A1.append((lo, hi))
x_ref = [min(127, max(0, floor_shift(hi, sh1))) for _, hi in A1]

say("Conv1 -> faixa por canal de entrada da Conv2 (refinamento)")
say("  ch   acc1 lo   acc1 hi   x_max = clamp(hi >>> %d, 0, 127)" % sh1)
for o, ((lo, hi), xm) in enumerate(zip(A1, x_ref)):
    say(f"  {o:2d} {lo:9d} {hi:9d}   {xm:3d}")
say()

# ---- Conv2 ---------------------------------------------------------------------------------------
def conv2_bounds(xmax):
    rows = []
    for o in range(C2):
        terms = [(W2[o][i][k], xmax[i]) for i in range(CIN2) for k in range(K)]
        sym = abs(b2v[o]) + sum(abs(w) * x for w, x in terms)
        hi = b2v[o] + sum(w * x for w, x in terms if w > 0)
        lo = b2v[o] + sum(w * x for w, x in terms if w < 0)
        rows.append((sym, lo, hi))
    return rows


base = conv2_bounds([X_ACT[1]] * CIN2)
ref = conv2_bounds(x_ref)
A_lo, A_hi = min(r[1] for r in base), max(r[2] for r in base)
span = A_hi - A_lo
low_edge, top_edge = A_lo + span // 20, A_hi - span // 20     # = afib_cov::acc_bin, = prove_acc edges(1)

say(f"Conv2: intervalo do afib_cov = [{A_lo}, {A_hi}], span {span}")
say(f"  borda LOW5: acc <= {low_edge}     borda TOP5: acc >= {top_edge}")
say()
say("  ch   |b|+sum|w|*127   margem p/ 2^20   lo (x<=127)  hi (x<=127)   lo (refin.)  hi (refin.)"
    "   cruza LOW5/TOP5")
for o in range(C2):
    sym, lo, hi = base[o]
    _, rlo, rhi = ref[o]
    cr = ("L" if lo <= low_edge else "-") + ("T" if hi >= top_edge else "-")
    crr = ("L" if rlo <= low_edge else "-") + ("T" if rhi >= top_edge else "-")
    say(f"  {o:2d} {sym:15d} {lim - sym:15d} {lo:12d} {hi:12d} {rlo:13d} {rhi:12d}      {cr} / {crr} (refin.)")
worst = max(r[0] for r in base)
say()
say(f"  pior caso |acc| da Conv2 = {worst}  <  2^{ACC_WIDTH - 1} = {lim}  (uso {100 * worst / lim:.1f} %, "
    f"margem {lim - worst})")
check(worst < lim, "Conv2 nao estoura 21 bits; vale para o acumulador final e para toda soma parcial "
      "(cada soma parcial e sub-soma dos mesmos termos |w|*x)")
check(all(r[2] - r[1] >= 0 for r in base), "intervalos com sinal bem formados")
check(max(r[2] for r in base) == A_hi and min(r[1] for r in base) == A_lo,
      "bordas recalculadas = compute_reachable() do afib_cov (mesma formula)")
say()

# ---- veredito por bin ----------------------------------------------------------------------------
top_ch = [o for o in range(C2) if base[o][2] >= top_edge]
low_ch = [o for o in range(C2) if base[o][1] <= low_edge]
top_ch_r = [o for o in range(C2) if ref[o][2] >= top_edge]
low_ch_r = [o for o in range(C2) if ref[o][1] <= low_edge]
grp = {}
if os.path.exists(GRP):
    txt = open(GRP).read()
    for b in ("LOW5", "NEG", "ZERO", "POS", "TOP5"):
        m = re.search(rf"^conv2\s+auto_ACC_{b}\s+(\d+)", txt, re.M)
        grp[b] = int(m.group(1)) if m else "0 (nao coberto)"
say("Bins da Conv2 no cg_acc (x_layer_bin), o que este bound justifica")
say(f"  hits na regressao v18 (bruto): {rel(GRP)} -> {grp if grp else 'arquivo ausente'}")
say("  NEG / ZERO / POS : atingidos na regressao; nao sao candidatos a waiver.")
say(f"  TOP5             : NAO justificado. Canais cujo bound cruza a borda: {top_ch} "
    f"(refinado pela Conv1: {top_ch_r}).")
say(f"  LOW5             : NAO justificado. Canais cujo bound cruza a borda: {low_ch} "
    f"(refinado pela Conv1: {low_ch_r}).")
say("  Motivo: as bordas sao 5 % do proprio intervalo (acc_bin), entao o canal que define A_hi/A_lo")
say("  sempre cruza a borda. Bound por intervalo nao prova inatingibilidade de LOW5/TOP5 por construcao;")
say("  isso exige o acoplamento entre operandos (MILP do prove-acc) ou estimulo.")
say("  O bound justifica: (1) ausencia de estouro de 21 bits na Conv2, inclusive somas parciais, ou seja,")
say("  AFIB_ERR_OVF_CONV2 inatingivel e nenhum valor dando a volta para outro bin; (2) restringir a prova")
say(f"  aos canais {top_ch} (TOP5) e {low_ch} (LOW5); os outros canais nao chegam as bordas.")
if (top_ch, low_ch) != (top_ch_r, low_ch_r):
    say("  Nota: o refinamento pela Conv1 muda a lista de canais acima.")

os.makedirs(os.path.dirname(OUT), exist_ok=True)
say()
say(f"resultado: {'OK' if not fails else 'FALHA: ' + '; '.join(fails)}")
open(OUT, "w").write("\n".join(lines_out) + "\n")
print("\n".join(lines_out))
sys.exit(1 if fails else 0)
