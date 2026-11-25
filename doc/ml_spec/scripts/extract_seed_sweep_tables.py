#!/usr/bin/env python3
"""Somente leitura. Do transcript ae7c9a0b extrai: (1) o código do harness exp.py (definição das
tags/argumentos), (2) toda tabela de resumo 'tag best score' e toda linha 'BEST'/'tag epN ... score'
das saídas de ferramenta, com índice de linha do .jsonl e timestamp.
Saída: doc/ml_spec/evidencias/seed_sweep_tables.txt
"""
import json, re
from pathlib import Path
J = Path.home() / ".claude/projects/-home-physicsofsemiconductors-Projetos-VentiSoC-ml-af-target-hw/ae7c9a0b-8c90-43c6-8750-8019cd159626.jsonl"
OUT = Path(__file__).resolve().parents[1] / "evidencias" / "seed_sweep_tables.txt"
out = []
for i, line in enumerate(open(J)):
    try: d = json.loads(line)
    except Exception: continue
    ts = d.get("timestamp", ""); m = d.get("message", {})
    c = m.get("content") if isinstance(m, dict) else None
    if not isinstance(c, list): continue
    for x in c:
        if x.get("type") == "tool_use":
            cmd = json.dumps(x.get("input", {}), ensure_ascii=False)
            if "exp.py" in cmd and ("add_argument" in cmd or "TAGS" in cmd or "--tag" in cmd and "cat >" in cmd):
                out.append(f"===== jsonl_linha={i} ts={ts} COMANDO (harness) =====\n" + x["input"].get("command", cmd) + "\n")
        elif x.get("type") == "tool_result":
            cc = x.get("content")
            t = cc if isinstance(cc, str) else "\n".join(y.get("text", "") for y in (cc or []) if isinstance(y, dict))
            keep = [l for l in t.splitlines() if re.match(r"^(tag\s+best|\S+\s+\d+\s+\d+\.\d+\s+\|)", l)]
            if keep:
                out.append(f"===== jsonl_linha={i} ts={ts} SAIDA (resumo) =====\n" + "\n".join(keep) + "\n")
OUT.write_text("\n".join(out)); print(len(out), "blocos ->", OUT)
