#!/usr/bin/env python3
"""Fase 0: janelas puras disponíveis por registro e classe (somente anotações, sem sinal).

Definições (propostas no PROTOCOLO.md):
  - Janela: 1000 amostras a 250 Hz (4 s), sem sobreposição, inteiramente dentro de um trecho de
    uma única classe. MITDB (360 Hz) tem os instantes convertidos para 250 Hz.
  - Classe 1 (FV): VFDB '(VF', '(VFIB', '(VFL'; MITDB '(VFL'; CUDB entre '[' e ']'.
  - Variante VT: VT entra na classe 1 (contado à parte, coluna n_vt).
  - Classe 0 (não-FV): qualquer ritmo anotado de VFDB/MITDB exceto VT, VF*, NOISE, ASYS e trechos
    sem rótulo. CUDB fora de '[...]' é EXCLUÍDO (anotação não definitiva; VT precede a FV).
  - Classe 2 (ruído): gerada a partir de janelas da classe 0 + ruído NSTDB (não contada aqui).
Saída: results/audit/window_counts.csv
"""
import csv
from pathlib import Path

import numpy as np
import wfdb

ROOT = Path(__file__).resolve().parent.parent
RAW = ROOT / "data" / "raw"
OUT = ROOT / "results" / "audit" / "window_counts.csv"
FS, WIN = 250, 1000
VF = {"(VF", "(VFIB", "(VFL"}
EXCL = {"(VT", "(NOISE", "(ASYS", "(UNLABELED"} | VF


def segments_from_rhythm(ann, sig_len):
    segs, cur, last = [], "(UNLABELED", 0
    for s, note in zip(ann.sample, ann.aux_note):
        n = note.strip("\x00").strip()
        if n.startswith("("):
            segs.append((cur, last, s))
            cur, last = n, s
    segs.append((cur, last, sig_len))
    return segs


def n_windows(a, b):
    return max(0, (b - a) // WIN)


def count_record(db, rec):
    path = str(RAW / db / rec)
    h = wfdb.rdheader(path)
    ann = wfdb.rdann(path, "atr")
    k = FS / h.fs
    n_vf = n_nonvf = n_vt = 0
    if db == "cudb":
        start = None
        for s, sym in zip(ann.sample, ann.symbol):
            if sym == "[":
                start = s
            elif sym == "]" and start is not None:
                n_vf += n_windows(start, s)
                start = None
        if start is not None:
            n_vf += n_windows(start, h.sig_len)
    else:
        for lab, a, b in segments_from_rhythm(ann, h.sig_len):
            a, b = int(round(a * k)), int(round(b * k))
            if lab in VF:
                n_vf += n_windows(a, b)
            elif lab == "(VT":
                n_vt += n_windows(a, b)
            elif lab not in EXCL:
                n_nonvf += n_windows(a, b)
    return n_vf, n_vt, n_nonvf


def main():
    rows = []
    for db in ("vfdb", "cudb", "mitdb"):
        for rec in sorted({p.stem for p in (RAW / db).glob("*.hea")}):
            subject = "mitdb_201_202" if (db == "mitdb" and rec in ("201", "202")) else f"{db}_{rec}"
            rows.append([db, rec, subject, *count_record(db, rec)])
    with open(OUT, "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["db", "record", "subject", "n_vf", "n_vt", "n_nonvf"])
        w.writerows(rows)
    a = np.array([r[3:] for r in rows])
    for db in ("vfdb", "cudb", "mitdb"):
        m = np.array([r[0] == db for r in rows])
        print(f"{db:6s} regs={m.sum():3d} com_FV={int((a[m,0]>0).sum()):3d} "
              f"FV={a[m,0].sum():6d} VT={a[m,1].sum():5d} naoFV={a[m,2].sum():6d}")
    print(f"TOTAL FV={a[:,0].sum()} VT={a[:,1].sum()} naoFV={a[:,2].sum()} "
          f"sujeitos={len({r[2] for r in rows})} sujeitos_com_FV={len({r[2] for r in rows if r[3]>0})}")


if __name__ == "__main__":
    main()
