"""ANÁLISE POST-HOC (fora do PROTOCOLO.md; pedida pelo autor depois dos resultados).

IC de Wilson 95 % do recall VT/VF (classe 0) em cada configuração (2 rótulos x 2 modos) e IC aproximado da
inflação do recall (leakage - strict) pelo método híbrido de Newcombe (1998, método 10), que combina os dois
intervalos de Wilson.

- p = média do recall nas 5 sementes; n = janelas de classe 0 no teste (as sementes usam o mesmo teste, então
  não multiplicam n). O IC cobre a variação amostral das janelas, não a variação entre sementes (σ já está acima).
- Newcombe supõe amostras independentes. Aqui é uma aproximação: os testes de strict e de leakage são conjuntos
  diferentes de janelas, mas vêm em parte dos mesmos registros (cu05, cu06).
- Janelas de um mesmo registro não são independentes (sobreposição e paciente comum); n efetivo < n, então os
  intervalos são otimistas.

Acrescenta um bloco ao final de results/avaliacao_corrigido.txt sem alterar o que já está lá (confere o prefixo).
"""
import json
import math
import sys
from pathlib import Path

import numpy as np

B = Path(__file__).resolve().parent.parent / "results"
DIRS = {"strict": B / "train", "leakage": B / "model_replicated_leakage"}
ALVO = B / "avaliacao_corrigido.txt"
MARCA = "== ANÁLISE POST-HOC (fora do protocolo)"
Z = 1.959963984540054


def wilson(p, n):
    c = p + Z * Z / (2 * n)
    h = Z * math.sqrt(p * (1 - p) / n + Z * Z / (4 * n * n))
    d = 1 + Z * Z / n
    return (c - h) / d, (c + h) / d


def main():
    antes = ALVO.read_bytes()
    if MARCA.encode() in antes:
        sys.exit("[ERRO] bloco post-hoc já existe; nada alterado")
    est = {}
    for rot in ("original", "corrigido"):
        for modo, d in DIRS.items():
            res = [json.load(open(d / rot / f"s{s}" / "resultado.json")) for s in range(5)]
            n = res[0]["suporte"][0]
            assert all(r["suporte"][0] == n for r in res)
            p = float(np.mean([r["recall"][0] for r in res]))
            est[(rot, modo)] = (p, n, *wilson(p, n))
    L = ["", MARCA, "   IC 95 % de Wilson do recall VT/VF (p = média das 5 sementes; n = janelas de classe 0 no teste)."
         "   Supõe janelas independentes: intervalos otimistas. Ver docstring de src/posthoc_ic.py."]
    for (rot, modo), (p, n, lo, hi) in est.items():
        L.append(f"  recall_0 {rot:9s} {modo:7s} p={p:.4f} n={n:3d}  IC95 [{lo:.4f}; {hi:.4f}]")
    L.append("   Inflação do recall VT/VF (leakage − strict), IC 95 % aproximado de Newcombe (método 10, híbrido de"
             " Wilson; supõe independência).")
    for rot in ("original", "corrigido"):
        p1, n1, l1, u1 = est[(rot, "leakage")]
        p2, n2, l2, u2 = est[(rot, "strict")]
        dlt = p1 - p2
        lo = dlt - math.sqrt((p1 - l1) ** 2 + (u2 - p2) ** 2)
        hi = dlt + math.sqrt((u1 - p1) ** 2 + (p2 - l2) ** 2)
        L.append(f"  inflação recall_0 {rot:9s} {dlt:+.4f}  IC95 [{lo:+.4f}; {hi:+.4f}]  "
                 f"({'contém' if lo <= 0 <= hi else 'não contém'} zero)")
    novo = antes + ("\n".join(L) + "\n").encode()
    ALVO.write_bytes(novo)
    assert ALVO.read_bytes()[:len(antes)] == antes
    print("\n".join(L))


if __name__ == "__main__":
    main()
