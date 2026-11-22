#!/usr/bin/env python3
"""Item 15 (E3): posições de janela por registro e classe, só pelas anotações (sem sinal).

Regras: PROTOCOLO.md §3, §4 (passo 3) e §12.1 (D1, D2, D10 e "Interpretações de implementação").
  - Classes de trecho: 'vf' (VFDB '(VF','(VFIB','(VFL'; MITDB '(VFL'; CUDB entre '[' e ']'),
    'vt' ('(VT'; D1: fora do treino, descritivo no teste), 'nonvf' (outro ritmo anotado de
    VFDB/MITDB) e 'excl' ('(NOISE', '(ASYS', antes da 1ª anotação de ritmo; CUDB fora de '[...]', D2).
  - Trechos consecutivos da mesma classe são unidos; guarda de 2 s (500 amostras) dentro de cada
    trecho, em toda fronteira com outra classe (início/fim do registro não são fronteira).
  - Janela [s, s+1000) com s = a' + k·passo no trecho útil [a', b'), s >= 2500 (10 s de histórico)
    e s + 1000 <= comprimento (MITDB: comprimento reamostrado para 250 Hz, ceil(n·25/36)).
  - D10 (descritivo): janela que contém uma anotação '~' (qualidade de sinal) em [s, s+1000).
Entrada: data/raw/<base>/*.hea, *.atr.  Saída: results/audit/window_counts_v2.csv (não sobrescreve).
As funções segmentos() e posicoes() são reusadas por build_windows.py.
"""
import csv
import math
import sys
from pathlib import Path

import wfdb

ROOT = Path(__file__).resolve().parent.parent
RAW = ROOT / "data" / "raw"
OUT = ROOT / "results" / "audit" / "window_counts_v2.csv"
FS, WIN, GUARD, HIST = 250, 1000, 500, 2500
VF = {"(VF", "(VFIB", "(VFL"}
EXCL = {"(NOISE", "(ASYS", "(UNLABELED"}
DBS = ("vfdb", "cudb", "mitdb")


def classe(lab):
    if lab in VF:
        return "vf"
    if lab == "(VT":
        return "vt"
    if lab in EXCL:
        return "excl"
    return "nonvf"


def _ler(db, rec):
    path = str(RAW / db / rec)
    h = wfdb.rdheader(path)
    ann = wfdb.rdann(path, "atr")
    if h.fs == FS:
        k, n = 1.0, h.sig_len
    elif h.fs == 360:
        k, n = FS / 360, math.ceil(h.sig_len * 25 / 36)  # tamanho de resample_poly(up=25, down=36)
    else:
        raise ValueError(f"{db}/{rec}: fs {h.fs}")
    return h, ann, k, n


def segmentos(db, rec):
    """Lista de (classe, a, b) em amostras a 250 Hz, unida por classe, e o comprimento a 250 Hz."""
    h, ann, k, n = _ler(db, rec)
    aux = ann.aux_note if ann.aux_note is not None else [""] * len(ann.sample)
    raw = []
    if db == "cudb":
        cur, last = "excl", 0
        for s, sym in zip(ann.sample, ann.symbol):
            s = int(s)
            if sym == "[" and cur == "excl":
                raw.append((cur, last, s)); cur, last = "vf", s
            elif sym == "]" and cur == "vf":
                raw.append((cur, last, s)); cur, last = "excl", s
        raw.append((cur, last, n))
    else:
        cur, last = "excl", 0  # antes da 1ª anotação de ritmo: sem rótulo
        for s, note in zip(ann.sample, aux):
            note = (note or "").strip("\x00").strip()
            if note.startswith("("):
                s = int(round(int(s) * k))
                raw.append((cur, last, s)); cur, last = classe(note), s
        raw.append((cur, last, n))
    seg = []
    for c, a, b in raw:
        if b <= a:
            continue
        if seg and seg[-1][0] == c and seg[-1][2] == a:
            seg[-1] = (c, seg[-1][1], b)
        else:
            seg.append((c, a, b))
    return seg, n


def posicoes(db, rec, passo):
    """{classe: [s, ...]} para 'vf', 'vt', 'nonvf' com o passo dado."""
    seg, n = segmentos(db, rec)
    out = {"vf": [], "vt": [], "nonvf": []}
    for i, (c, a, b) in enumerate(seg):
        if c == "excl":
            continue
        a2 = a + (GUARD if i > 0 else 0)
        b2 = b - (GUARD if i < len(seg) - 1 else 0)
        s = a2
        while s + WIN <= b2:
            if s >= HIST and s + WIN <= n:
                out[c].append(s)
            s += passo
    return out


def tils(db, rec):
    """Posições das anotações '~' a 250 Hz."""
    h, ann, k, n = _ler(db, rec)
    return [int(round(int(s) * k)) for s, sym in zip(ann.sample, ann.symbol) if sym == "~"]


def subject_of(db, rec):
    return "mitdb_201_202" if (db == "mitdb" and rec in ("201", "202")) else f"{db}_{rec}"


def main():
    if OUT.exists():
        sys.exit(f"{OUT} já existe; não sobrescrevo.")
    cols = ["db", "record", "subject", "n_vf", "n_vt", "n_nonvf",
            "n_vf_p500", "n_vt_p500", "n_nonvf_p500", "til_vf", "til_vt", "til_nonvf"]
    rows = []
    for db in DBS:
        for rec in sorted({p.stem for p in (RAW / db).glob("*.hea")}):
            p1, p5, t = posicoes(db, rec, 1000), posicoes(db, rec, 500), tils(db, rec)
            til = {c: sum(any(s <= x < s + WIN for x in t) for s in p1[c]) for c in p1}
            rows.append([db, rec, subject_of(db, rec),
                         len(p1["vf"]), len(p1["vt"]), len(p1["nonvf"]),
                         len(p5["vf"]), len(p5["vt"]), len(p5["nonvf"]),
                         til["vf"], til["vt"], til["nonvf"]])
    OUT.parent.mkdir(parents=True, exist_ok=True)
    with open(OUT, "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(cols)
        w.writerows(rows)
    for db in DBS:
        r = [x for x in rows if x[0] == db]
        tot = [sum(x[i] for x in r) for i in range(3, len(cols))]
        print(f"{db:6s} regs={len(r):3d} com_FV={sum(x[3] > 0 for x in r):3d} " +
              " ".join(f"{c}={v}" for c, v in zip(cols[3:], tot)))
    tot = [sum(x[i] for x in rows) for i in range(3, len(cols))]
    print("TOTAL " + " ".join(f"{c}={v}" for c, v in zip(cols[3:], tot)) +
          f" sujeitos={len({x[2] for x in rows})} sujeitos_com_FV={len({x[2] for x in rows if x[3] > 0})}")


if __name__ == "__main__":
    main()
