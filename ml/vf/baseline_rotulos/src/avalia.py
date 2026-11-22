"""Resumo de 5 sementes por modo e critério de reprodução do controle (PROTOCOLO.md §6).

Uso: avalia.py <rotulo>   -> results/avaliacao_<rotulo>.txt (recusa sobrescrever)
Para 'original', aplica o §6: reproduz se h em [min-0,005; max+0,005] ou |média-h| <= 2σ (ddof=1),
em acurácia e recall VT/VF, nos 2 modos; o controle passa com 4/4.
"""
import json
import sys
from pathlib import Path

import numpy as np

B = Path(__file__).resolve().parent.parent / "results"
DIRS = {"strict": B / "train", "leakage": B / "model_replicated_leakage"}
HIST = {"strict": {"acuracia": 0.92, "recall_0": 0.70}, "leakage": {"acuracia": 1.00, "recall_0": 0.98}}
SEEDS = range(5)


def main(rot):
    out = B / f"avaliacao_{rot}.txt"
    if out.exists():
        sys.exit(f"[ERRO] {out} já existe")
    L, verif = [], []
    for modo, d in DIRS.items():
        res = [json.load(open(d / rot / f"s{s}" / "resultado.json")) for s in SEEDS]
        L.append(f"== {modo} / {rot}  suporte teste {res[0]['suporte']}  "
                 f"TF {res[0]['versoes']['tensorflow']}  Python {res[0]['versoes']['python']}")
        met = {"acuracia": [r["acuracia"] for r in res], "f1_macro": [r["f1_macro"] for r in res]}
        for k in range(3):
            met[f"recall_{k}"] = [r["recall"][k] for r in res]
            met[f"precisao_{k}"] = [r["precisao"][k] for r in res]
        for k, v in met.items():
            v = np.array(v)
            L.append(f"  {k:11s} média {v.mean():.4f}  σ {v.std(ddof=1):.4f}  mín {v.min():.4f}  máx {v.max():.4f}  "
                     f"por semente {' '.join(f'{x:.4f}' for x in v)}")
        regs = res[0]["recall_por_registro_teste"].keys()
        for reg in regs:
            v = np.array([r["recall_por_registro_teste"][reg]["recall"] for r in res])
            info = res[0]["recall_por_registro_teste"][reg]
            L.append(f"  recall registro {reg:5s} (classe {info['classe']}, n={info['n']:4d}) média {v.mean():.4f}  "
                     f"σ {v.std(ddof=1):.4f}  por semente {' '.join(f'{x:.4f}' for x in v)}")
        for s, r in zip(SEEDS, res):
            L.append(f"  matriz s{s}: {r['matriz_confusao']}")
        if rot == "original":
            for k, h in HIST[modo].items():
                v = np.array(met[k]); mu, sd = v.mean(), v.std(ddof=1)
                a = (v.min() - 0.005) <= h <= (v.max() + 0.005)
                b = abs(mu - h) <= 2 * sd
                verif.append(a or b)
                L.append(f"  [§6] {k}: histórico {h:.2f}; intervalo [{v.min()-0.005:.4f}; {v.max()+0.005:.4f}] -> {a}; "
                         f"|média-h| = {abs(mu-h):.4f} vs 2σ = {2*sd:.4f} -> {b}; {'REPRODUZ' if a or b else 'NÃO REPRODUZ'}")
    if rot == "original":
        L.append(f"CRITÉRIO §6: {sum(verif)}/4 -> {'PASSA' if all(verif) and len(verif) == 4 else 'FALHA'}")
    txt = "\n".join(L) + "\n"
    out.write_text(txt)
    print(txt)
    return 0 if (rot != "original" or all(verif)) else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1]))
