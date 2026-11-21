#!/usr/bin/env python3
"""Proporções de classe (segmentos de 5 s) e métricas derivadas das Tabelas V e XII do AFibri-Net.
Também recalcula, a partir das contagens da Tab. XII, Se/Sp agregadas e por média de registros,
para comparar com a linha ACC(%) impressa. Saída: stdout (copiada para dados/afibri_proporcoes.txt)."""
import csv, math
from pathlib import Path
D = Path(__file__).resolve().parents[1] / "dados"
rows = [r for r in csv.DictReader(l for l in open(D/"afibri_tabela_V.csv") if not l.startswith("#"))]
tr = [r for r in rows if r["grupo"] == "treino_e_teste"]
af = sum(int(r["af_5s"]) for r in tr); naf = sum(int(r["naf_5s"]) for r in tr)
print(f"6 bases (treino+teste, 5 s): FA={af} nao-FA={naf} fracao_FA={af/(af+naf):.4f}")
for r in rows:
    a, n = int(r["af_5s"]), int(r["naf_5s"])
    print(f"{r['base']:16s} FA={a:7d} nao-FA={n:7d} fracao_FA={a/(a+n):.4f}")
x = [r for r in csv.DictReader(l for l in open(D/"afibri_tabela_XII.csv") if not l.startswith("#"))]
for seg in ("30", "10", "5"):
    ts = sum(int(r[f"af{seg}_ts"]) for r in x); tp = sum(int(r[f"af{seg}_tp"]) for r in x)
    ns = sum(int(r[f"naf{seg}_ts"]) for r in x); nt = sum(int(r[f"naf{seg}_tp"]) for r in x)
    se_m = sum(int(r[f"af{seg}_tp"])/int(r[f"af{seg}_ts"]) for r in x)/len(x)
    sp_m = sum(int(r[f"naf{seg}_tp"])/int(r[f"naf{seg}_ts"]) for r in x)/len(x)
    se, sp = tp/ts, nt/ns
    print(f"TabXII {seg:>2}s: Se_agregada={100*se:.2f} Sp_agregada={100*sp:.2f} Se_media_reg={100*se_m:.2f} Sp_media_reg={100*sp_m:.2f} "
          f"Acc_agregada={100*(tp+nt)/(ts+ns):.2f} G-Mean_agregado={100*math.sqrt(se*sp):.2f} fracao_FA={ts/(ts+ns):.4f}")
for nome, se, sp in [("AFDB 5s 5CL LReLU 3x1", 99.26, 95.30), ("LTAF 5s ELU 4x1", 89.96, 99.90),
                     ("PCC2017 5s ELU 4x1", 93.49, 99.99), ("INCART 5s", 99.95, 99.98)]:
    print(f"G-Mean derivado {nome}: {math.sqrt(se*sp):.2f}")
