#!/usr/bin/env python3
"""Item 15 (E7/E8): treino do modelo DENSO (PROTOCOLO §6, §7, §12.1, §12.3). Uma rodada = (dobra de validação, semente).

  - Treino: as 4 outras dobras, passo 500 (rótulos 0, 1, 2). Validação: a dobra k, passo 1000.
    Curva de treino: as 4 dobras de treino com passo 1000, em modo eval, sem augmentation (§6).
  - Arquitetura fixa do §7; entropia cruzada; AdamW lr 1e-3, wd 1e-3, batch 64, até 60 épocas.
  - ReduceLROnPlateau (max, fator 0,5, paciência 4) e early stopping (paciência 10) sobre S na validação;
    checkpoint = melhor S (1ª ocorrência do máximo).
  - Amostragem: torch.multinomial com reposição (o mesmo sorteio do WeightedRandomSampler), peso da janela i (sujeito j, classe c) = n_(j,c)^−0,5 / Σ_(i'∈c) n_(j',c)^−0,5
    (a renormalização por classe torna o fator 1/N_classe redundante; cada classe soma 1); época = nº de janelas.
  - Augmentation (só treino), sobre a janela já normalizada do cache: ganho U(0,85; 1,15) e inversão p = 0,5.
  - Determinismo: sementes de torch/numpy/geradores, torch.use_deterministic_algorithms(True), 8 threads.
Saídas (recusa sobrescrever): weights/denso_c16-32-48_f<k>_s<semente>_<AAAAMMDD>.pt (+ sha256 no MANIFEST.sha256),
  results/fase1/denso_f<k>_s<semente>/{history.json, val_pred.npz, resumo.json}.
Uso: python src/train.py --val fold4 --seed 0 [--raiz DIR --smoke]
  --smoke: 2 épocas e 3000 janelas de treino, para testar o código (use com --raiz fora do repositório).
O teste (data/cache/*test*) nunca é lido por este script.
"""
import argparse
import hashlib
import json
import sys
import time
from datetime import date
from pathlib import Path

import numpy as np
import torch
from torch import nn

ROOT = Path(__file__).resolve().parent.parent
CACHE = ROOT / "data" / "cache"
FOLDS = ["fold0", "fold1", "fold2", "fold3", "fold4"]
CANAIS = (16, 32, 48)
THREADS = 8


# ---------------------------------------------------------------- modelo
class CNN(nn.Module):
    def __init__(self, c=CANAIS):
        super().__init__()
        c1, c2, c3 = c
        self.canais = tuple(int(x) for x in c)
        self.f = nn.Sequential(
            nn.Conv1d(1, c1, 11, padding=5, bias=False), nn.BatchNorm1d(c1), nn.ReLU(), nn.MaxPool1d(5),
            nn.Conv1d(c1, c2, 7, padding=3), nn.BatchNorm1d(c2), nn.ReLU(), nn.MaxPool1d(5),
            nn.Conv1d(c2, c3, 5, padding=2), nn.BatchNorm1d(c3), nn.ReLU(), nn.AvgPool1d(40),
            nn.Flatten(), nn.Dropout(0.4), nn.Linear(c3, 3))

    def forward(self, x):
        return self.f(x)


def custo(c):
    """Parâmetros e MACs por janela de 1000 amostras (analítico)."""
    c1, c2, c3 = c
    m = CNN(c)
    params = sum(p.numel() for p in m.parameters())
    macs = c1 * 1 * 11 * 1000 + c2 * c1 * 7 * 200 + c3 * c2 * 5 * 40 + 3 * c3
    return int(params), int(macs)


# ---------------------------------------------------------------- dados
def carrega(grupo, passo):
    if grupo == "test":
        sys.exit("este script não lê o teste")
    d = np.load(CACHE / f"windows_split_v2_{grupo}_p{passo}.npz")
    return {k: d[k] for k in ("X", "y", "subject", "db", "start")}


def junta(lst):
    return {k: np.concatenate([d[k] for d in lst]) for k in lst[0]}


def pesos_amostragem(y, subj):
    w = np.zeros(len(y), np.float64)
    for c in np.unique(y):
        m = y == c
        ss, inv, cnt = np.unique(subj[m], return_inverse=True, return_counts=True)
        wc = cnt[inv].astype(np.float64) ** -0.5
        w[m] = wc / wc.sum()
    return w


# ---------------------------------------------------------------- métricas (§6)
def metricas(logits, y, subj):
    """S, Se_FV (janela e macro‑sujeito), Sp_FV, PPV, F1 macro, acc balanceada, recalls, matriz 3×3, AUC FV×resto."""
    pred = logits.argmax(1)
    y = np.asarray(y); subj = np.asarray(subj)
    fv = y == 1
    nfv = (y == 0) | (y == 2)
    out = {"n": int(len(y)), "n_fv": int(fv.sum()), "n_naofv": int(nfv.sum())}
    out["se_fv_janela"] = float((pred[fv] == 1).mean()) if fv.any() else float("nan")
    por = {}
    for s in np.unique(subj[fv]):
        m = fv & (subj == s)
        por[str(s)] = float((pred[m] == 1).mean())
    out["se_fv_macro"] = float(np.mean(list(por.values()))) if por else float("nan")
    out["se_fv_por_sujeito"] = por
    out["sp_fv"] = float((pred[nfv] != 1).mean()) if nfv.any() else float("nan")
    out["ppv_fv"] = float((y[pred == 1] == 1).mean()) if (pred == 1).any() else float("nan")
    out["S"] = float(np.sqrt(out["se_fv_macro"] * out["sp_fv"])) if por and nfv.any() else float("nan")
    cm = np.zeros((3, 3), int)
    for a, b in zip(y, pred):
        if a < 3:
            cm[a, b] += 1
    out["matriz"] = cm.tolist()
    rec = [cm[c, c] / cm[c].sum() if cm[c].sum() else float("nan") for c in range(3)]
    prec = [cm[c, c] / cm[:, c].sum() if cm[:, c].sum() else 0.0 for c in range(3)]
    f1 = [2 * p * r / (p + r) if (p + r) > 0 and not np.isnan(r) else 0.0 for p, r in zip(prec, rec)]
    out["recall"] = [float(r) for r in rec]
    out["f1_macro"] = float(np.mean(f1))
    out["acc_balanceada"] = float(np.nanmean(rec))
    p1 = torch.softmax(torch.as_tensor(logits, dtype=torch.float64), 1)[:, 1].numpy()
    out["auc_fv"] = auc(p1, fv)
    return out


def auc(score, pos):
    pos = np.asarray(pos, bool)
    n1, n0 = pos.sum(), (~pos).sum()
    if n1 == 0 or n0 == 0:
        return float("nan")
    order = np.argsort(score, kind="mergesort")
    r = np.empty(len(score)); r[order] = np.arange(1, len(score) + 1)
    # empates: posto médio
    _, inv, cnt = np.unique(score, return_inverse=True, return_counts=True)
    soma = np.bincount(inv, weights=r); r = (soma / cnt)[inv]
    return float((r[pos].sum() - n1 * (n1 + 1) / 2) / (n1 * n0))


# ---------------------------------------------------------------- laço
def prever(model, X, bs=512):
    model.eval()
    out = []
    with torch.no_grad():
        for i in range(0, len(X), bs):
            out.append(model(torch.from_numpy(X[i:i + bs]).unsqueeze(1)).numpy())
    return np.concatenate(out) if out else np.zeros((0, 3), np.float32)


def avalia_conj(model, d, lossf):
    lg = prever(model, d["X"])
    loss = float(lossf(torch.from_numpy(lg), torch.from_numpy(d["y"].astype(np.int64))).item())
    return lg, loss


def semeia(seed):
    torch.manual_seed(seed)
    np.random.seed(seed)
    torch.use_deterministic_algorithms(True)
    torch.set_num_threads(THREADS)


def treina(model, tr, curva, val, seed, lr, max_ep, sched, log, smoke=False):
    """Laço comum ao denso e ao fine-tune. Devolve (melhor_state, history, melhor_época)."""
    g = torch.Generator().manual_seed(seed)
    X = torch.from_numpy(tr["X"]).unsqueeze(1)
    Y = torch.from_numpy(tr["y"].astype(np.int64))
    w = torch.from_numpy(pesos_amostragem(tr["y"], tr["subject"]))
    opt = torch.optim.AdamW(model.parameters(), lr=lr, weight_decay=1e-3)
    sch = torch.optim.lr_scheduler.ReduceLROnPlateau(opt, mode="max", factor=0.5, patience=4) if sched else None
    lossf = nn.CrossEntropyLoss()
    hist, best, best_s, best_ep, sem_melhora = [], None, -np.inf, 0, 0
    for ep in range(1, max_ep + 1):
        t0 = time.time()
        model.train()
        idx = torch.multinomial(w, len(w), replacement=True, generator=g)
        for i in range(0, len(idx), 64):
            b = idx[i:i + 64]
            xb = X[b] * (0.85 + 0.30 * torch.rand(len(b), 1, 1, generator=g))
            xb = xb * torch.where(torch.rand(len(b), 1, 1, generator=g) < 0.5, -1.0, 1.0)
            opt.zero_grad()
            lossf(model(xb), Y[b]).backward()
            opt.step()
        lg_c, l_c = avalia_conj(model, curva, lossf)
        lg_v, l_v = avalia_conj(model, val, lossf)
        mc, mv = metricas(lg_c, curva["y"], curva["subject"]), metricas(lg_v, val["y"], val["subject"])
        S = mv["S"]
        h = {"epoca": ep, "lr": opt.param_groups[0]["lr"], "loss_treino": l_c, "loss_val": l_v,
             "S_treino": mc["S"], "S_val": S, "se_macro_val": mv["se_fv_macro"], "sp_val": mv["sp_fv"],
             "acc_bal_treino": mc["acc_balanceada"], "acc_bal_val": mv["acc_balanceada"], "seg": round(time.time() - t0, 1)}
        hist.append(h)
        print(json.dumps(h), file=log, flush=True)
        if S > best_s:
            best_s, best_ep, sem_melhora = S, ep, 0
            best = {k: v.detach().clone() for k, v in model.state_dict().items()}
        else:
            sem_melhora += 1
        if sch is not None:
            sch.step(S)
        if sem_melhora >= 10:
            break
    return best, hist, best_ep


def grava_ckpt(raiz, nome, obj):
    p = raiz / "weights" / nome
    if p.exists():
        sys.exit(f"{p} já existe; não sobrescrevo.")
    p.parent.mkdir(parents=True, exist_ok=True)
    torch.save(obj, p)
    sha = hashlib.sha256(p.read_bytes()).hexdigest()
    with open(raiz / "MANIFEST.sha256", "a") as m:
        m.write(f"{sha}  {p.relative_to(raiz)}\n")
    return p, sha


def dados_rodada(val, smoke=False):
    outros = [f for f in FOLDS if f != val]
    tr = junta([carrega(f, 500) for f in outros])
    curva = junta([carrega(f, 1000) for f in outros])
    va = carrega(val, 1000)
    if smoke:
        r = np.random.default_rng(0)
        i = np.sort(r.choice(len(tr["y"]), 3000, replace=False))
        tr = {k: v[i] for k, v in tr.items()}
        j = np.sort(r.choice(len(curva["y"]), 1000, replace=False))
        curva = {k: v[j] for k, v in curva.items()}
    return tr, curva, va


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--val", required=True, choices=FOLDS)
    ap.add_argument("--seed", type=int, required=True)
    ap.add_argument("--raiz", default=str(ROOT))
    ap.add_argument("--smoke", action="store_true")
    a = ap.parse_args()
    raiz = Path(a.raiz)
    k = a.val[-1]
    run = f"denso_f{k}_s{a.seed}"
    rdir = raiz / "results" / "fase1" / run
    if (rdir / "resumo.json").exists():
        sys.exit(f"{rdir} já tem resumo.json; não sobrescrevo.")
    rdir.mkdir(parents=True, exist_ok=True)
    semeia(a.seed)
    tr, curva, va = dados_rodada(a.val, a.smoke)
    model = CNN()
    with open(rdir / "history.jsonl", "w") as log:
        best, hist, best_ep = treina(model, tr, curva, va, a.seed, 1e-3, 2 if a.smoke else 60, True, log, a.smoke)
    model.load_state_dict(best)
    lg = prever(model, va["X"])
    mv = metricas(lg, va["y"], va["subject"])
    nome = f"denso_c16-32-48_f{k}_s{a.seed}_{date.today():%Y%m%d}.pt"
    p, sha = grava_ckpt(raiz, nome, {"state_dict": best, "canais": CANAIS, "val": a.val, "seed": a.seed,
                                      "melhor_epoca": best_ep})
    np.savez(rdir / "val_pred.npz", logits=lg, y=va["y"], subject=va["subject"], db=va["db"], start=va["start"])
    params, macs = custo(CANAIS)
    json.dump(hist, open(rdir / "history.json", "w"), indent=1)
    res = {"run": run, "val": a.val, "seed": a.seed, "melhor_epoca": best_ep, "epocas": len(hist), "ckpt": str(p.relative_to(raiz)),
           "sha256": sha, "canais": CANAIS, "params": params, "macs": macs, "val_metricas": mv, "smoke": a.smoke,
           "val_pred_sha256": hashlib.sha256((rdir / "val_pred.npz").read_bytes()).hexdigest(),
           "n_treino": int(len(tr["y"])), "torch": torch.__version__, "threads": THREADS}
    json.dump(res, open(rdir / "resumo.json", "w"), indent=1, ensure_ascii=False)
    print(f"{run}: melhor época {best_ep}/{len(hist)}, S_val {mv['S']:.4f}")


if __name__ == "__main__":
    main()
