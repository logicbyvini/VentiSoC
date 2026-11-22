#!/usr/bin/env python3
"""Item 15 (E4): cópia de make_split.py (Fase 0) para o split_v2 (PROTOCOLO §12.1 e §13, 2026-11-22).
Diferenças: entrada window_counts_v2.csv, saída split_v2.json, versão/data, e a regra da fold4 (§7)
reaplicada e gravada em "val_final". Algoritmo e semente idênticos.

Fase 0: divisão por sujeito (pré-registro). Determinística (SEED fixa).

Estratos: (base, tem_FV). Dentro de cada estrato os sujeitos são ordenados por nº de janelas de FV
(desc.) com desempate aleatório e distribuídos em serpentina entre 6 grupos; o grupo de teste é
sorteado entre os 6. Os outros 5 viram as dobras de validação cruzada (fold0..fold4).
Sujeito = registro, exceto MITDB 201+202 (mesmo paciente).
Entrada: results/audit/window_counts_v2.csv  Saída: data/split_v2.json (não sobrescreve).
"""
import csv
import json
import sys
from collections import defaultdict
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parent.parent
SEED = 20261121
N_GROUPS = 6
OUT = ROOT / "data" / "split_v2.json"


def main():
    if OUT.exists():
        sys.exit(f"{OUT} já existe; não sobrescrevo.")
    rows = list(csv.DictReader(open(ROOT / "results" / "audit" / "window_counts_v2.csv")))
    subj = defaultdict(lambda: {"records": [], "db": None, "n_vf": 0, "n_vt": 0, "n_nonvf": 0})
    for r in rows:
        s = subj[r["subject"]]
        s["records"].append(f'{r["db"]}/{r["record"]}')
        s["db"] = r["db"]
        for k in ("n_vf", "n_vt", "n_nonvf"):
            s[k] += int(r[k])
    rng = np.random.default_rng(SEED)
    groups = [[] for _ in range(N_GROUPS)]
    strata = defaultdict(list)
    for name, s in subj.items():
        strata[(s["db"], s["n_vf"] > 0)].append(name)
    offset = 0
    for key in sorted(strata):
        names = strata[key]
        tie = rng.random(len(names))
        order = sorted(range(len(names)), key=lambda i: (-subj[names[i]]["n_vf"], -subj[names[i]]["n_nonvf"], tie[i]))
        for j, i in enumerate(order):
            cyc, pos = divmod(j + offset, N_GROUPS)
            g = pos if cyc % 2 == 0 else N_GROUPS - 1 - pos
            groups[g].append(names[i])
        offset += len(names)
    test_g = int(rng.integers(N_GROUPS))
    folds = [g for i, g in enumerate(groups) if i != test_g]
    summ = lambda names: {k: int(sum(subj[n][k] for n in names)) for k in ("n_vf", "n_vt", "n_nonvf")} | {
        "n_subjects": len(names), "n_subjects_vf": sum(subj[n]["n_vf"] > 0 for n in names),
        "by_db": {db: sum(subj[n]["db"] == db for n in names) for db in ("vfdb", "cudb", "mitdb")}}
    out = {
        "version": "split_v2", "seed": SEED, "created": "2026-11-22",
        "rule": "estratos (base, tem_FV); serpentina por n_vf desc.; grupo de teste sorteado",
        "test": {"subjects": sorted(groups[test_g]),
                 "records": sorted(r for n in groups[test_g] for r in subj[n]["records"]),
                 "summary": summ(groups[test_g])},
        "folds": [{"name": f"fold{i}", "subjects": sorted(g),
                   "records": sorted(r for n in g for r in subj[n]["records"]), "summary": summ(g)}
                  for i, g in enumerate(folds)],
    }
    # §7: dobra de validação do candidato final = menor participação do maior sujeito na FV do grupo
    share = {f["name"]: max(subj[n]["n_vf"] for n in f["subjects"]) / f["summary"]["n_vf"] for f in out["folds"]}
    top = {f["name"]: max(f["subjects"], key=lambda n: subj[n]["n_vf"]) for f in out["folds"]}
    vf = min(share, key=lambda k: (share[k], k))
    out["val_final"] = {"fold": vf, "rule": "menor participação do maior sujeito na FV (PROTOCOLO §7, §13)",
                        "share": {k: round(v, 4) for k, v in share.items()}, "top_subject": top}
    all_s = [n for g in groups for n in g]
    assert len(all_s) == len(set(all_s)) == len(subj)
    OUT.parent.mkdir(parents=True, exist_ok=True)
    json.dump(out, open(OUT, "w"), indent=1)
    print("test ", out["test"]["summary"])
    for f in out["folds"]:
        print(f["name"], f["summary"], "maior:", top[f["name"]], f'{share[f["name"]]:.1%}')
    print("val_final:", vf)


if __name__ == "__main__":
    main()
