#!/usr/bin/env python3
"""Somente leitura. Reconstrói as contagens de parâmetros da Tab. II de Phukan et al. (IEEE TIM 74, 4512311, 2025)
e compara com a réplica local (baseline / baseline_leakage, 54 115 parâmetros, ver fv_parametros_macs.txt).

O artigo (p. 4–5) descreve: entrada de 1 250 amostras (5 s a 250 Hz), CLs convoluções com 8/16/32/64/128 filtros
de núcleo 3x1 ou 4x1, max pooling "de tamanho 3" após cada convolução, flatten, DLs camadas densas e saída de 3
neurônios. Só a rede de 3 camadas tem as larguras densas declaradas (32, 16 e 8, Fig. 2). Na Tab. II, CLs = DLs.

Hipótese testada aqui: padding "same", cada pooling reduz o comprimento à metade com arredondamento para cima
(ceil(L/2)), e as camadas densas são as últimas DLs larguras de 128/64/32/16/8. A hipótese reproduz exatamente as
seis contagens da Tab. II. Com pooling 3 (como o texto diz) e as mesmas densas, nenhuma contagem fecha.
A réplica local usa pooling 3 (flatten 5 x 128 = 640) e só 3 densas (32/16/8).

Uso: python3 -I -B doc/ml_spec/scripts/fv_phukan_contagem.py   (sem dependências)
Saída: doc/ml_spec/dados/fv_phukan_contagem.txt
"""
import math
from pathlib import Path

R = Path(__file__).resolve().parents[3]
SAIDA = R / "doc/ml_spec/dados/fv_phukan_contagem.txt"
N = 1250
FILTROS = [8, 16, 32, 64, 128]
DENSAS = [128, 64, 32, 16, 8]
TAB_II = {  # (camadas, núcleo): parâmetros impressos na Tab. II do artigo
    (3, 3): 163491, (3, 4): 164139, (4, 3): 334627, (4, 4): 337323, (5, 3): 699427, (5, 4): 710315}


def conta(ncl, k, densas, reduz):
    """Parâmetros (pesos + vieses), comprimento final e tamanho do flatten."""
    p, cin, L, det = 0, 1, N, []
    for c in FILTROS[:ncl]:
        n = k * cin * c + c
        det.append((f"conv {cin}->{c} k{k}", n))
        p += n
        cin, L = c, reduz(L)
    F = L * cin
    prev = F
    for d in densas + [3]:
        n = prev * d + d
        det.append((f"densa {prev}->{d}", n))
        p += n
        prev = d
    return p, L, F, det


def main():
    out = ["Contagem de parâmetros da Tab. II de Phukan et al. 2025 (FV), gerado por doc/ml_spec/scripts/fv_phukan_contagem.py",
           "hipótese: padding same, pooling reduz L a ceil(L/2), densas = últimas DLs de 128/64/32/16/8, saída 3", ""]
    ok = 0
    for (ncl, k), ref in TAB_II.items():
        p, L, F, _ = conta(ncl, k, DENSAS[-ncl:], lambda L: math.ceil(L / 2))
        p3, _, F3, _ = conta(ncl, k, DENSAS[-ncl:], lambda L: L // 3)
        ok += p == ref
        out.append(f"  {ncl} camadas, núcleo {k}x1: artigo {ref:>7}  hipótese {p:>7} ({'igual' if p == ref else 'DIFERE'}), "
                   f"flatten {F}  |  com pooling 3: {p3:>7}, flatten {F3}")
    out.append(f"  {ok}/6 contagens da Tab. II reproduzidas pela hipótese")
    p, L, F, det = conta(5, 3, DENSAS, lambda L: math.ceil(L / 2))
    r, Lr, Fr, detr = conta(5, 3, [32, 16, 8], lambda L: L // 3)
    out += ["", f"5 camadas, 3x1, hipótese do artigo: {p} parâmetros, flatten {L} x 128 = {F}"]
    out += [f"    {n:<22} {v:>7}" for n, v in det]
    out += [f"réplica local (pooling 3, densas 32/16/8): {r} parâmetros, flatten {Lr} x 128 = {Fr}"]
    out += [f"    {n:<22} {v:>7}" for n, v in detr]
    conv = sum(v for n, v in det if n.startswith("conv"))
    out += ["", f"convoluções: {conv} nos dois (iguais)",
            f"densas: artigo {p - conv}, réplica {r - conv}; só a 1a densa do artigo ({F}->128) tem {det[5][1]}",
            f"razão artigo / réplica: {p / r:.1f}"]
    SAIDA.write_text("\n".join(out) + "\n", encoding="utf-8")
    print("\n".join(out))
    return 0 if ok == 6 and r == 54115 else 1


if __name__ == "__main__":
    raise SystemExit(main())
