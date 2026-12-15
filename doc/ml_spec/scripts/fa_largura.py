#!/usr/bin/env python3
"""Somente leitura. Resume as variantes de largura da FA (ml/af/optim_sw/runs, merge 1d77d40) para o conferidor.

Lê result.json e training_history.json de cada execução (variante x semente) e grava
doc/ml_spec/dados/fa_largura.txt com os valores por execução e a média e o desvio padrão amostral
(ddof = 1) por variante, em %, com precisão completa. O TCC arredonda para 2 casas.

Os valores de result.json foram conferidos contra os checkpoints (recalibração de tau na validação
e avaliação do teste); a maior diferença foi de 5e-8.

Uso (da raiz do repo):
    python3 -I -B doc/ml_spec/scripts/fa_largura.py [--runs DIR] [--saida ARQ]
"""
import argparse
import hashlib
import json
import statistics as st
from pathlib import Path

R = Path(__file__).resolve().parents[3]
VARIANTES = (("target_hw", "4/8/16"), ("optim_sw_x2", "8/16/32"), ("optim_sw_x4", "16/32/64"))
SEMENTES = (42, 7, 1)
METRICAS = (("S_val", None), ("Se", "sens"), ("Sp", "spec"), ("G-Mean", "gmean"), ("AUC", "auc"))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--runs", default=str(R / "ml/af/optim_sw/runs"))
    ap.add_argument("--saida", default=str(R / "doc/ml_spec/dados/fa_largura.txt"))
    a = ap.parse_args()
    runs = Path(a.runs)
    out = ["Variantes de largura da FA (protocolo do v18, FP32), fonte para confere_tcc.py",
           "gerado por doc/ml_spec/scripts/fa_largura.py a partir de ml/af/optim_sw/runs (merge 1d77d40)",
           "valores em %, precisão completa; dp amostral (ddof = 1, n = 3); S_val = escore de validação na época escolhida",
           "métricas de teste no limiar tau calibrado na validação", ""]
    agg = {}
    for var, can in VARIANTES:
        for s in SEMENTES:
            d = runs / f"{var}_s{s}"
            r = json.loads((d / "result.json").read_text())
            sha = hashlib.sha256((d / "afib_model.pth").read_bytes()).hexdigest()
            if sha != r["checkpoint_sha256"]:
                raise SystemExit(f"{d}: SHA-256 do checkpoint difere do result.json")
            v = {"S_val": r["val_score_S"]}
            v.update({m: 100 * r["test"][k] for m, k in METRICAS if k})
            agg.setdefault(var, []).append(v)
            out.append(f"execucao {var} canais {can} semente {s} parametros {r['params']} macs {r['macs_per_window']} "
                       f"epoca {r['best_epoch']} de {r['epochs_run']} tau {r['tau']!r} "
                       + " ".join(f"{m} {v[m]!r}" for m, _ in METRICAS) + f" sha256 {sha[:16]}")
    out.append("")
    for var, can in VARIANTES:
        for m, _ in METRICAS:
            xs = [v[m] for v in agg[var]]
            out.append(f"agregado {var} canais {can} {m} media {st.mean(xs)!r} dp {st.stdev(xs)!r}")
    for var, _ in VARIANTES[1:]:
        for m in ("G-Mean", "AUC"):
            c = [v[m] for v in agg["target_hw"]]
            d = [v[m] - cc for v, cc in zip(agg[var], c)]
            out.append(f"diferenca {var} menos controle {m} media {st.mean(d)!r} por semente "
                       + " ".join(repr(x) for x in d))
    Path(a.saida).write_text("\n".join(out) + "\n", encoding="utf-8")
    print("\n".join(out))


if __name__ == "__main__":
    main()
