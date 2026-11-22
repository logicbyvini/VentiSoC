#!/usr/bin/env python3
"""C3 independente do item 15 (FV, target_hw_v2): classe e guarda de janelas sorteadas, direto do .atr.

Não importa nada de ml/vf/target_hw_v2/src/ (em particular, não usa segmentos()/posicoes()): reimplementa
a leitura das anotações só com wfdb, a partir das regras do PROTOCOLO §3, §12.1 e §12.3.
  - Sorteio: 10 janelas por rótulo (0, 1, 2), semente 20261122, só nas dobras (fold0..fold4, passos 500 e
    1000); o teste não é lido. Do cache, só os metadados (db, record, start, y); X não é carregado.
  - Para cada janela [s, s+1000): s >= 2500, s + 1000 <= comprimento a 250 Hz, e a classe (FV / VT / não-FV /
    excluído) é a esperada em todo o intervalo [s − 500, s + 1500) (cortado em [0, comprimento)). Ou seja,
    nenhuma mudança para outra classe a menos de 2 s da janela. Rótulo 0 e 2 → não-FV; 1 → FV.
  - Controle negativo: 10 janelas montadas sobre fronteiras de classe sorteadas (s = fronteira − 400,
    dentro da guarda) devem FALHAR.
Saída: doc/ml_spec/evidencias/target_hw_v2_c3_independente.txt. Sai com 1 se algo não bater.
"""
import json
import math
import sys
from pathlib import Path

import numpy as np
import wfdb

REPO = Path(__file__).resolve().parents[3]
V2 = REPO / "ml" / "vf" / "target_hw_v2"
RAW = V2 / "data" / "raw"
OUT = REPO / "doc" / "ml_spec" / "evidencias" / "target_hw_v2_c3_independente.txt"
SEED = 20261122
FOLDS = ["fold0", "fold1", "fold2", "fold3", "fold4"]
VF_LAB = {"(VF", "(VFIB", "(VFL"}
EXC_LAB = {"(NOISE", "(ASYS"}


def mudancas(db, rec):
    """[(t, classe)] a 250 Hz, a partir de t = 0 ('excl' antes da 1ª anotação), e o comprimento a 250 Hz."""
    path = str(RAW / db / rec)
    h = wfdb.rdheader(path)
    a = wfdb.rdann(path, "atr")
    k = 250 / h.fs
    L = h.sig_len if h.fs == 250 else math.ceil(h.sig_len * 250 / h.fs)
    ch = [(0, "excl")]
    if db == "cudb":
        for t, sym in zip(a.sample, a.symbol):
            if sym == "[":
                ch.append((int(t), "FV"))
            elif sym == "]":
                ch.append((int(t), "excl"))
    else:
        aux = a.aux_note or [""] * len(a.sample)
        for t, n in zip(a.sample, aux):
            n = (n or "").strip("\x00").strip()
            if n.startswith("("):
                c = "FV" if n in VF_LAB else "VT" if n == "(VT" else "excl" if n in EXC_LAB else "naoFV"
                ch.append((int(round(int(t) * k)), c))
    ch.sort(key=lambda x: x[0])
    return ch, L


def classes_em(ch, lo, hi):
    """Conjunto das classes vigentes em [lo, hi)."""
    vig = [c for t, c in ch if t <= lo][-1]
    return {vig} | {c for t, c in ch if lo < t < hi}


def confere(ch, L, s, esperado):
    lo, hi = max(0, s - 500), min(L, s + 1500)
    cl = classes_em(ch, lo, hi)
    return s >= 2500 and s + 1000 <= L and cl == {esperado}, cl


def main():
    split = json.load(open(V2 / "data" / "split_v2.json"))
    grupo_de = {s: f["name"] for f in split["folds"] for s in f["subjects"]}
    meta = []
    for g in FOLDS:
        for p in (500, 1000):
            d = np.load(V2 / "data" / "cache" / f"windows_split_v2_{g}_p{p}.npz")
            for db, rec, subj, s, y in zip(d["db"], d["record"], d["subject"], d["start"], d["y"]):
                meta.append((g, p, str(db), str(rec), str(subj), int(s), int(y)))
    rng = np.random.default_rng(SEED)
    linhas, falhas = [], 0
    linhas.append("Conferência C3 independente (item 15), gerada por doc/ml_spec/scripts/confere_c3_independente_v2.py")
    linhas.append(f"semente {SEED}; 10 janelas por rótulo nas dobras; teste não lido; X não carregado\n")
    linhas.append(f"{'grupo':6s} {'passo':>5s} {'registro':12s} {'sujeito':16s} {'início':>7s} {'y':>2s}  classes em [s−500, s+1500)  resultado")
    cache_ch = {}
    for y in (0, 1, 2):
        idx = [i for i, m in enumerate(meta) if m[6] == y]
        for i in sorted(rng.choice(idx, size=10, replace=False).tolist()):
            g, p, db, rec, subj, s, yy = meta[i]
            ch, L = cache_ch.setdefault((db, rec), mudancas(db, rec))
            ok, cl = confere(ch, L, s, "FV" if yy == 1 else "naoFV")
            ok = ok and grupo_de.get(subj) == g
            falhas += not ok
            linhas.append(f"{g:6s} {p:5d} {db + '/' + rec:12s} {subj:16s} {s:7d} {yy:2d}  {','.join(sorted(cl)):26s} {'OK' if ok else 'FALHA'}")
    linhas.append("\nControle negativo (s = fronteira de classe − 400; deve FALHAR):")
    regs = sorted({(m[2], m[3]) for m in meta})
    neg_ok = 0
    tent = 0
    while tent < 10:
        db, rec = regs[int(rng.integers(len(regs)))]
        ch, L = cache_ch.setdefault((db, rec), mudancas(db, rec))
        fr = [(t, c0, c1) for (t0, c0), (t, c1) in zip(ch, ch[1:]) if c1 != c0 and c0 != "excl" and t > 3000 and t + 1000 < L]
        if not fr:
            continue
        t, c0, c1 = fr[int(rng.integers(len(fr)))]
        s = t - 400
        ok, cl = confere(ch, L, s, c0)
        tent += 1
        neg_ok += not ok
        linhas.append(f"{db + '/' + rec:12s} fronteira {t:7d} ({c0}→{c1}) s={s:7d} classes {','.join(sorted(cl)):20s} {'FALHOU (esperado)' if not ok else 'PASSOU (erro do conferidor)'}")
    falhas += tent - neg_ok
    linhas.append(f"\nresultado: {'OK' if falhas == 0 else f'FALHA ({falhas})'} — 30 janelas conferidas, controle negativo {neg_ok}/{tent} falhou como esperado")
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text("\n".join(linhas) + "\n", encoding="utf-8")
    print("\n".join(linhas))
    sys.exit(1 if falhas else 0)


if __name__ == "__main__":
    main()
