#!/usr/bin/env python3
"""Cronômetro da E6 do item 15 (FV, target_hw_v2): aplica a regra da poda do PROTOCOLO.md §12.1.

Estimador (fixado no PROTOCOLO antes da medição):
  T105 = 105 × 20 épocas × (t_treino + t_aval)
  t_treino = 1 época de treino do modelo DENSO (§7) em tensores SINTÉTICOS do tamanho da maior partição
             de treino (passo 500), batch 64, AdamW, WeightedRandomSampler, threads padrão do torch;
  t_aval   = 1 passagem eval no treino com passo 1000 + 1 na maior validação com passo 1000.
  Regra: T105 <= 10 h → 105 fine-tunes; senão 35 (semente 0).
Nenhum dado real entra no modelo: os tamanhos vêm de ml/vf/target_hw_v2/results/contagens_v2.json.
Saída: doc/ml_spec/dados/cronometro_target_hw_v2.txt
"""
import json
import platform
import time
from pathlib import Path

import torch
from torch import nn

REPO = Path(__file__).resolve().parents[3]
COUNTS = REPO / "ml" / "vf" / "target_hw_v2" / "results" / "contagens_v2.json"
OUT = REPO / "doc" / "ml_spec" / "dados" / "cronometro_target_hw_v2.txt"
FOLDS = ["fold0", "fold1", "fold2", "fold3", "fold4"]


def modelo():
    return nn.Sequential(
        nn.Conv1d(1, 16, 11, padding=5, bias=False), nn.BatchNorm1d(16), nn.ReLU(), nn.MaxPool1d(5),
        nn.Conv1d(16, 32, 7, padding=3), nn.BatchNorm1d(32), nn.ReLU(), nn.MaxPool1d(5),
        nn.Conv1d(32, 48, 5, padding=2), nn.BatchNorm1d(48), nn.ReLU(), nn.AvgPool1d(40),
        nn.Flatten(), nn.Dropout(0.4), nn.Linear(48, 3))


def avalia(m, n, g):
    m.eval()
    with torch.no_grad():
        for i in range(0, n, 256):
            b = min(256, n - i)
            m(torch.randn(b, 1, 1000, generator=g))


def main():
    c = json.load(open(COUNTS))
    n_tr500 = {v: sum(c[f"{f}_p500"]["n"] for f in FOLDS if f != v) for v in FOLDS}
    n_tr1000 = {v: sum(c[f"{f}_p1000"]["n"] for f in FOLDS if f != v) for v in FOLDS}
    v_max = max(FOLDS, key=lambda v: n_tr500[v])
    N, N_tr1000, N_val = n_tr500[v_max], max(n_tr1000.values()), max(c[f"{f}_p1000"]["n"] for f in FOLDS)
    torch.manual_seed(0)
    g = torch.Generator().manual_seed(0)
    X = torch.randn(N, 1, 1000, generator=g)
    y = torch.randint(0, 3, (N,), generator=g)
    w = torch.rand(N, generator=g) + 0.1
    sampler = torch.utils.data.WeightedRandomSampler(w, num_samples=N, replacement=True, generator=g)
    loader = torch.utils.data.DataLoader(torch.utils.data.TensorDataset(X, y), batch_size=64, sampler=sampler)
    m = modelo()
    opt = torch.optim.AdamW(m.parameters(), lr=1e-3, weight_decay=1e-3)
    loss = nn.CrossEntropyLoss()
    tempos = []
    for ep in range(2):
        m.train()
        t0 = time.perf_counter()
        for xb, yb in loader:
            opt.zero_grad()
            loss(m(xb), yb).backward()
            opt.step()
        t1 = time.perf_counter()
        avalia(m, N_tr1000, g)
        avalia(m, N_val, g)
        t2 = time.perf_counter()
        tempos.append((t1 - t0, t2 - t1))
    t_tr, t_av = tempos[0]  # a regra usa a 1ª época (inclui aquecimento: conservador)
    T105 = 105 * 20 * (t_tr + t_av)
    T35 = 35 * 20 * (t_tr + t_av)
    decisao = "105" if T105 <= 10 * 3600 else "35"
    txt = [
        "Cronômetro da E6 (item 15), gerado por doc/ml_spec/scripts/cronometro_target_hw_v2.py",
        f"ambiente: torch {torch.__version__}, threads {torch.get_num_threads()}, {platform.processor() or platform.machine()}, "
        f"{time.strftime('%Y-%m-%dT%H:%M:%S%z')}",
        f"tamanhos (de contagens_v2.json): maior treino p500 = {N} (val={v_max}); maior treino p1000 = {N_tr1000}; "
        f"maior validação p1000 = {N_val}",
        f"parâmetros do denso: {sum(p.numel() for p in m.parameters())}",
        f"época 1: t_treino = {tempos[0][0]:.1f} s, t_aval = {tempos[0][1]:.1f} s",
        f"época 2 (só informativa): t_treino = {tempos[1][0]:.1f} s, t_aval = {tempos[1][1]:.1f} s",
        f"T105 = 105 × 20 × ({t_tr:.1f} + {t_av:.1f}) s = {T105 / 3600:.2f} h  (limite 10 h)",
        f"T35  = 35 × 20 × ({t_tr:.1f} + {t_av:.1f}) s = {T35 / 3600:.2f} h  (informativo)",
        f"denso, informativo: 15 rodadas × 60 épocas = {15 * 60 * (t_tr + t_av) / 3600:.2f} h (máximo, sem early stopping)",
        f"decisão pela regra do PROTOCOLO §12.1: rodar {decisao} fine-tunes",
    ]
    OUT.write_text("\n".join(txt) + "\n", encoding="utf-8")
    print("\n".join(txt))


if __name__ == "__main__":
    main()
