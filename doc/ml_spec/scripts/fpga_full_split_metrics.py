#!/usr/bin/env python3
"""Métricas da avaliação completa do teste na placa (FPGA AF v18, Basys 3, 2026-11-28).

Lê os 5 CSVs gravados por sw/af_v18_stream/host/afib_live.py (um por paciente do teste inter-paciente)
e calcula: total de janelas, status OK, erros de framing, janelas com hw_cycles != 242419, concordância
got == exp_pred (mesma decisão que o modelo INT8 bit-true do host), TP/FN/TN/FP de got contra o rótulo,
Sens/Spec/G-Mean/Acc no total e por paciente.

A placa devolve só a decisão (pred, 1 bit); o logit não é comparado (divergência D5). Por isso o
resultado é "mesma decisão", não "mesmo logit".

Referências conferidas (lidas dos arquivos, não fixadas no código):
  - SPEC: doc/hw_docs/spec_af/af_spec.tex, tabela Classification Metrics, coluna INT8 (rev. 1.5, c35c8a4;
    inalterada na 1.6): linhas "G-Mean", "Sensitivity", "Specificity", "Accuracy", "TP / FP / TN / FN".
  - ml_spec: doc/ml_spec/evidencias/export_v18.log ([ASIC INT8] G-Mean/Sens/Spec) e
    doc/ml_spec/dados/af_int8_v18_metricas.txt (acc e TP/FP/TN/FN).
Sai com código 1 se algo divergir. Não usa a placa nem grava nada fora da saída padrão.

Uso (da raiz do repositório):
    python3 -B doc/ml_spec/scripts/fpga_full_split_metrics.py > doc/ml_spec/dados/fpga_full_split_metricas.txt
"""
import csv
import hashlib
import math
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[3]
RES = ROOT / "sw/af_v18_stream/results"
PACIENTES = ["04048", "04746", "05121", "06995", "08219"]
HW_CYCLES = 242419
SPEC = ROOT / "doc/hw_docs/spec_af/af_spec.tex"
EXPORT_LOG = ROOT / "doc/ml_spec/evidencias/export_v18.log"
INT8_TXT = ROOT / "doc/ml_spec/dados/af_int8_v18_metricas.txt"


def metricas(c):
    se = c["TP"] / (c["TP"] + c["FN"]) if c["TP"] + c["FN"] else float("nan")
    sp = c["TN"] / (c["TN"] + c["FP"]) if c["TN"] + c["FP"] else float("nan")
    n = sum(c.values())
    return {"sens": 100 * se, "spec": 100 * sp, "gmean": 100 * math.sqrt(se * sp),
            "acc": 100 * (c["TP"] + c["TN"]) / n}


def ref_spec():
    tex = SPEC.read_text()
    out = {}
    for chave, rot in [("acc", "Accuracy"), ("gmean", "G-Mean"), ("sens", "Sensitivity"), ("spec", "Specificity")]:
        m = re.search(rf"^\s*{rot} & [\d.]+\\,\\% & ([\d.]+)\\,\\%", tex, re.M)
        out[chave] = float(m.group(1))
    m = re.search(r"TP / FP / TN / FN & [\d / ]+ & (\d+) / (\d+) / (\d+) / (\d+)", tex)
    out.update(TP=int(m.group(1)), FP=int(m.group(2)), TN=int(m.group(3)), FN=int(m.group(4)))
    return out


def ref_ml_spec():
    log = EXPORT_LOG.read_text()
    m = re.search(r"\[ASIC INT8\s*\] G-Mean: ([\d.]+)% \| Sens: ([\d.]+)% \| Spec: ([\d.]+)%", log)
    out = {"gmean": float(m.group(1)), "sens": float(m.group(2)), "spec": float(m.group(3))}
    txt = INT8_TXT.read_text()
    out["acc"] = float(re.search(r"INT8 acc=([\d.]+)", txt).group(1))
    m = re.search(r"INT8 TP=(\d+) FP=(\d+) TN=(\d+) FN=(\d+)", txt)
    out.update(TP=int(m.group(1)), FP=int(m.group(2)), TN=int(m.group(3)), FN=int(m.group(4)))
    return out


def main():
    tot = {"TP": 0, "FN": 0, "TN": 0, "FP": 0}
    n = n_ok = n_ferr = n_hw = n_dec = 0
    linhas = []
    print("# fpga_full_split_metrics.py: placa Basys 3, AF v18 (4EBF3FF6), teste inter-paciente completo")
    print("# arquivos (sha256):")
    for p in PACIENTES:
        f = RES / f"full_{p}.csv"
        print(f"#   {hashlib.sha256(f.read_bytes()).hexdigest()}  {f.relative_to(ROOT)}")
        c = {"TP": 0, "FN": 0, "TN": 0, "FP": 0}
        k = 0
        for r in csv.DictReader(open(f)):
            k += 1
            n_ok += r["status"] == "OK"
            n_ferr += r["ferr"] != "0"
            n_hw += r["hw_cycles"] != str(HW_CYCLES)
            n_dec += r["got"] == r["exp_pred"]
            lab, got = int(r["label"]), int(r["got"])
            c[("TP" if got else "FN") if lab else ("FP" if got else "TN")] += 1
        n += k
        for key in tot:
            tot[key] += c[key]
        linhas.append((p, k, c, metricas(c)))

    print()
    print(f"janelas {n} | status OK {n_ok} | mesma decisão (got == exp_pred) {n_dec} | "
          f"ferr != 0: {n_ferr} | hw_cycles != {HW_CYCLES}: {n_hw}")
    print()
    print("paciente  janelas    TP    FN    TN    FP     Sens     Spec   G-Mean      Acc")
    for p, k, c, m in linhas:
        print(f"{p:>8} {k:8d} {c['TP']:5d} {c['FN']:5d} {c['TN']:5d} {c['FP']:5d} "
              f"{m['sens']:7.2f}% {m['spec']:7.2f}% {m['gmean']:7.2f}% {m['acc']:7.2f}%")
    mt = metricas(tot)
    print(f"{'total':>8} {n:8d} {tot['TP']:5d} {tot['FN']:5d} {tot['TN']:5d} {tot['FP']:5d} "
          f"{mt['sens']:7.2f}% {mt['spec']:7.2f}% {mt['gmean']:7.2f}% {mt['acc']:7.2f}%")

    placa = {k: round(v, 2) for k, v in mt.items()}
    placa.update(tot)
    ok = n == n_ok == n_dec == 6638 and n_ferr == 0 and n_hw == 0
    print()
    for nome, ref, fonte in [("SPEC", ref_spec(), "af_spec.tex, Classification Metrics, coluna INT8"),
                             ("ml_spec", ref_ml_spec(), "export_v18.log + af_int8_v18_metricas.txt")]:
        dif = {k: (placa[k], v) for k, v in ref.items() if placa[k] != v}
        print(f"conferência {nome} ({fonte}): {'CONFERE' if not dif else 'DIVERGE ' + str(dif)}")
        ok &= not dif
    print("RESULTADO:", "CONFERE" if ok else "DIVERGE")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
