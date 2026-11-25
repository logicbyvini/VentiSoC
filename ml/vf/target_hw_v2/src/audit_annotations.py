#!/usr/bin/env python3
"""Fase 0: auditoria das anotações de ritmo das bases (somente leitura dos .hea/.atr em data/raw).

Para cada registro: fs, duração, segundos por rótulo de ritmo (aux_note '(XX') e, no CUDB,
segundos entre os marcadores '[' e ']' (início/fim de flutter/fibrilação ventricular).
Saída: results/audit/annotation_audit.csv e results/audit/annotation_audit.json
"""
import csv
import json
import os
from collections import defaultdict
from pathlib import Path

import numpy as np
import wfdb

ROOT = Path(__file__).resolve().parent.parent
RAW = ROOT / "data" / "raw"
OUT = ROOT / "results" / "audit"


def rhythm_seconds(ann, sig_len, fs):
    """Segundos por rótulo de ritmo a partir de aux_note. Trecho antes da 1a anotação = '(UNLABELED'."""
    acc = defaultdict(float)
    cur, last = "(UNLABELED", 0
    for s, note in zip(ann.sample, ann.aux_note):
        n = note.strip("\x00").strip()
        if n.startswith("("):
            acc[cur] += (s - last) / fs
            cur, last = n, s
    acc[cur] += (sig_len - last) / fs
    return dict(acc)


def bracket_seconds(ann, sig_len, fs):
    """CUDB: '[' inicia e ']' termina episódio de VF/flutter."""
    total, start = 0.0, None
    for s, sym in zip(ann.sample, ann.symbol):
        if sym == "[":
            start = s
        elif sym == "]" and start is not None:
            total += (s - start) / fs
            start = None
    if start is not None:
        total += (sig_len - start) / fs
    return total


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    rows = []
    for db in ("cudb", "vfdb", "mitdb"):
        recs = sorted({p.stem for p in (RAW / db).glob("*.hea")})
        for r in recs:
            path = str(RAW / db / r)
            h = wfdb.rdheader(path)
            ann = wfdb.rdann(path, "atr")
            rs = rhythm_seconds(ann, h.sig_len, h.fs)
            syms = defaultdict(int)
            for s in ann.symbol:
                syms[s] += 1
            rows.append({
                "db": db, "record": r, "fs": h.fs, "dur_s": round(h.sig_len / h.fs, 1),
                "rhythms_s": {k: round(v, 1) for k, v in sorted(rs.items())},
                "vf_bracket_s": round(bracket_seconds(ann, h.sig_len, h.fs), 1) if db == "cudb" else None,
                "n_beats_V": syms.get("V", 0), "n_beats_N": syms.get("N", 0),
                "comments": h.comments,
            })
    for r in ("bw", "em", "ma"):
        h = wfdb.rdheader(str(RAW / "nstdb" / r))
        rows.append({"db": "nstdb", "record": r, "fs": h.fs, "dur_s": round(h.sig_len / h.fs, 1),
                     "rhythms_s": {}, "vf_bracket_s": None, "n_beats_V": 0, "n_beats_N": 0,
                     "comments": h.comments})
    with open(OUT / "annotation_audit.json", "w") as f:
        json.dump(rows, f, indent=1)
    with open(OUT / "annotation_audit.csv", "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["db", "record", "fs", "dur_s", "vf_bracket_s", "n_V", "n_N", "rhythms_s"])
        for x in rows:
            w.writerow([x["db"], x["record"], x["fs"], x["dur_s"], x["vf_bracket_s"], x["n_beats_V"],
                        x["n_beats_N"], ";".join(f"{k}={v}" for k, v in x["rhythms_s"].items())])
    print(f"{len(rows)} registros -> {OUT}")


if __name__ == "__main__":
    main()
