#!/usr/bin/env python3
"""Somente leitura. Reconstrói o janelamento do script do apêndice A do TCC
(TCC_MAIN, linhas ~1187-1590: num_samples=150000, janela 1250, passo 312 treino / 625 teste,
resample_poly para 250 Hz) e mede, a partir das anotações PhysioNet, a fração das janelas
rotuladas "FV" (CUDB) dentro de '[...]' e das rotuladas "Normal" (MITDB) dentro de ritmo '(N'.
Anotações lidas de ml/vf/target_hw_v2/data/raw (conferidas contra SHA256SUMS da PhysioNet).
Saída: doc/ml_spec/dados/tcc_label_audit.csv
"""
import csv
from pathlib import Path
import numpy as np
import wfdb

REPO = Path(__file__).resolve().parents[3]
RAW = REPO / "ml" / "vf" / "target_hw_v2" / "data" / "raw"
OUT = Path(__file__).resolve().parents[1] / "dados" / "tcc_label_audit.csv"
NS, WIN, FS = 150000, 1250, 250
CFG = [("treino", "cudb", ["cu01", "cu02", "cu03", "cu04", "cu07", "cu08", "cu09", "cu10"], 312),
       ("teste", "cudb", ["cu05", "cu06", "cu11", "cu12"], 625),
       ("treino", "mitdb", ["100", "101", "103", "105", "109", "111", "112", "113", "117", "118", "119", "121"], 312),
       ("teste", "mitdb", ["106", "108", "115", "116"], 625)]


def mask(db, rec):
    h = wfdb.rdheader(str(RAW / db / rec)); a = wfdb.rdann(str(RAW / db / rec), "atr")
    n_read = min(NS, h.sig_len)
    n250 = int(np.ceil(n_read * FS / h.fs)) if h.fs != FS else n_read  # resample_poly(up=250, down=fs)
    m = np.zeros(n250, bool); k = FS / h.fs
    if db == "cudb":
        st = None
        for s, sy in zip(a.sample, a.symbol):
            if sy == "[": st = s
            elif sy == "]" and st is not None: m[int(st*k):int(s*k)] = True; st = None
        if st is not None: m[int(st*k):] = True
    else:
        cur, last = None, 0
        for s, note in zip(a.sample, a.aux_note):
            n = note.strip("\x00").strip()
            if n.startswith("("):
                if cur == "(N": m[int(last*k):int(s*k)] = True
                cur, last = n, s
        if cur == "(N": m[int(last*k):] = True
    return m


rows = []
for split, db, recs, stride in CFG:
    t = {"in": 0, "part": 0, "out": 0}
    for r in recs:
        m = mask(db, r); c = {"in": 0, "part": 0, "out": 0}
        for s in range(0, len(m) - WIN + 1, stride):
            f = m[s:s+WIN].mean(); c["in" if f == 1 else "out" if f == 0 else "part"] += 1
        rows.append([split, db, r, stride, c["in"], c["part"], c["out"]])
        for k in t: t[k] += c[k]
    rows.append([split, db, "TOTAL", stride, t["in"], t["part"], t["out"]])
OUT.parent.mkdir(parents=True, exist_ok=True)
with open(OUT, "w", newline="") as f:
    w = csv.writer(f); w.writerow(["conjunto", "base", "registro", "passo", "jan_inteira_no_rotulo", "jan_parcial", "jan_fora_do_rotulo"]); w.writerows(rows)
for r in rows:
    if r[2] == "TOTAL":
        n = sum(r[4:]); print(f"{r[0]:6s} {r[1]:5s} n={n:4d} dentro={r[4]} ({100*r[4]/n:.1f}%) parcial={r[5]} fora={r[6]} ({100*r[6]/n:.1f}%)")
