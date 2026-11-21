#!/usr/bin/env python3
"""Conferência dos números do Cap. 6 (INT8 do v18) a partir dos arquivos gravados.

Só lê arquivos (nenhuma importação de ml/af/target_hw/src). Saída: dados/af_int8_v18_confere.txt.
Uso (da raiz do repositório):
    python3 -I doc/ml_spec/scripts/af_int8_v18_confere.py > doc/ml_spec/dados/af_int8_v18_confere.txt
"""
import json
import math
import re
import sys
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
SVH = ROOT / "ml/af/target_hw/staging/v18/afib_params.svh"
MANIFEST = ROOT / "ml/af/target_hw/staging/v18/tb_vectors/manifest.json"
ECG_LOG = ROOT / "ml/af/target_hw/staging/v18/export_ecg_vectors.log"
UVM_LOG = ROOT / "sw/af_v18/reports/local_logs/phase2_uvm_afib_golden_ecg_seed1.log"
FW_LOG = ROOT / "sw/af_v18/reports/local_logs/phase5b_uvm_afib_golden_ecg_firmware32.log"
REG_LOG = ROOT / "sw/af_v18/reports/local_logs/phase2_uvm_regress_stdout.log"

ACC_MIN, ACC_MAX = -(1 << 20), (1 << 20) - 1
GAP_MAX = (55 * 127) >> 6  # 109


def svh_array(text, name):
    m = re.search(r"\b" + name + r"\b[^=]*=\s*(.*?);", text, re.S)
    return [(-1 if s else 1) * int(v) for s, v in re.findall(r"(-?)\s*\d+'s?d(\d+)", m.group(1))]


def bits_signed(lo, hi):
    """Menor largura em complemento de 2 que contém [lo, hi]."""
    n = 1
    while not (-(1 << (n - 1)) <= lo and hi <= (1 << (n - 1)) - 1):
        n += 1
    return n


def main():
    s = SVH.read_text()
    print(f"# Fonte: {SVH.relative_to(ROOT)}")
    print("hash32:", re.search(r"AFIB_PARAM_HASH32 = 32'h([0-9A-F]+)", s).group(1))
    print("shifts:", re.findall(r"SHIFT_(\w+)\s*=\s*(\d+)", s))
    shapes = {"W_CONV1": (4, 1), "W_CONV2": (8, 4), "W_CONV3": (16, 8)}
    nw = nb = 0
    for name, (cout, cin) in shapes.items():
        w = svh_array(s, name)
        assert len(w) == cout * cin * 5
        nw += len(w)
        print(f"{name}: n={len(w)} max|W|={max(abs(x) for x in w)} (127 => laço x1,15 parou na 1ª tentativa)")
    wfc = svh_array(s, "W_FC")
    nw += len(wfc)
    print(f"W_FC: n={len(wfc)} max|W|={max(abs(x) for x in wfc)} valores={wfc}")
    for name in ("B_CONV1", "B_CONV2", "B_CONV3", "B_FC"):
        b = svh_array(s, name)
        nb += len(b)
        print(f"{name}: n={len(b)} faixa=[{min(b)}, {max(b)}]")
    print(f"total: {nw} pesos INT8, {nb} biases INT21, {nw * 8 + nb * 21} bits")

    bfc = svh_array(s, "B_FC")[0]
    fc_max = bfc + GAP_MAX * sum(x for x in wfc if x > 0)
    fc_min = bfc + GAP_MAX * sum(x for x in wfc if x < 0)
    print(f"FC pior caso (g em [0,{GAP_MAX}]): [{fc_min}, {fc_max}] -> {bits_signed(fc_min, fc_max)} bits")
    for lo, hi, lab in [(-37585, 37640, "CONV1"), (-77898, 50070, "CONV2"), (-65409, 67871, "CONV3")]:
        print(f"{lab} pior caso (log do export) -> {bits_signed(lo, hi)} bits; folga ate 2^20: {ACC_MAX / max(-lo, hi):.1f}x")
    print(f"FC folga ate 2^20: {ACC_MAX / max(-fc_min, fc_max):.1f}x")

    m = json.loads(MANIFEST.read_text())
    print(f"\n# Fonte: {MANIFEST.relative_to(ROOT)}")
    print("num_windows:", m["num_windows"], "| consumed:", m["consumed_conv_positions"], "| pools:", m["pool_lengths"])
    c = Counter((w["tag"], w["label"], w["pred"]) for w in m["windows"])
    for k in sorted(c):
        print(f"  tag={k[0]:9s} rotulo={k[1]} pred={k[2]}: {c[k]}")
    idx48 = {w["test_index"] for w in m["windows"]}

    n = m["num_windows"]
    cons, pools = m["consumed_conv_positions"], m["pool_lengths"]
    esperado = {"CP0": n * 1500, "CP1": n * 4 * cons[0], "CP2": n * 4 * pools[0], "CP3": n * 8 * cons[1],
                "CP4": n * 8 * pools[1], "CP5": n * 16 * cons[2], "CP6": n * 16 * pools[2], "CP7": n * 16,
                "CP8": n, "CP9": n}
    print("contagens esperadas por CP (48 janelas):", esperado)
    print("saidas descartadas esperadas (Conv2 498-499, Conv3 165):", n * (8 * 2 + 16 * 1))

    idx32 = [int(x) for x in re.findall(r"test_idx\s+(\d+)", ECG_LOG.read_text())]
    print(f"\n# Fonte: {ECG_LOG.relative_to(ROOT)}")
    print("janelas do firmware:", len(idx32), "| em comum com as 48 do manifest:", len(set(idx32) & idx48),
          "| distintas no total:", len(set(idx32) | idx48))

    for log in (UVM_LOG, FW_LOG):
        t = log.read_text()
        print(f"\n# Fonte: {log.relative_to(ROOT)}")
        for line in t.splitlines():
            if re.search(r"windows pass|CP\d |discarded|max busy|\[TP23\] parameter", line):
                print("  " + line.split("] ")[-1].strip() if "TP23" in line else "  " + line.strip())

    t = REG_LOG.read_text().splitlines()
    print(f"\n# Fonte: {REG_LOG.relative_to(ROOT)}")
    print("  l.2-3 (1-based):", t[1].strip(), "|", t[2].strip())
    runs = [l for l in t if l.startswith("PASS ") or l.startswith("FAIL ")]
    tests = Counter(l.split()[1] for l in runs)
    ecg = Counter(l.split()[1] for l in runs if "staging/v18/tb_vectors" in l)
    print(f"  execucoes: {len(runs)} | testes: {len(tests)} | FAIL: {sum(l.startswith('FAIL') for l in runs)}")
    print(f"  com staging/v18/tb_vectors: {sum(ecg.values())} execucoes de {sorted(ecg)}")
    print("  ", [l for l in t if l.startswith("passed:")])


if __name__ == "__main__":
    sys.exit(main())
