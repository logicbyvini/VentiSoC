#!/usr/bin/env python3
"""Somente leitura. Extrai do transcript da sessão Claude Code ae7c9a0b (treino FA v18) os blocos
de COMANDO e SAÍDA de ferramenta que mencionam semente (seed) junto de escore/04043, preservando
o índice da linha do .jsonl e o timestamp, para rastreabilidade da varredura de sementes.
Saída: doc/ml_spec/evidencias/seed_sweep_raw.txt
"""
import json, re, sys
from pathlib import Path
J = Path.home() / ".claude/projects/-home-physicsofsemiconductors-Projetos-VentiSoC-ml-af-target-hw/ae7c9a0b-8c90-43c6-8750-8019cd159626.jsonl"
OUT = Path(__file__).resolve().parents[1] / "evidencias" / "seed_sweep_raw.txt"
pat = re.compile(r"seed", re.I)
ctx = re.compile(r"04043|score|Score|G-?Mean|AUC", re.I)
out = []
for i, line in enumerate(open(J)):
    try:
        d = json.loads(line)
    except Exception:
        continue
    ts = d.get("timestamp", "")
    msg = d.get("message", {})
    content = msg.get("content") if isinstance(msg, dict) else None
    if not isinstance(content, list):
        continue
    for c in content:
        txt = None
        if c.get("type") == "tool_result":
            cc = c.get("content")
            txt = cc if isinstance(cc, str) else "\n".join(x.get("text", "") for x in (cc or []) if isinstance(x, dict))
            kind = "SAIDA"
        elif c.get("type") == "tool_use":
            txt = json.dumps(c.get("input", {}), ensure_ascii=False)
            kind = "COMANDO"
        if txt and pat.search(txt) and ctx.search(txt):
            out.append(f"===== jsonl_linha={i} ts={ts} tipo={kind} =====\n{txt}\n")
OUT.parent.mkdir(parents=True, exist_ok=True)
OUT.write_text("\n".join(out))
print(len(out), "blocos ->", OUT)
