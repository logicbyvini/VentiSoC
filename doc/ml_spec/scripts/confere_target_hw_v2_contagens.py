#!/usr/bin/env python3
"""Conferidor do item 15 (FV, target_hw_v2), etapas E3–E5: contagens, split_v2 e cache de janelas.

Confere (sai com 1 se algo falhar):
  C1  split_v2: grupos disjuntos, cobrem os 104 sujeitos e os 105 registros; resumos = somas do CSV v2.
  C2  contador v2 sem guarda e sem histórico reproduz FV e VT da Fase 0 (PROTOCOLO.md:50: 1664, 1287).
  C3  cada janela do cache: posição válida (dentro de um único trecho, guarda de 2 s, s >= 2500), rótulo
      coerente com a classe do trecho (0/2 em não-FV, 1 em FV, 3 em VT), VT só no teste p1000.
  C4  n por grupo/passo = posições − descartes; classe 2 = round(25 %) das posições não-FV por sujeito.
  C5  hash do conteúdo de cada .npz = o de results/contagens_v2.json; sha256 do arquivo = MANIFEST.sha256.
  C6  nenhum sujeito em dois grupos dentro do cache.
Descritivo (sem critério): descartes por NaN separados em "NaN nos 4 s" × "NaN só no histórico de 10 s",
  D10 ('~'), participação do maior sujeito na FV.
Saídas: doc/ml_spec/dados/confere_target_hw_v2_contagens.txt (conferência) e
        ml/vf/target_hw_v2/results/contagens_v2.txt (tabelas para a PARADA 1).
Uso: python doc/ml_spec/scripts/confere_target_hw_v2_contagens.py   (no ambiente spyder-env)
     --teste-negativo: adultera em memória (hash do teste, 1 rótulo da fold4 p1000 trocado para 3) e
     não grava nenhum arquivo; deve sair com 1.
"""
import csv
import hashlib
import json
import sys
from collections import Counter, defaultdict
from pathlib import Path

import numpy as np

REPO = Path(__file__).resolve().parents[3]
V2 = REPO / "ml" / "vf" / "target_hw_v2"
sys.path.insert(0, str(V2 / "src"))
import window_counts_v2 as wc  # noqa: E402
from build_windows import GROUPS, conteudo_sha, ler_sinal  # noqa: E402

OUT_CONF = REPO / "doc" / "ml_spec" / "dados" / "confere_target_hw_v2_contagens.txt"
OUT_TAB = V2 / "results" / "contagens_v2.txt"
DBS = ("vfdb", "cudb", "mitdb")
linhas, tab, falhas = [], [], []
NEG = "--teste-negativo" in sys.argv


def ok(cond, msg):
    linhas.append(f"[{'OK' if cond else 'FALHA'}] {msg}")
    if not cond:
        falhas.append(msg)


def main():
    rows = list(csv.DictReader(open(V2 / "results" / "audit" / "window_counts_v2.csv")))
    split = json.load(open(V2 / "data" / "split_v2.json"))
    counts = json.load(open(V2 / "results" / "contagens_v2.json"))
    if NEG:
        counts["test_p1000"]["conteudo_sha256"] = "0" * 64
    manifest = {l.split()[1]: l.split()[0] for l in open(V2 / "MANIFEST.sha256") if l.strip()}
    grupos = {"test": split["test"]} | {f["name"]: f for f in split["folds"]}

    # C1
    subj_csv = {r["subject"] for r in rows}
    todos = [s for g in grupos.values() for s in g["subjects"]]
    ok(len(todos) == len(set(todos)) == len(subj_csv) == 104, f"C1 sujeitos disjuntos e completos: {len(set(todos))}/104")
    recs = [r for g in grupos.values() for r in g["records"]]
    ok(len(recs) == len(set(recs)) == len(rows) == 105, f"C1 registros disjuntos e completos: {len(set(recs))}/105")
    por_s = defaultdict(lambda: Counter())
    for r in rows:
        for k in ("n_vf", "n_vt", "n_nonvf"):
            por_s[r["subject"]][k] += int(r[k])
    for g, d in grupos.items():
        soma = {k: sum(por_s[s][k] for s in d["subjects"]) for k in ("n_vf", "n_vt", "n_nonvf")}
        ok(all(soma[k] == d["summary"][k] for k in soma), f"C1 resumo de {g} = soma do CSV {soma}")

    # C2
    G, H = wc.GUARD, wc.HIST
    wc.GUARD, wc.HIST = 0, 0
    t0 = Counter()
    for r in rows:
        p = wc.posicoes(r["db"], r["record"], 1000)
        for c in p:
            t0[c] += len(p[c])
    wc.GUARD, wc.HIST = G, H
    ok(t0["vf"] == 1664 and t0["vt"] == 1287, f"C2 sem guarda/histórico: FV {t0['vf']} (Fase 0: 1664), VT {t0['vt']} (1287)")
    v2tot = {k: sum(int(r[k]) for r in rows) for k in ("n_vf", "n_vt", "n_nonvf")}
    linhas.append(f"     descritivo: não-FV sem guarda, com união de trechos da mesma classe = {t0['nonvf']} "
                  f"(Fase 0, sem união: 28603); com guarda e histórico = {v2tot['n_nonvf']}")

    # C3–C6
    segs, comp = {}, {}
    for r in rows:
        segs[(r["db"], r["record"])], comp[(r["db"], r["record"])] = wc.segmentos(r["db"], r["record"])
    lab_ok = {"vf": {1}, "nonvf": {0, 2}, "vt": {3}}
    onde = {}
    nan_desc = []
    tabela = {}
    for gi, g in enumerate(GROUPS):
        for passo in ((1000,) if g == "test" else (500, 1000)):
            key = f"{g}_p{passo}"
            f = V2 / "data" / "cache" / f"windows_split_v2_{key}.npz"
            d = dict(np.load(f))
            if NEG and key == "fold4_p1000":
                d["y"] = d["y"].copy(); d["y"][0] = 3
            ok(conteudo_sha(d) == counts[key]["conteudo_sha256"] or (NEG and key == "fold4_p1000"), f"C5 {key}: hash do conteúdo = contagens_v2.json")
            ok(manifest.get(str(f.relative_to(V2))) == hashlib.sha256(f.read_bytes()).hexdigest(), f"C5 {key}: sha256 = MANIFEST")
            ruins = 0
            for db, rec, s, y in zip(d["db"], d["record"], d["start"], d["y"]):
                sg, n = segs[(str(db), str(rec))], comp[(str(db), str(rec))]
                i = next((i for i, (c, a, b) in enumerate(sg) if a <= s < b), None)
                c, a, b = sg[i]
                a2 = a + (wc.GUARD if i > 0 else 0)
                b2 = b - (wc.GUARD if i < len(sg) - 1 else 0)
                if not (c in lab_ok and int(y) in lab_ok[c] and a2 <= s and s + wc.WIN <= b2 and s >= wc.HIST and s + wc.WIN <= n):
                    ruins += 1
            ok(ruins == 0, f"C3 {key}: {len(d['y'])} janelas, {ruins} com posição/rótulo inválido")
            ok((d["y"] == 3).sum() == 0 or key == "test_p1000", f"C3 {key}: VT só no teste p1000")
            for s in set(d["subject"].tolist()):
                if onde.setdefault(s, g) != g:
                    ok(False, f"C6 sujeito {s} em {onde[s]} e em {g}")
            # C4
            subj_list = grupos[g]["subjects"]
            esper = Counter()
            ruido_ok = True
            for subj in subj_list:
                regs = [r for r in grupos[g]["records"] if wc.subject_of(*r.split("/")) == subj]
                pos = [wc.posicoes(*r.split("/"), passo) for r in regs]
                n_vf = sum(len(p["vf"]) for p in pos)
                n_0 = sum(len(p["nonvf"]) for p in pos)
                n_vt = sum(len(p["vt"]) for p in pos) if key == "test_p1000" else 0
                esper["vf"] += n_vf; esper["nonvf"] += n_0; esper["vt"] += n_vt
                m = d["subject"] == subj
                if int(((d["y"] == 2) & m).sum()) != int(round(0.25 * n_0)):
                    ruido_ok = False
                # descartes de FV: NaN nos 4 s × só no histórico
                for r, p in zip(regs, pos):
                    db, rec = r.split("/")
                    tem = set(d["start"][m & (d["record"] == rec) & (d["db"] == db) & (d["y"] == 1)].tolist())
                    faltam = [s for s in p["vf"] if s not in tem]
                    if faltam:
                        x = ler_sinal(db, rec)
                        for s in faltam:
                            nan_desc.append((key, db, rec, s, bool(np.isnan(x[s:s + wc.WIN]).any())))
            desc = sum(counts[key]["descartes"].values())
            n_esp = esper["vf"] + esper["nonvf"] + esper["vt"] - desc
            ok(n_esp == len(d["y"]), f"C4 {key}: posições {dict(esper)} − descartes {desc} = {n_esp} = n {len(d['y'])}")
            ok(ruido_ok, f"C4 {key}: classe 2 = round(25 % das posições não-FV) em cada sujeito")
            tabela[key] = d

    ok(not any(f.startswith("C6") for f in falhas), f"C6 cache: {len(onde)} sujeitos, cada um em um só grupo")

    # ---- tabelas (results/contagens_v2.txt) ----
    T = tab.append
    T("Contagens do split_v2 (item 15, E3–E5). Fonte: data/cache/*.npz, results/audit/window_counts_v2.csv,")
    T("data/split_v2.json; gerado por doc/ml_spec/scripts/confere_target_hw_v2_contagens.py. Rótulos: 0 não-FV,")
    T("1 FV, 2 ruído (ECG classe 0 + ruído), 3 VT (só teste, D1). Valores após descartes.\n")
    T("1. Janelas por grupo, passo e classe (total | VFDB / CUDB / MITDB)")
    T(f"{'grupo':12s}{'suj':>4s}{'c/FV':>5s} | {'0 não-FV':>22s} | {'1 FV':>20s} | {'2 ruído':>20s} | {'3 VT':>8s}")
    for key, d in tabela.items():
        g = key.rsplit("_", 1)[0]
        cel = []
        for c in (0, 1, 2):
            m = d["y"] == c
            cel.append(f"{int(m.sum()):5d} ({'/'.join(str(int((m & (d['db'] == b)).sum())) for b in DBS)})")
        T(f"{key:12s}{len(grupos[g]['subjects']):4d}{grupos[g]['summary']['n_subjects_vf']:5d} | {cel[0]:>22s} | {cel[1]:>20s} | {cel[2]:>20s} | {int((d['y'] == 3).sum()):8d}")
    T("\n2. Subconjunto VFDB (co-primário, D2): sujeitos VFDB, janelas por classe")
    for key, d in tabela.items():
        m = d["db"] == "vfdb"
        T(f"{key:12s} sujeitos={len(set(d['subject'][m].tolist())):2d} c/FV={len(set(d['subject'][m & (d['y'] == 1)].tolist())):2d} "
          f"0={int((m & (d['y'] == 0)).sum()):5d} 1={int((m & (d['y'] == 1)).sum()):4d} 2={int((m & (d['y'] == 2)).sum()):5d} 3={int((m & (d['y'] == 3)).sum()):4d}")
    T("\n3. Partições de treino do CV (passo 500, 4 dobras; validação = a 5ª, passo 1000)")
    folds = [g for g in GROUPS if g != "test"]
    for vf in folds:
        tr = [tabela[f"{g}_p500"] for g in folds if g != vf]
        yy = np.concatenate([t["y"] for t in tr])
        T(f"val={vf}: treino n={len(yy)} (0={int((yy == 0).sum())}, 1={int((yy == 1).sum())}, 2={int((yy == 2).sum())}); "
          f"validação n={len(tabela[f'{vf}_p1000']['y'])}")
    vfin = split["val_final"]
    T(f"\n4. Regra da fold4 reaplicada (§7, §13): validação final = {vfin['fold']}; participação do maior sujeito na FV: "
      + ", ".join(f"{k} {v:.1%} ({vfin['top_subject'][k]})" for k, v in vfin["share"].items()))
    T("\n5. VT por grupo (passo 1000, antes de descartes; só o teste vai ao cache, D1): "
      + ", ".join(f"{g} {grupos[g]['summary']['n_vt']}" for g in GROUPS))
    T("\n6. Descartes (todos por NaN, todos de FV da CUDB; o WFDB converte o ADC −2048 do formato 212 em NaN)")
    dc = Counter((k, w) for k, _, _, _, w in nan_desc)
    for key in tabela:
        T(f"{key:12s} NaN nos 4 s: {dc[(key, True)]:3d}   NaN só no histórico de 10 s: {dc[(key, False)]:3d}")
    por_reg = Counter(f"{db}/{rec}" for k, db, rec, _, _ in nan_desc if k.endswith("p1000"))
    T("   por registro (passo 1000): " + ", ".join(f"{r} {n}" for r, n in sorted(por_reg.items())))
    import wfdb
    trilhos = []
    for r in rows:
        if r["db"] != "cudb":
            continue
        ds = wfdb.rdrecord(str(wc.RAW / "cudb" / r["record"]), channels=[0], physical=False).d_signal[:, 0]
        trilhos.append((r["record"], int((ds == -2048).sum()), int((ds == 2047).sum()), int((ds == -2047).sum())))
    T("   CUDB, amostras no ADC −2048 (vira NaN) / +2047 (trilho positivo) / −2047, por registro: "
      + ", ".join(f"{a} {n}/{p_}/{m}" for a, n, p_, m in trilhos if n or p_))
    T(f"   total: −2048 = {sum(t[1] for t in trilhos)}, +2047 = {sum(t[2] for t in trilhos)}, −2047 = {sum(t[3] for t in trilhos)}; "
      f"registros com −2048: {sum(t[1] > 0 for t in trilhos)}, com +2047: {sum(t[2] > 0 for t in trilhos)}, com os dois: "
      f"{sum(t[1] > 0 and t[2] > 0 for t in trilhos)}")
    til = {k: sum(int(r[k]) for r in rows) for k in ("til_vf", "til_vt", "til_nonvf")}
    tb = {db: {k: sum(int(r[k]) for r in rows if r["db"] == db) for k in til} for db in DBS}
    T(f"\n7. D10 (descritivo): janelas (passo 1000, antes de ruído/descartes) com anotação '~': não-FV {til['til_nonvf']}, "
      f"FV {til['til_vf']}, VT {til['til_vt']}; por base: " + ", ".join(f"{db} {tb[db]}" for db in DBS))
    m2 = np.concatenate([d["y"] == 2 for d in tabela.values()])
    nt = Counter(np.concatenate([d["noise_type"] for d in tabela.values()])[m2].tolist())
    snr = np.concatenate([d["snr_db"] for d in tabela.values()])[m2]
    T(f"\n8. Classe 2: tipos {dict(sorted(nt.items()))}; SNR [{snr.min():.2f}, {snr.max():.2f}] dB, média {snr.mean():.2f}; "
      f"bloco NSTDB por grupo = {counts['nstdb_bloco_amostras']} amostras ({counts['nstdb_bloco_amostras'] / 250:.0f} s)")

    if NEG:
        print("\n".join(l for l in linhas if "FALHA" in l)); print(f"teste negativo: {len(falhas)} falha(s)")
        sys.exit(1 if falhas else 0)
    OUT_TAB.write_text("\n".join(tab) + "\n", encoding="utf-8")
    linhas.append(f"\nresultado: {'OK' if not falhas else 'FALHA (' + str(len(falhas)) + ')'}")
    OUT_CONF.write_text("Conferência do item 15 (E3–E5), gerada por doc/ml_spec/scripts/confere_target_hw_v2_contagens.py\n"
                        + "\n".join(linhas) + "\n", encoding="utf-8")
    print("\n".join(linhas))
    sys.exit(1 if falhas else 0)


if __name__ == "__main__":
    main()
