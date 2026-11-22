#!/usr/bin/env python3
"""
Pendencia 3 do handoff_cap7 §8 (make prove-acc): conferidor do numero de cobertura com waivers.

1. Falha se o numero de cobertura com waivers do v18 (GROUP do urgReport waived; regex NUM abaixo,
   com virgula ou ponto decimal) aparecer em arquivo de texto do
   repo fora dos registros de sessao (doc/ml_spec/handoff_*.md), de doc/ml_spec/evidencias/ e de
   doc/ml_spec/dados/. Motivo: os waivers W1/W2 foram refutados no v18 e W3-W5 nunca foram provados.
2. Confere, nas testemunhas (evidencias/prove_acc/v18_4EBF3FF6_witness.json), os extremos citados nos
   textos: todas as 9 janelas atingem o bin, maximo TOP5 = +43816, minimo LOW5 = -71740.

Uso (da raiz do repo):  python3 -I -B doc/ml_spec/scripts/confere_cobertura_docs.py
Saida: doc/ml_spec/dados/confere_cobertura_docs.txt; codigo 0 so se todas as conferencias passarem.
"""
import json
import os
import re
import subprocess
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
ML = "doc/ml_spec"
OUT = os.path.join(ROOT, ML, "dados", "confere_cobertura_docs.txt")
WIT = os.path.join(ROOT, ML, "evidencias", "prove_acc", "v18_4EBF3FF6_witness.json")
NUM = re.compile(r"(?<![\d.,])95[,.]" + r"97(?!\d)")        # literal split: this file must not match itself
EXTS = (".md", ".tex", ".el", ".txt", ".py", ".sh", ".sv", ".svh")
ALLOWED = (re.compile(rf"^{ML}/handoff_[^/]*\.md$"), re.compile(rf"^{ML}/evidencias/"),
           re.compile(rf"^{ML}/dados/"))

out, fails = [], []


def check(ok, msg):
    out.append(("  OK    " if ok else "  FALHA ") + msg)
    if not ok:
        fails.append(msg)


files = subprocess.run(["git", "ls-files", "-co", "--exclude-standard"], cwd=ROOT, capture_output=True,
                       text=True, check=True).stdout.split("\n")
hits, allowed = [], []
for f in files:
    if not f.endswith(EXTS) or not os.path.isfile(os.path.join(ROOT, f)):
        continue
    try:
        lines = open(os.path.join(ROOT, f), encoding="utf-8").read().split("\n")
    except UnicodeDecodeError:
        continue
    for n, ln in enumerate(lines, 1):
        if NUM.search(ln):
            (allowed if any(a.search(f) for a in ALLOWED) else hits).append(f"{f}:{n}")

out.append("1. Numero de cobertura com waivers do v18")
for h in hits:
    out.append(f"        fora das areas permitidas: {h}")
check(not hits, f"nenhuma ocorrencia fora de handoff_*.md, evidencias/ e dados/ ({len(hits)} encontradas)")
out.append(f"        ocorrencias permitidas (registros, evidencias, dados): {len(allowed)}")

out.append("2. Testemunhas do v18 (extremos citados nos textos)")
w = json.load(open(WIT))
rs = w["results"]
top = [r["acc2_bit_true"] for r in rs if r["bin"] == "conv2/ACC_TOP5"]
low = [r["acc2_bit_true"] for r in rs if r["bin"] == "conv2/ACC_LOW5"]
check(w["param_hash32"] == "4EBF3FF6", f"hash {w['param_hash32']}")
check(len(rs) == 9 and all(r["reaches_bin"] for r in rs), f"{len(rs)} janelas, todas atingem o bin")
check(len(top) == 5 and max(top) == 43816 and min(top) >= w["top_edge"] == 43672,
      f"TOP5: {len(top)} janelas, max {max(top):+d}, borda {w['top_edge']:+d}")
check(len(low) == 4 and min(low) == -71740 and max(low) <= w["low_edge"] == -71500,
      f"LOW5: {len(low)} janelas, min {min(low):+d}, borda {w['low_edge']:+d}")

out.append("")
out.append(f"resultado: {'OK' if not fails else 'FALHA: ' + '; '.join(fails)}")
open(OUT, "w").write("\n".join(out) + "\n")
print("\n".join(out))
sys.exit(1 if fails else 0)
