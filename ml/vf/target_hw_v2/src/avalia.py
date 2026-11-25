#!/usr/bin/env python3
"""Item 15 (E7; roda depois da E8/E9): resumo do CV, regra da poda e co-primária VFDB OOF. NÃO lê o teste.

Lê results/fase1/denso_f<k>_s<s>/ e results/fase2/poda_r<r>_f<k>_s<s>/ (resumo.json e val_pred.npz).
  1. Denso: métricas de validação (§6) por rodada; média ± dp (ddof = 1) sobre as 15 rodadas e por dobra.
  2. Co-primária VFDB OOF (§12.3): para cada semente, une as predições de validação das 5 dobras e restringe aos
     sujeitos da VFDB: Se_FV (janela e macro por sujeito), Sp_FV (janelas 0 + 2). Denso: s0 reportado; s0–s2
     média ± dp descritiva. Também o OOF global (todos os sujeitos), s0.
  3. Regra da poda (§8), sobre as sementes efetivamente podadas (regra do §12.1: 105 → s0–s2):
     S_ref = média de S das rodadas DENSAS (mesmas dobras e sementes); Se_ref idem com Se_FV macro.
     Escolhe-se a MENOR retenção r (menos MACs) com média S(r) ≥ S_ref − 0,010 E média Se_macro(r) ≥ Se_ref − 0,020.
     (r determina canais, MACs e parâmetros, então o desempate do §8 é automático.)
     Se nenhuma retenção passar: o candidato final do hardware é o DENSO (sem poda), e isso é reportado como falha
     da regra (regra fixada antes da E9, PROTOCOLO §13).
  4. Época de parada de cada rodada (densa e de poda): melhor_epoca (checkpoint) / épocas rodadas (early stopping).
     Limitação registrada (lacunas.md, 2026-11-22): o early stopping, o checkpoint e a regra da poda usam S na mesma
     dobra cujas predições compõem a OOF; OOF e comparação entre retenções têm viés otimista.
  5. Candidatos congelados: denso f4 s0 (final), denso f4 s1/s2 (D6, descritivo), poda r* f4 s0 (podado final),
     com sha256 do MANIFEST; OOF VFDB do podado r*, s0.
Saída: results/cv_resumo.json e results/cv_resumo.txt (recusa sobrescrever).
Uso: python src/avalia.py [--parcial] [--raiz DIR]   (--parcial: só mostra o que já terminou, não grava nada)
"""
import argparse
import json
import sys
from pathlib import Path

import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from prune import RETENCOES  # noqa: E402
from train import FOLDS, ROOT, metricas  # noqa: E402

RAIZ = ROOT
CHAVES = ("S", "se_fv_macro", "se_fv_janela", "sp_fv", "ppv_fv", "f1_macro", "acc_balanceada", "auc_fv")


def le(fase, run):
    d = RAIZ / "results" / fase / run
    if not (d / "resumo.json").exists():
        return None
    r = json.load(open(d / "resumo.json"))
    r["pred"] = dict(np.load(d / "val_pred.npz"))
    return r


def ms(v):
    v = np.asarray(v, float)
    return {"media": float(v.mean()), "dp": float(v.std(ddof=1)) if len(v) > 1 else float("nan"), "n": int(len(v))}


def oof(runs, so_vfdb):
    lg = np.concatenate([r["pred"]["logits"] for r in runs])
    y = np.concatenate([r["pred"]["y"] for r in runs])
    s = np.concatenate([r["pred"]["subject"] for r in runs])
    db = np.concatenate([r["pred"]["db"] for r in runs])
    m = db == "vfdb" if so_vfdb else np.ones(len(y), bool)
    out = metricas(lg[m], y[m], s[m])
    return {k: out[k] for k in ("n", "n_fv", "n_naofv", "se_fv_janela", "se_fv_macro", "sp_fv", "ppv_fv", "S", "se_fv_por_sujeito")}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--parcial", action="store_true")
    ap.add_argument("--raiz", default=str(ROOT))
    a = ap.parse_args()
    global RAIZ
    RAIZ = Path(a.raiz)
    out_j, out_t = RAIZ / "results" / "cv_resumo.json", RAIZ / "results" / "cv_resumo.txt"
    if not a.parcial and (out_j.exists() or out_t.exists()):
        sys.exit("results/cv_resumo.* já existe; não sobrescrevo.")
    T, R = [], {}
    dens = {(f, s): le("fase1", f"denso_f{f[-1]}_s{s}") for f in FOLDS for s in (0, 1, 2)}
    falta = [k for k, v in dens.items() if v is None]
    T.append(f"Resumo do CV (item 15). Denso: {15 - len(falta)}/15 rodadas.")
    if falta and not a.parcial:
        sys.exit(f"faltam rodadas densas: {falta}")
    ok_d = {k: v for k, v in dens.items() if v is not None}
    R["denso"] = {c: ms([v["val_metricas"][c] for v in ok_d.values()]) for c in CHAVES}
    R["denso_por_dobra"] = {f: {c: ms([ok_d[(f, s)]["val_metricas"][c] for s in (0, 1, 2) if (f, s) in ok_d]) for c in ("S", "se_fv_macro", "sp_fv")}
                            for f in FOLDS if any((f, s) in ok_d for s in (0, 1, 2))}
    for c in CHAVES:
        T.append(f"  denso {c:15s} {R['denso'][c]['media']:.4f} ± {R['denso'][c]['dp']:.4f} (n={R['denso'][c]['n']})")
    for f, v in R["denso_por_dobra"].items():
        T.append(f"  {f}: S {v['S']['media']:.4f} ± {v['S']['dp']:.4f}; Se_macro {v['se_fv_macro']['media']:.4f}; Sp {v['sp_fv']['media']:.4f}")
    if all((f, s) in ok_d for f in FOLDS for s in (0, 1, 2)):
        R["oof_vfdb_denso"] = {f"s{s}": oof([ok_d[(f, s)] for f in FOLDS], True) for s in (0, 1, 2)}
        R["oof_vfdb_denso_media"] = {c: ms([R["oof_vfdb_denso"][f"s{s}"][c] for s in (0, 1, 2)]) for c in ("se_fv_janela", "se_fv_macro", "sp_fv")}
        R["oof_global_denso_s0"] = oof([ok_d[(f, 0)] for f in FOLDS], False)
        o = R["oof_vfdb_denso"]["s0"]
        T.append(f"  CO-PRIMÁRIA VFDB OOF, denso s0: Se_janela {o['se_fv_janela']:.4f}, Se_macro {o['se_fv_macro']:.4f} "
                 f"({len(o['se_fv_por_sujeito'])} sujeitos), Sp {o['sp_fv']:.4f} (n_FV={o['n_fv']}, n_nãoFV={o['n_naofv']})")
        T.append("    por sujeito: " + ", ".join(f"{k} {v:.3f}" for k, v in sorted(o["se_fv_por_sujeito"].items())))
        mm = R["oof_vfdb_denso_media"]
        T.append(f"    s0–s2 (descritivo): Se_janela {mm['se_fv_janela']['media']:.4f} ± {mm['se_fv_janela']['dp']:.4f}, "
                 f"Se_macro {mm['se_fv_macro']['media']:.4f} ± {mm['se_fv_macro']['dp']:.4f}, Sp {mm['sp_fv']['media']:.4f} ± {mm['sp_fv']['dp']:.4f}")
        g = R["oof_global_denso_s0"]
        T.append(f"  OOF global, denso s0: S {g['S']:.4f}, Se_macro {g['se_fv_macro']:.4f}, Se_janela {g['se_fv_janela']:.4f}, Sp {g['sp_fv']:.4f}")
    # poda
    poda = {(r, f, s): le("fase2", f"poda_r{r:.2f}_f{f[-1]}_s{s}") for r in RETENCOES for f in FOLDS for s in (0, 1, 2)}
    feitas = {k: v for k, v in poda.items() if v is not None}
    sem_p = sorted({s for (_, _, s) in feitas})
    T.append(f"\nPoda: {len(feitas)} fine-tunes concluídos; sementes {sem_p}.")
    tab = {}
    for r in RETENCOES:
        rr = [feitas[(r, f, s)] for f in FOLDS for s in sem_p if (r, f, s) in feitas]
        if rr:
            tab[r] = {"S": ms([x["val_metricas"]["S"] for x in rr]), "se_fv_macro": ms([x["val_metricas"]["se_fv_macro"] for x in rr]),
                      "canais": rr[0]["canais"], "params": rr[0]["params"], "macs": rr[0]["macs"], "n": len(rr)}
    completo = sem_p and all(tab.get(r, {}).get("n") == 5 * len(sem_p) for r in RETENCOES) and set(sem_p) in ({0}, {0, 1, 2})
    if completo:
        ref = [ok_d[(f, s)]["val_metricas"] for f in FOLDS for s in sem_p]
        S_ref, Se_ref = float(np.mean([m["S"] for m in ref])), float(np.mean([m["se_fv_macro"] for m in ref]))
        passa = [r for r in RETENCOES if tab[r]["S"]["media"] >= S_ref - 0.010 and tab[r]["se_fv_macro"]["media"] >= Se_ref - 0.020]
        r_est = min(passa, key=lambda r: (tab[r]["macs"], tab[r]["params"])) if passa else None
        R["poda"] = {"tabela": {f"{r:.2f}": v for r, v in tab.items()}, "S_ref": S_ref, "Se_ref": Se_ref, "passam": passa,
                     "r_escolhida": r_est, "sementes": sem_p}
    for r, v in tab.items():
        T.append(f"  r={r:.2f} canais {tuple(v['canais'])} params {v['params']} MACs {v['macs']}: S {v['S']['media']:.4f} ± {v['S']['dp']:.4f}, "
                 f"Se_macro {v['se_fv_macro']['media']:.4f} (n={v['n']})")
    if "poda" in R:
        P = R["poda"]
        T.append(f"  regra: S_ref {P['S_ref']:.4f} (limiar {P['S_ref'] - 0.010:.4f}), Se_ref {P['Se_ref']:.4f} (limiar {P['Se_ref'] - 0.020:.4f}); "
                 f"passam {P['passam']}; escolhida {P['r_escolhida'] if P['r_escolhida'] is not None else 'NENHUMA → denso é o candidato do hardware'}")
        cand = {"denso_final": ok_d[("fold4", 0)], "denso_s1": ok_d[("fold4", 1)], "denso_s2": ok_d[("fold4", 2)]}
        if P["r_escolhida"] is not None:
            cand["podado_final"] = feitas[(P["r_escolhida"], "fold4", 0)]
            R["oof_vfdb_podado_s0"] = oof([feitas[(P["r_escolhida"], f, 0)] for f in FOLDS], True)
            o = R["oof_vfdb_podado_s0"]
            T.append(f"  CO-PRIMÁRIA VFDB OOF, podado r={P['r_escolhida']:.2f} s0: Se_janela {o['se_fv_janela']:.4f}, "
                     f"Se_macro {o['se_fv_macro']:.4f}, Sp {o['sp_fv']:.4f}")
        R["candidatos"] = {k: {"ckpt": v["ckpt"], "sha256": v["sha256"], "S_val_fold4": v["val_metricas"]["S"]} for k, v in cand.items()}
        T.append("\nCandidatos congelados (validação fold4):")
        for k, v in R["candidatos"].items():
            T.append(f"  {k:13s} {v['ckpt']}  sha256 {v['sha256']}  S_val {v['S_val_fold4']:.4f}")
    R["epocas"] = {"denso": {f"denso_f{f[-1]}_s{s}": {"melhor_epoca": v["melhor_epoca"], "epocas": v["epocas"]}
                             for (f, s), v in sorted(ok_d.items(), key=lambda x: (x[0][1], x[0][0]))},
                   "poda": {f"poda_r{r:.2f}_f{f[-1]}_s{s}": {"melhor_epoca": v["melhor_epoca"], "epocas": v["epocas"]}
                            for (r, f, s), v in sorted(feitas.items(), key=lambda x: (x[0][2], x[0][1], -x[0][0]))}}
    T.append("\nÉpoca de parada (melhor_epoca/épocas; máx. 60 no denso, 20 na poda):")
    for s in (0, 1, 2):
        lin = [f"f{f[-1]} {ok_d[(f, s)]['melhor_epoca']}/{ok_d[(f, s)]['epocas']}" for f in FOLDS if (f, s) in ok_d]
        if lin:
            T.append(f"  denso s{s}: " + "; ".join(lin))
    for s in sem_p:
        for f in FOLDS:
            lin = [f"r{r:.2f} {feitas[(r, f, s)]['melhor_epoca']}/{feitas[(r, f, s)]['epocas']}" for r in RETENCOES if (r, f, s) in feitas]
            if lin:
                T.append(f"  poda s{s} {f}: " + "; ".join(lin))
    print("\n".join(T))
    if a.parcial:
        return
    if "poda" not in R:
        sys.exit("poda incompleta; nada gravado")
    json.dump(R, open(out_j, "w"), indent=1, ensure_ascii=False)
    out_t.write_text("\n".join(T) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
