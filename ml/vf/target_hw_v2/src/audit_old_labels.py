#!/usr/bin/env python3
"""Fase 0: quanto da classe "FV" do modelo antigo (target_hw, rótulo por registro CUDB inteiro,
primeiras 35000 amostras) cai de fato dentro de um episódio anotado '[' ... ']'.

Reproduz o janelamento antigo (janela 1250, passo 312 treino / 625 teste, sobre os primeiros
num_samples) e conta janelas inteiramente dentro, parcialmente dentro e fora do episódio.
Também para VF_BASE (650000 amostras = registro inteiro, janela 1250, passo 1000/1250).
Saída: results/audit/old_label_audit.csv
"""
import csv
from pathlib import Path

import numpy as np
import wfdb

ROOT = Path(__file__).resolve().parent.parent
RAW = ROOT / "data" / "raw" / "cudb"
OUT = ROOT / "results" / "audit" / "old_label_audit.csv"

CONFIGS = [
    # (modelo, conjunto, registros, num_samples, stride)
    ("target_hw", "train", ["cu01", "cu02", "cu03", "cu04", "cu07", "cu08", "cu09", "cu10"], 35000, 312),
    ("target_hw", "test", ["cu05", "cu06", "cu11", "cu12"], 35000, 625),
    ("baseline", "train", ["cu01", "cu02"], 650000, 1000),
    ("baseline", "test", ["cu05", "cu06"], 650000, 1250),
]
WIN = 1250


def vf_mask(rec):
    h = wfdb.rdheader(str(RAW / rec))
    ann = wfdb.rdann(str(RAW / rec), "atr")
    m = np.zeros(h.sig_len, dtype=bool)
    start = None
    for s, sym in zip(ann.sample, ann.symbol):
        if sym == "[":
            start = s
        elif sym == "]" and start is not None:
            m[start:s] = True
            start = None
    if start is not None:
        m[start:] = True
    return m, h.sig_len


def main():
    rows = []
    for model, split, recs, ns, stride in CONFIGS:
        tot = {"full": 0, "partial": 0, "none": 0}
        for r in recs:
            m, n = vf_mask(r)
            n = min(n, ns)
            c = {"full": 0, "partial": 0, "none": 0}
            for s in range(0, n - WIN + 1, stride):
                f = m[s:s + WIN].mean()
                c["full" if f == 1 else ("none" if f == 0 else "partial")] += 1
            for k in c:
                tot[k] += c[k]
            rows.append([model, split, r, ns, stride, c["full"], c["partial"], c["none"]])
        rows.append([model, split, "TOTAL", ns, stride, tot["full"], tot["partial"], tot["none"]])
    OUT.parent.mkdir(parents=True, exist_ok=True)
    with open(OUT, "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["modelo", "conjunto", "registro", "num_samples", "stride",
                    "jan_inteira_em_VF", "jan_parcial", "jan_fora_de_VF"])
        w.writerows(rows)
    for r in rows:
        if r[2] == "TOTAL":
            t = r[5] + r[6] + r[7]
            print(f"{r[0]:10s} {r[1]:5s}: {t:4d} janelas 'FV' -> {r[5]} inteiras em VF "
                  f"({100*r[5]/t:.1f}%), {r[6]} parciais, {r[7]} fora ({100*r[7]/t:.1f}%)")


if __name__ == "__main__":
    main()
