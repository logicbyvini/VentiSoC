"""Etapa 2 (sem treino): resume as janelas gravadas por --so_contar.

Entrada: results/contagens/janelas_*.csv (6 arquivos: 3 rótulos x 2 modos).
Saída:   results/contagens/resumo.txt (recusa sobrescrever).
Confere: (1) o modo original reproduz o suporte histórico (1762 e 829 janelas);
         (2) corrigido e original_filtrado têm o mesmo conjunto de janelas;
         (3) contagem por registro x origem e motivos de exclusão.
"""
import csv
import sys
from collections import Counter, defaultdict
from pathlib import Path

D = Path(__file__).resolve().parent.parent / "results" / "contagens"
OUT = D / "resumo.txt"
MODOS = {"strict": "janelas_train_strict_{}.csv", "leakage": "janelas_model_replicated_leakage_{}.csv"}
ROT = ("original", "original_filtrado", "corrigido")
HIST = {"strict": [202, 1040, 520], "leakage": [101, 520, 208]}  # metrics_report_paper/leakage.txt


def ler(modo, rot):
    with open(D / MODOS[modo].format(rot)) as f:
        return list(csv.DictReader(f))


def main():
    if OUT.exists():
        sys.exit(f"[ERRO] {OUT} já existe")
    L, ok = [], True
    for modo in MODOS:
        L.append(f"== modo {modo}")
        dados = {r: ler(modo, r) for r in ROT}
        for r in ROT:
            m = [x for x in dados[r] if x["classe"] != ""]
            for conj in ("treino", "teste"):
                c = Counter(int(x["classe"]) for x in m if x["conjunto"] == conj)
                L.append(f"  {r:18s} {conj:6s} classe0={c[0]:5d} classe1={c[1]:5d} classe2={c[2]:5d} total={sum(c.values()):5d}")
        teste_orig = Counter(int(x["classe"]) for x in dados["original"] if x["conjunto"] == "teste")
        rep = [teste_orig[k] for k in range(3)] == HIST[modo]
        ok &= rep
        L.append(f"  [conf 1] original/teste = {[teste_orig[k] for k in range(3)]} x histórico {HIST[modo]}: {'OK' if rep else 'FALHA'}")
        key = lambda x: (x["base"], x["registro"], x["inicio"])
        fil = {key(x): (x["classe"], x["conjunto"]) for x in dados["original_filtrado"] if x["classe"] != ""}
        cor = {key(x): (x["classe"], x["conjunto"]) for x in dados["corrigido"] if x["classe"] != ""}
        mesmo_conj = fil.keys() == cor.keys()
        dif_rot = sum(1 for k in cor if fil.get(k, (None,))[0] != cor[k][0])
        mesmo_split = all(fil[k][1] == cor[k][1] for k in cor) if mesmo_conj else False
        ok &= mesmo_conj
        L.append(f"  [conf 2] filtrado x corrigido: mesmas janelas={mesmo_conj}, mesmo conjunto treino/teste={mesmo_split}, "
                 f"janelas com rótulo diferente={dif_rot}")
        L.append("  [conf 3] por registro (grade original, após normalização) -> origem/motivo no rótulo corrigido")
        por = defaultdict(Counter)
        for x in dados["corrigido"]:
            por[(x["conjunto"], x["base"], x["registro"])][x["origem"]] += 1
        for (conj, base, rec), c in sorted(por.items()):
            L.append(f"    {conj:6s} {base:5s} {rec:4s} grade={sum(c.values()):5d}  " +
                     "  ".join(f"{k}={v}" for k, v in sorted(c.items())))
        c0 = Counter((x["conjunto"], x["registro"], x["origem"]) for x in dados["corrigido"]
                     if x["classe"] == "0")
        L.append("  [conf 3b] classe 0 por conjunto, registro e origem: " +
                 ", ".join(f"{a}/{b}/{c}={n}" for (a, b, c), n in sorted(c0.items())))
        mov = Counter((x["rotulo_original"], x["classe"] or "-") for x in dados["corrigido"])
        L.append("  [conf 4] rótulo original -> corrigido ('-' = excluída): " +
                 ", ".join(f"{a}->{b}: {n}" for (a, b), n in sorted(mov.items())))
    L.append(f"RESULTADO: {'OK' if ok else 'FALHA'}")
    txt = "\n".join(L) + "\n"
    OUT.write_text(txt)
    print(txt)
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
