#!/usr/bin/env python3
"""Item 15 (E10): avaliação ÚNICA no grupo de teste (PROTOCOLO §10, §12.1 D1/D2/D6/D7, §12.3). Limiar = argmax, fixo.

Modelos (de results/cv_resumo.json → "candidatos", congelados na PARADA 2):
  denso_final (s0, número reportado), denso_s1 e denso_s2 (D6, descritivo), podado_final (r = 0,40, s0).
Ordem (aprovada na PARADA 2, 2026-11-23):
  1. Pré-voo, SEM abrir o teste:
     - o script e src/train.py estão commitados e sem mudança (git); grava o commit do script e o HEAD;
     - sha256 de cada checkpoint = cv_resumo.json = MANIFEST.sha256;
     - cada modelo, em eval, na fold4 (passo 1000), reproduz S_val_fold4 do cv_resumo com |ΔS| ≤ 1e-6.
     Qualquer falha: aborta sem tocar no teste. results/fase4/ já existente: recusa (o teste só é aberto uma vez).
  2. Abre o teste: grava results/fase4/TESTE_ABERTO.txt (data e hora) ANTES de ler o arquivo. Confere o hash de conteúdo
     (= results/contagens_v2.json["test_p1000"]["conteudo_sha256"]) e as contagens por classe (3350/222/1117/265).
  3. Métricas principais só com y ∈ {0, 1, 2} (a VT, y = 3, é separada ANTES: metricas() trata y = 3 como negativo na AUC,
     src/train.py:115): S, Se_FV (janela e macro), Sp_FV, PPV, F1 macro, acc. balanceada, AUC, matriz.
     - Por sujeito: Se_FV (sujeitos com ≥ 1 janela de FV) e PPV_FV (sujeitos com ≥ 1 janela predita FV); macro de cada um.
     - Por base (CUDB, VFDB, MITDB): onde não há FV ou não há não-FV, a métrica é "n/a" (null no JSON). VFDB: descritivo.
     - VT (D1): fração de janelas de VT classificadas como FV, por sujeito, macro (sujeitos com VT) e por janela.
     - Falsos alarmes por hora de não-FV (descritivo): FA = janela de não-FV (y ∈ {0, 2}) predita FV; horas = nº de janelas
       de não-FV × 1000 amostras / 250 Hz / 3600 (passo 1000, janelas sem sobreposição). Por sujeito e no total; total
       também separado em classe 0 (ECG real) e classe 2 (ECG + ruído somado, sintético).
  4. IC 95 % por bootstrap de sujeitos (denso s0 e podado): 2000 reamostras, semente 20261123, percentis 2,5/97,5.
     Reamostra SUJEITOS com reposição, estratificado em dois estratos fixos: sujeitos com ≥ 1 janela de FV no teste e
     sujeitos sem FV (cada estrato mantém seu tamanho). Em cada reamostra: Se_macro = média das Se dos sujeitos de FV
     sorteados (com multiplicidade); Sp = acertos/janelas de não-FV somados sobre os sujeitos sorteados; S = √(Se·Sp).
     Diferença podado − denso: bootstrap PAREADO (os mesmos sujeitos sorteados para os dois modelos).
Limitações impressas junto: vfdb_426 tem 158 das 222 janelas de FV; vfdb_427 tem 220 das 265 de VT; 6 sujeitos com FV.
Saídas (recusa sobrescrever): results/fase4/{teste_resumo.json, teste_resumo.txt, TESTE_ABERTO.txt},
  results/fase4/test_pred_<modelo>.npz (fora do git; sha256 no teste_resumo.json).
Uso: python src/avalia_teste.py 2>&1 | tee logs/fase4/avalia_teste.log
     python src/avalia_teste.py --raiz DIR   (fumaça: DIR fora do repositório, com teste sintético; pula o git)
"""
import argparse
import hashlib
import json
import subprocess
import sys
from datetime import datetime
from pathlib import Path

import numpy as np
import torch

sys.path.insert(0, str(Path(__file__).resolve().parent))
from train import CNN, ROOT, metricas, prever, semeia  # noqa: E402

MODELOS = ("denso_final", "denso_s1", "denso_s2", "podado_final")
TOL_S = 1e-6
N_BOOT, SEMENTE_BOOT = 2000, 20261123
SEG_JANELA = 1000 / 250
CHAVES = ("n", "n_fv", "n_naofv", "S", "se_fv_janela", "se_fv_macro", "sp_fv", "ppv_fv", "f1_macro", "acc_balanceada",
          "auc_fv", "matriz", "recall")


def sha(p):
    return hashlib.sha256(Path(p).read_bytes()).hexdigest()


def conteudo_sha(d):
    """Igual a src/build_windows.py:70-75 (hash do conteúdo, independente da data gravada no zip)."""
    h = hashlib.sha256()
    for k in sorted(d):
        a = np.ascontiguousarray(d[k])
        h.update(k.encode()); h.update(str(a.dtype).encode()); h.update(str(a.shape).encode()); h.update(a.tobytes())
    return h.hexdigest()


def nn_(x):
    """NaN → None (n/a)."""
    if isinstance(x, float) and np.isnan(x):
        return None
    return x


def fmt(x, nd=4):
    return "n/a" if x is None or (isinstance(x, float) and np.isnan(x)) else f"{x:.{nd}f}"


def git(*a):
    return subprocess.run(["git", "-C", str(ROOT), *a], capture_output=True, text=True, check=True).stdout.strip()


def carrega_modelo(raiz, cand):
    ck = torch.load(raiz / cand["ckpt"], weights_only=False)
    m = CNN(tuple(ck["canais"]))
    m.load_state_dict(ck["state_dict"])
    m.eval()
    return m, tuple(ck["canais"])


def por_sujeito(pred, y, subj):
    se, ppv, n_fv, n_pfv = {}, {}, {}, {}
    for s in np.unique(subj):
        m = subj == s
        fv, pf = m & (y == 1), m & (pred == 1)
        if fv.any():
            se[str(s)] = float((pred[fv] == 1).mean()); n_fv[str(s)] = int(fv.sum())
        if pf.any():
            ppv[str(s)] = float((y[pf] == 1).mean()); n_pfv[str(s)] = int(pf.sum())
    return {"se": se, "ppv": ppv, "n_fv": n_fv, "n_pred_fv": n_pfv,
            "se_macro": float(np.mean(list(se.values()))) if se else None,
            "ppv_macro": float(np.mean(list(ppv.values()))) if ppv else None}


def falsos_alarmes(pred, y, subj):
    out, tot = {}, {"fa": 0, "horas": 0.0}
    for s in np.unique(subj):
        m = (subj == s) & ((y == 0) | (y == 2))
        if m.any():
            fa, h = int((pred[m] == 1).sum()), float(m.sum() * SEG_JANELA / 3600)
            out[str(s)] = {"fa": fa, "horas": h, "fa_por_hora": fa / h}
            tot["fa"] += fa; tot["horas"] += h
    tot["fa_por_hora"] = tot["fa"] / tot["horas"] if tot["horas"] else None
    sep = {}
    for c in (0, 2):
        m = y == c
        sep[f"classe{c}"] = {"fa": int((pred[m] == 1).sum()), "horas": float(m.sum() * SEG_JANELA / 3600),
                             "fa_por_hora": float((pred[m] == 1).sum() / (m.sum() * SEG_JANELA / 3600)) if m.any() else None}
    return {"por_sujeito": out, "total": tot, "total_por_classe": sep}


def vt(pred, y, subj):
    m = y == 3
    ps = {str(s): {"n": int((m & (subj == s)).sum()), "frac_fv": float((pred[m & (subj == s)] == 1).mean())}
          for s in np.unique(subj[m])}
    return {"n": int(m.sum()), "por_janela": float((pred[m] == 1).mean()) if m.any() else None,
            "macro": float(np.mean([v["frac_fv"] for v in ps.values()])) if ps else None, "por_sujeito": ps}


def estat_sujeito(pred, y, subj, sujeitos):
    """Por sujeito: Se (ou NaN), acertos e nº de janelas de não-FV — base do bootstrap."""
    se = np.full(len(sujeitos), np.nan); ac = np.zeros(len(sujeitos)); nn = np.zeros(len(sujeitos))
    for i, s in enumerate(sujeitos):
        m = subj == s
        fv, nf = m & (y == 1), m & ((y == 0) | (y == 2))
        if fv.any():
            se[i] = (pred[fv] == 1).mean()
        ac[i], nn[i] = (pred[nf] != 1).sum(), nf.sum()
    return se, ac, nn


def bootstrap(preds, y, subj):
    """preds: {nome: pred}. Devolve IC por modelo e da diferença podado − denso_final (pareado)."""
    sujeitos = np.unique(subj)
    tem_fv = np.array([((subj == s) & (y == 1)).any() for s in sujeitos])
    estr = [np.flatnonzero(tem_fv), np.flatnonzero(~tem_fv)]
    rng = np.random.default_rng(SEMENTE_BOOT)
    amostras = [np.concatenate([rng.choice(e, size=len(e), replace=True) for e in estr if len(e)]) for _ in range(N_BOOT)]
    est = {k: estat_sujeito(p, y, subj, sujeitos) for k, p in preds.items()}
    reps = {}
    for k, (se, ac, nn) in est.items():
        r = np.empty((N_BOOT, 3))
        for b, idx in enumerate(amostras):
            sem = np.nanmean(se[idx]); sp = ac[idx].sum() / nn[idx].sum()
            r[b] = (sem, sp, np.sqrt(sem * sp))
        reps[k] = r
    ic = lambda v: [float(np.percentile(v, 2.5)), float(np.percentile(v, 97.5))]  # noqa: E731
    nomes = ("se_fv_macro", "sp_fv", "S")
    out = {k: {n: ic(reps[k][:, j]) for j, n in enumerate(nomes)} for k in reps}
    d = reps["podado_final"] - reps["denso_final"]
    out["diferenca_podado_menos_denso"] = {n: ic(d[:, j]) for j, n in enumerate(nomes)}
    out["config"] = {"n_reamostras": N_BOOT, "semente": SEMENTE_BOOT, "estratos": {"com_fv": int(tem_fv.sum()),
                     "sem_fv": int((~tem_fv).sum())}, "percentis": [2.5, 97.5]}
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--raiz", default=str(ROOT))
    a = ap.parse_args()
    raiz = Path(a.raiz).resolve()
    fumaca = raiz != ROOT
    out = raiz / "results" / "fase4"
    if out.exists():
        sys.exit(f"{out} já existe: o teste já foi aberto uma vez; não rodo de novo.")
    T = ["Avaliação do teste (item 15, E10), gerada por src/avalia_teste.py" + (" — FUMAÇA (teste sintético)" if fumaca else "")]
    R = {"fumaca": fumaca}
    # ---------------------------------------------------------------- 1. pré-voo (sem o teste)
    if not fumaca:
        if git("status", "--porcelain", "--", "src/avalia_teste.py", "src/train.py"):
            sys.exit("src/avalia_teste.py ou src/train.py com mudança não commitada; aborto sem tocar no teste.")
        R["git"] = {"commit_script": git("log", "-1", "--format=%H", "--", "src/avalia_teste.py"),
                    "head": git("rev-parse", "HEAD")}
        if not R["git"]["commit_script"]:
            sys.exit("src/avalia_teste.py não está commitado; aborto sem tocar no teste.")
    R["sha256_script"] = sha(Path(__file__).resolve())
    cv = json.load(open(raiz / "results" / "cv_resumo.json"))
    cand = cv["candidatos"]
    man = {l.split()[1]: l.split()[0] for l in open(raiz / "MANIFEST.sha256") if l.strip()}
    semeia(0)
    f4 = np.load(raiz / "data" / "cache" / "windows_split_v2_fold4_p1000.npz")
    f4 = {k: f4[k] for k in ("X", "y", "subject")}
    modelos, R["checkpoints"] = {}, {}
    T.append("\nPré-voo (fold4, passo 1000; teste ainda não aberto):")
    for k in MODELOS:
        c = cand[k]
        h = sha(raiz / c["ckpt"])
        if not (h == c["sha256"] == man.get(c["ckpt"])):
            sys.exit(f"{k}: sha256 do checkpoint não confere com cv_resumo/MANIFEST; aborto sem tocar no teste.")
        m, canais = carrega_modelo(raiz, c)
        S = metricas(prever(m, f4["X"]), f4["y"], f4["subject"])["S"]
        dS = abs(S - c["S_val_fold4"])
        T.append(f"  {k:13s} {c['ckpt']}  sha256 {h}  canais {canais}  S_fold4 {S:.6f} (congelado {c['S_val_fold4']:.6f}, |ΔS| {dS:.1e})")
        if not dS <= TOL_S:
            sys.exit(f"{k}: |ΔS| = {dS:.3e} > {TOL_S}; aborto sem tocar no teste.")
        modelos[k] = m
        R["checkpoints"][k] = {"ckpt": c["ckpt"], "sha256": h, "canais": list(canais), "S_fold4_reproduzido": S,
                               "S_fold4_congelado": c["S_val_fold4"], "abs_dS": dS}
    T.append(f"  pré-voo OK (tolerância |ΔS| ≤ {TOL_S:g})")
    # ---------------------------------------------------------------- 2. abre o teste (uma vez)
    out.mkdir(parents=True)
    (out / "TESTE_ABERTO.txt").write_text(f"teste aberto em {datetime.now().astimezone().isoformat(timespec='seconds')}"
                                          f" por src/avalia_teste.py {R.get('git', {}).get('commit_script', '(fumaça)')}\n")
    arq = raiz / "data" / "cache" / "windows_split_v2_test_p1000.npz"
    d = np.load(arq)
    d = {k: d[k] for k in d}
    ref = json.load(open(raiz / "results" / "contagens_v2.json"))["test_p1000"]
    hc = conteudo_sha(d)
    cont = {str(c): int((d["y"] == c).sum()) for c in (0, 1, 2, 3)}
    R["teste"] = {"arquivo": str(arq.relative_to(raiz)), "conteudo_sha256": hc, "por_classe": cont}
    T.append(f"\nTeste: {arq.relative_to(raiz)}; hash de conteúdo {hc} ({'confere' if hc == ref['conteudo_sha256'] else 'NÃO CONFERE'}); "
             f"por classe {cont} ({'confere' if cont == ref['por_classe'] else 'NÃO CONFERE'})")
    if hc != ref["conteudo_sha256"] or cont != ref["por_classe"]:
        (out / "ERRO.txt").write_text("hash de conteúdo ou contagens do teste não conferem; nenhuma métrica calculada\n")
        sys.exit("teste não confere com contagens_v2.json; nenhuma métrica calculada (ver results/fase4/ERRO.txt).")
    y, subj, db = d["y"].astype(int), d["subject"], d["db"]
    pri = y < 3
    # ---------------------------------------------------------------- 3. métricas
    preds, R["modelos"] = {}, {}
    for k, m in modelos.items():
        lg = prever(m, d["X"])
        pred = lg.argmax(1)
        preds[k] = pred
        np.savez(out / f"test_pred_{k}.npz", logits=lg, y=d["y"], subject=subj, db=db, start=d["start"])
        g = metricas(lg[pri], y[pri], subj[pri])
        r = {"global": {c: (nn_(g[c]) if not isinstance(g[c], list) else
                            [x if isinstance(x, list) else nn_(float(x)) for x in g[c]]) for c in CHAVES},
             "por_sujeito": por_sujeito(pred[pri], y[pri], subj[pri]),
             "por_base": {}, "vt": vt(pred, y, subj), "falsos_alarmes": falsos_alarmes(pred[pri], y[pri], subj[pri]),
             "test_pred_sha256": sha(out / f"test_pred_{k}.npz")}
        for b in ("cudb", "vfdb", "mitdb"):
            mb = pri & (db == b)
            gb = metricas(lg[mb], y[mb], subj[mb])
            r["por_base"][b] = {c: nn_(gb[c]) for c in ("n", "n_fv", "n_naofv", "S", "se_fv_janela", "se_fv_macro", "sp_fv", "ppv_fv")}
            r["por_base"][b]["por_sujeito"] = por_sujeito(pred[mb], y[mb], subj[mb])
        R["modelos"][k] = r
    # ---------------------------------------------------------------- 4. bootstrap
    yp, sp_ = y[pri], subj[pri]
    R["bootstrap"] = bootstrap({k: preds[k][pri] for k in ("denso_final", "podado_final")}, yp, sp_)
    # ---------------------------------------------------------------- texto
    papel = {"denso_final": "REPORTADO", "denso_s1": "descritivo (D6)", "denso_s2": "descritivo (D6)", "podado_final": "podado r = 0,40, REPORTADO"}
    for k in MODELOS:
        r = R["modelos"][k]; g = r["global"]; ps = r["por_sujeito"]
        T.append(f"\n== {k} ({papel[k]}) ==")
        T.append(f"  S {fmt(g['S'])}; Se_FV macro {fmt(g['se_fv_macro'])} / janela {fmt(g['se_fv_janela'])}; Sp_FV {fmt(g['sp_fv'])}; "
                 f"PPV_FV janela {fmt(g['ppv_fv'])} / macro {fmt(ps['ppv_macro'])}; F1 macro {fmt(g['f1_macro'])}; "
                 f"acc bal. {fmt(g['acc_balanceada'])}; AUC_FV {fmt(g['auc_fv'])}  (n={g['n']}, n_FV={g['n_fv']}, n_nãoFV={g['n_naofv']})")
        T.append(f"  matriz (linhas y = 0, 1, 2; colunas predito): {g['matriz']}")
        T.append("  Se_FV por sujeito: " + ", ".join(f"{s} {v:.3f} (n={ps['n_fv'][s]})" for s, v in sorted(ps["se"].items())))
        T.append("  PPV_FV por sujeito: " + ", ".join(f"{s} {v:.3f} (pred={ps['n_pred_fv'][s]})" for s, v in sorted(ps["ppv"].items())))
        for b, v in r["por_base"].items():
            T.append(f"  base {b:5s}: S {fmt(v['S'])}, Se macro {fmt(v['se_fv_macro'])}, Se janela {fmt(v['se_fv_janela'])}, "
                     f"Sp {fmt(v['sp_fv'])}, PPV {fmt(v['ppv_fv'])} (n_FV={v['n_fv']}, n_nãoFV={v['n_naofv']})")
        T.append("  VFDB por sujeito (descritivo): Se " + (", ".join(f"{s} {x:.3f}" for s, x in sorted(r['por_base']['vfdb']['por_sujeito']['se'].items())) or "—")
                 + "; PPV " + (", ".join(f"{s} {x:.3f}" for s, x in sorted(r['por_base']['vfdb']['por_sujeito']['ppv'].items())) or "—"))
        v = r["vt"]
        T.append(f"  VT → FV (D1): por janela {fmt(v['por_janela'])}, macro {fmt(v['macro'])} (n={v['n']}); por sujeito: "
                 + ", ".join(f"{s} {x['frac_fv']:.3f} (n={x['n']})" for s, x in sorted(v["por_sujeito"].items())))
        fa = r["falsos_alarmes"]
        T.append(f"  falsos alarmes/h de não-FV: total {fa['total']['fa']} em {fa['total']['horas']:.3f} h = {fmt(fa['total']['fa_por_hora'], 2)}/h; "
                 f"classe 0 {fmt(fa['total_por_classe']['classe0']['fa_por_hora'], 2)}/h, classe 2 {fmt(fa['total_por_classe']['classe2']['fa_por_hora'], 2)}/h")
        T.append("    por sujeito: " + ", ".join(f"{s} {x['fa']}/{x['horas']:.2f} h" for s, x in sorted(fa["por_sujeito"].items())))
    B = R["bootstrap"]
    T.append(f"\nIC 95 % (bootstrap de sujeitos, {N_BOOT} reamostras, semente {SEMENTE_BOOT}, estratos com FV "
             f"{B['config']['estratos']['com_fv']} / sem FV {B['config']['estratos']['sem_fv']}):")
    for k in ("denso_final", "podado_final", "diferenca_podado_menos_denso"):
        T.append(f"  {k:30s} " + "; ".join(f"{n} [{B[k][n][0]:+.4f}, {B[k][n][1]:+.4f}]" if k.startswith("dif") else
                                         f"{n} [{B[k][n][0]:.4f}, {B[k][n][1]:.4f}]" for n in ("se_fv_macro", "sp_fv", "S")))
    T.append("\nLimitações: vfdb_426 tem 158 das 222 janelas de FV do teste; vfdb_427 tem 220 das 265 de VT; 6 sujeitos com FV "
             "(IC largo); CUDB só fornece FV (Sp n/a); MITDB não tem FV (Se n/a); descartes por NaN (FV saturada da CUDB) fora.")
    if not fumaca:
        T.append(f"\nProcedência: commit do script {R['git']['commit_script']}; HEAD {R['git']['head']}; sha256 do script {R['sha256_script']}")
    json.dump(R, open(out / "teste_resumo.json", "w"), indent=1, ensure_ascii=False)
    (out / "teste_resumo.txt").write_text("\n".join(T) + "\n", encoding="utf-8")
    print("\n".join(T))


if __name__ == "__main__":
    main()
