"""Builds the tables of reports/optim_sw_fa.md from ml/af/optim_sw/runs/*/result.json.
A run without result.json is listed as incomplete, with no numbers."""
import json
import os
import sys

import numpy as np

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", "..", ".."))
RUNS = os.path.join(ROOT, "ml", "af", "optim_sw", "runs")
VARIANTS = [("target_hw", "4/8/16"), ("optim_sw_x2", "8/16/32"), ("optim_sw_x4", "16/32/64")]
SEEDS = [42, 7, 1]


def f2(x):
    return f"{x:.2f}".replace(".", ",")


def load(v, s):
    p = os.path.join(RUNS, f"{v}_s{s}", "result.json")
    return json.load(open(p)) if os.path.exists(p) else None


def main():
    out = []
    res = {v: {s: load(v, s) for s in SEEDS} for v, _ in VARIANTS}
    out.append("| Variante | Canais | Semente | Parâmetros | MACs/janela | Época escolhida | S val | Se teste | Sp teste | G-Mean teste | AUC teste |")
    out.append("|---|---|---|---|---|---|---|---|---|---|---|")
    stats = {}
    for v, ch in VARIANTS:
        rows = []
        for s in SEEDS:
            r = res[v][s]
            if r is None:
                st = "em execução ou interrompida" if os.path.isdir(os.path.join(RUNS, f"{v}_s{s}")) else "pendente"
                out.append(f"| `{v}` | {ch} | {s} | | | | {st}, sem números | | | | |")
                continue
            t = r["test"]
            vals = [r["val_score_S"], 100 * t["sens"], 100 * t["spec"], 100 * t["gmean"], 100 * t["auc"]]
            rows.append(vals)
            out.append(f"| `{v}` | {ch} | {s} | {r['params']} | {r['macs_per_window']} | {r['best_epoch']} de {r['epochs_run']} | "
                       + " | ".join(f2(x) for x in vals) + " |")
        if len(rows) == len(SEEDS):
            a = np.array(rows)
            m, sd = a.mean(0), a.std(0, ddof=1)
            stats[v] = (m, sd, a)
            out.append(f"| **`{v}` média ± dp** | {ch} | 3 | | | | " + " | ".join(f"{f2(x)} ± {f2(y)}" for x, y in zip(m, sd)) + " |")
        else:
            out.append(f"| **`{v}` média ± dp** | {ch} | | | | | não calculada (execução incompleta) | | | | |")
    out.append("")
    out.append("| Comparação | Δ G-Mean teste (média) | dp controle | dp variante | Δ por semente (42 / 7 / 1) |")
    out.append("|---|---|---|---|---|")
    if "target_hw" in stats:
        mc, sdc, ac = stats["target_hw"]
        for v, _ in VARIANTS[1:]:
            if v not in stats:
                out.append(f"| `{v}` − controle | não calculada | | | |")
                continue
            mv, sdv, av = stats[v]
            d = av[:, 3] - ac[:, 3]
            out.append(f"| `{v}` − controle | {f2(mv[3] - mc[3])} | {f2(sdc[3])} | {f2(sdv[3])} | "
                       + " / ".join(f2(x) for x in d) + " |")
    out.append("")
    out.append("Validação no paciente 04043, no limiar τ calibrado de cada modelo")
    out.append("")
    out.append("| Variante | Semente | τ | Sp 04043 | Se 04043 |")
    out.append("|---|---|---|---|---|")
    for v, _ in VARIANTS:
        for s in SEEDS:
            r = res[v][s]
            if r is None:
                continue
            pp = r["val_per_patient_at_tau"]["04043"]
            out.append(f"| `{v}` | {s} | {f2(r['tau'])} | {f2(100 * pp['spec'])} | {f2(100 * pp['sens'])} |")
    print("\n".join(out))


if __name__ == "__main__":
    sys.exit(main())
