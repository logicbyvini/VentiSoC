#!/usr/bin/env python3
"""Somente leitura. Energia por inferência do back-end, v17 e v18, com a MESMA fórmula e a mesma contagem de ciclos.
Fórmula do v17 (hw/af/backend/scripts/common/collect_results.py:136-138): E = P_janela(SAIF) x ciclos_GLS x 100 ns.
Entradas: power.window.rpt (Total Power) e gls_sim.log (window=N cycles) de cada versão.
Saídas: E com os ciclos medidos no GLS (240 922) e com o núcleo da spec rev. 1.4 (240 920);
variação relativa v18/v17 da área de células pós-rota (reports/sta/qor.rpt), da potência da janela e da energia."""
import re, sys
from pathlib import Path
R = Path(__file__).resolve().parents[3]
V = {"v17": (R/"hw/af/backend/reports/power/power.window.rpt", R/"doc/ml_spec/evidencias/backend_v17/gls_sim.log"),
     "v18": (R/"hw/af/backend_v18/reports/power/power.window.rpt", R/"doc/ml_spec/evidencias/backend_v18/gls_sim.log")}
for k, (p, g) in V.items():
    pw = float(re.search(r"Total Power\s*=\s*([0-9.e+-]+)", p.read_text()).group(1))
    cyc = sorted(set(int(c) for c in re.findall(r"window=(\d+) cycles", g.read_text())))
    for c in (cyc[0], 240920):
        print(f"{k}: P={pw*1e6:.2f} uW  ciclos={c}  E={pw*c*100e-9*1e6:.3f} uJ  (ciclos distintos no GLS: {cyc})")
A = {k: float(re.search(r"Total cell area:\s*([0-9.]+)", (R/d/"reports/sta/qor.rpt").read_text()).group(1))
     for k, d in (("v17", "hw/af/backend"), ("v18", "hw/af/backend_v18"))}
P = {k: float(re.search(r"Total Power\s*=\s*([0-9.e+-]+)", p.read_text()).group(1)) for k, (p, g) in V.items()}
print(f"area celulas pos-rota: v17 {A['v17']:.3f}  v18 {A['v18']:.3f}  delta {100*(A['v18']/A['v17']-1):+.2f} %")
print(f"potencia janela e energia (mesmos ciclos): delta {100*(P['v18']/P['v17']-1):+.2f} %")
