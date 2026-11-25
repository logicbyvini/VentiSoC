#!/usr/bin/env python3
"""Acurácia e matriz de confusão do INT8 do v18 no teste (6638 janelas).

O export (export_weights.py) imprime G-Mean/Se/Sp/F1/AUC do INT8, mas não a acurácia nem TP/FP/TN/FN,
e não grava os logits. Este script recalcula os logits INT8 com o modelo bit-exato (afib_golden.bit_true_forward)
usando os parâmetros congelados (staging/v18/afib_params.svh) e as mesmas janelas de teste do export
(dsp_pipeline.fetch_inter_patient_data). Não grava nada em ml/ (rodar com python -B).

Sanidade: tem que reproduzir G-Mean 89,00 / Se 93,08 / Sp 85,10 / F1 86,43 do export_v18.log; senão, sai com código 1.

Uso (da raiz do repositório):
    python3 -B doc/ml_spec/scripts/af_int8_v18_metricas.py > doc/ml_spec/dados/af_int8_v18_metricas.txt
"""
import re
import sys
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[3]
SRC = ROOT / "ml/af/target_hw/src"
SVH = ROOT / "ml/af/target_hw/staging/v18/afib_params.svh"
sys.path.insert(0, str(SRC))
sys.dont_write_bytecode = True

import afib_golden as ag  # noqa: E402
from dsp_pipeline import fetch_inter_patient_data  # noqa: E402

ESPERADO = {"gmean": 89.00, "sens": 93.08, "spec": 85.10, "f1": 86.43}  # export_v18.log, [ASIC INT8   ]
HASH = "4EBF3FF6"


def svh_array(text, name):
    m = re.search(r"\b" + name + r"\b[^=]*=\s*(.*?);", text, re.S)
    return np.array([(-1 if s else 1) * int(v) for s, v in re.findall(r"(-?)\s*\d+'s?d(\d+)", m.group(1))], dtype=np.int64)


def main():
    s = SVH.read_text()
    assert re.search(r"AFIB_PARAM_HASH32 = 32'h([0-9A-F]+)", s).group(1) == HASH
    sh = dict(re.findall(r"SHIFT_(\w+)\s*=\s*(\d+)", s))
    params = {
        "w1": svh_array(s, "W_CONV1").reshape(4, 1, 5),
        "w2": svh_array(s, "W_CONV2").reshape(8, 4, 5),
        "w3": svh_array(s, "W_CONV3").reshape(16, 8, 5),
        "b1": svh_array(s, "B_CONV1"), "b2": svh_array(s, "B_CONV2"), "b3": svh_array(s, "B_CONV3"),
        "w_fc": svh_array(s, "W_FC"), "b_fc": int(svh_array(s, "B_FC")[0]),
        "shift1": int(sh["CONV1"]), "shift2": int(sh["CONV2"]), "shift3": int(sh["CONV3"]),
    }
    h = ag.params_hash(params)
    print(f"# Fonte dos parâmetros: {SVH.relative_to(ROOT)}; sha256 recalculado: {h[0]}; hash32: {h[1]:08X}")

    X_train, _, _, _, X_test, y_test = fetch_inter_patient_data(target_fs=60, window_sec=25)
    max_val_x = float(np.percentile(np.abs(X_train), 99.95))
    scale_x = max_val_x / 127.0
    x_q = np.clip(np.round(X_test / scale_x), -128, 127).astype(np.int64)
    out = ag.bit_true_forward(x_q, params)
    y = np.asarray(y_test).flatten().astype(int)
    pred = out["pred"].astype(int)

    tp = int(((pred == 1) & (y == 1)).sum()); fp = int(((pred == 1) & (y == 0)).sum())
    tn = int(((pred == 0) & (y == 0)).sum()); fn = int(((pred == 0) & (y == 1)).sum())
    n = tp + fp + tn + fn
    sens = tp / (tp + fn); spec = tn / (tn + fp)
    f1 = 2 * tp / (2 * tp + fp + fn)
    acc = (tp + tn) / n
    gmean = (sens * spec) ** 0.5
    print(f"# scale_x recalculado: {scale_x:.8f} (svh: 0.05280653); janelas de teste: {n}")
    print(f"INT8 acc={acc*100:.2f} gmean={gmean*100:.2f} sens={sens*100:.2f} spec={spec*100:.2f} f1={f1*100:.2f}")
    print(f"INT8 TP={tp} FP={fp} TN={tn} FN={fn}")
    obtido = {"gmean": gmean * 100, "sens": sens * 100, "spec": spec * 100, "f1": f1 * 100}
    ok = all(abs(obtido[k] - v) < 0.005 for k, v in ESPERADO.items())
    print("sanidade vs export_v18.log:", "OK" if ok else f"FALHOU (esperado {ESPERADO})")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
