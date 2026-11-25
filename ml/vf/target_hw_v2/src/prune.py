#!/usr/bin/env python3
"""Item 15 (E7/E9): poda estruturada por filtro (norma L1) + fine-tuning (PROTOCOLO §8, §12.1).

Para o modelo denso de (dobra de validação, semente) e uma retenção r ∈ {1,0; 0,75; 0,5; 0,4; 0,3; 0,25; 0,2}:
  - canais = max(1, ⌊c·r⌋) por camada convolucional (16, 32, 48);
  - em cada conv, ficam os filtros de maior norma L1 do peso ORIGINAL (desempate pelo menor índice); BN da camada e
    canais de entrada da camada seguinte (conv seguinte ou Linear) são cortados de acordo;
  - fine-tuning: até 20 épocas, AdamW lr 3e-4 (wd 1e-3), sem ReduceLROnPlateau, mesma regra de early stopping
    (paciência 10 sobre S na dobra de validação) e checkpoint = melhor S entre as épocas 1–20; mesmos dados,
    amostragem e augmentation do denso (src/train.py). S logo após a poda (época 0) é registrado só como informação.
  - semente do fine-tune = semente do denso.
Saídas (recusa sobrescrever): weights/poda_r<r>_f<k>_s<semente>_<AAAAMMDD>.pt (+ MANIFEST.sha256),
  results/fase2/poda_r<r>_f<k>_s<semente>/{history.json, val_pred.npz, resumo.json}.
Uso: python src/prune.py --val fold4 --seed 0 --r 0.5 [--raiz DIR --smoke]
O teste nunca é lido.
"""
import argparse
import hashlib
import json
import math
import sys
from datetime import date
from pathlib import Path

import numpy as np
import torch
from torch import nn

sys.path.insert(0, str(Path(__file__).resolve().parent))
from train import (CANAIS, CNN, FOLDS, ROOT, custo, dados_rodada, grava_ckpt, metricas,  # noqa: E402
                   prever, semeia, treina)

RETENCOES = (1.0, 0.75, 0.5, 0.4, 0.3, 0.25, 0.2)


def mantidos(w, k):
    l1 = w.abs().reshape(w.shape[0], -1).sum(1).numpy()
    ordem = sorted(range(len(l1)), key=lambda i: (-l1[i], i))
    return sorted(ordem[:k])


def poda(dense, r):
    c = tuple(max(1, math.floor(x * r)) for x in CANAIS)
    sd = dense.state_dict()
    convs, bns, lin = ["f.0", "f.4", "f.8"], ["f.1", "f.5", "f.9"], "f.14"
    novo = CNN(c)
    nsd = novo.state_dict()
    entrada = [0]
    for li, (cv, bn) in enumerate(zip(convs, bns)):
        w = sd[f"{cv}.weight"]
        keep = mantidos(w, c[li])
        nsd[f"{cv}.weight"] = w[keep][:, entrada].clone()
        if f"{cv}.bias" in sd:
            nsd[f"{cv}.bias"] = sd[f"{cv}.bias"][keep].clone()
        for t in ("weight", "bias", "running_mean", "running_var"):
            nsd[f"{bn}.{t}"] = sd[f"{bn}.{t}"][keep].clone()
        nsd[f"{bn}.num_batches_tracked"] = sd[f"{bn}.num_batches_tracked"].clone()
        entrada = keep
    nsd[f"{lin}.weight"] = sd[f"{lin}.weight"][:, entrada].clone()
    nsd[f"{lin}.bias"] = sd[f"{lin}.bias"].clone()
    novo.load_state_dict(nsd)
    return novo, c


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--val", required=True, choices=FOLDS)
    ap.add_argument("--seed", type=int, required=True)
    ap.add_argument("--r", type=float, required=True, choices=RETENCOES)
    ap.add_argument("--raiz", default=str(ROOT))
    ap.add_argument("--smoke", action="store_true")
    a = ap.parse_args()
    raiz = Path(a.raiz)
    k = a.val[-1]
    run = f"poda_r{a.r:.2f}_f{k}_s{a.seed}"
    rdir = raiz / "results" / "fase2" / run
    if (rdir / "resumo.json").exists():
        sys.exit(f"{rdir} já tem resumo.json; não sobrescrevo.")
    dres = json.load(open(raiz / "results" / "fase1" / f"denso_f{k}_s{a.seed}" / "resumo.json"))
    ck = torch.load(raiz / dres["ckpt"], weights_only=False)
    dense = CNN(tuple(ck["canais"]))
    dense.load_state_dict(ck["state_dict"])
    rdir.mkdir(parents=True, exist_ok=True)
    semeia(a.seed)
    tr, curva, va = dados_rodada(a.val, a.smoke)
    model, c = poda(dense, a.r)
    m0 = metricas(prever(model, va["X"]), va["y"], va["subject"])
    with open(rdir / "history.jsonl", "w") as log:
        best, hist, best_ep = treina(model, tr, curva, va, a.seed, 3e-4, 2 if a.smoke else 20, False, log, a.smoke)
    model.load_state_dict(best)
    lg = prever(model, va["X"])
    mv = metricas(lg, va["y"], va["subject"])
    nome = f"poda_r{a.r:.2f}_f{k}_s{a.seed}_{date.today():%Y%m%d}.pt"
    p, sha = grava_ckpt(raiz, nome, {"state_dict": best, "canais": c, "val": a.val, "seed": a.seed, "r": a.r,
                                      "melhor_epoca": best_ep, "denso": dres["ckpt"], "denso_sha256": dres["sha256"]})
    np.savez(rdir / "val_pred.npz", logits=lg, y=va["y"], subject=va["subject"], db=va["db"], start=va["start"])
    params, macs = custo(c)
    json.dump(hist, open(rdir / "history.json", "w"), indent=1)
    res = {"run": run, "val": a.val, "seed": a.seed, "r": a.r, "canais": c, "params": params, "macs": macs,
           "melhor_epoca": best_ep, "epocas": len(hist), "ckpt": str(p.relative_to(raiz)), "sha256": sha,
           "S_val_pos_poda_sem_finetune": m0["S"], "val_metricas": mv, "smoke": a.smoke,
           "val_pred_sha256": hashlib.sha256((rdir / "val_pred.npz").read_bytes()).hexdigest(), "denso": dres["ckpt"]}
    json.dump(res, open(rdir / "resumo.json", "w"), indent=1, ensure_ascii=False)
    print(f"{run}: canais {c}, S pós-poda {m0['S']:.4f}, melhor época {best_ep}/{len(hist)}, S_val {mv['S']:.4f}")


if __name__ == "__main__":
    main()
