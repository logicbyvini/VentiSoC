#!/usr/bin/env python3
"""Decisões divergentes FP32 x INT8 do v18 no teste (6638 janelas), contagem exata.

O export (export_weights.py) imprime só a concordância arredondada (99,53 %). Este script refaz as duas decisões
nas mesmas janelas e conta as divergências:
  FP32: checkpoint v18 (weights/v18_DualLead_ApplesToApples/afib_golden_model.pth, sha256 3e9f58c3...), model.eval(),
        decisão prob >= best_th, com best_th recalculado na validação pela mesma função do export
        (export_weights.find_optimal_threshold_on_val);
  INT8: afib_golden.bit_true_forward com os parâmetros congelados (staging/v18/afib_params.svh, hash 4EBF3FF6),
        decisão z >= 0 (-tau em B_FC), como em af_int8_v18_metricas.py.
Não grava nada em ml/ (rodar com python -B).

Sanidade (código 1 se falhar): G-Mean FP32 89,07, G-Mean INT8 89,00 e concordância 99,53 (export_v18.log:49-51),
tau +0,1495.

Uso (da raiz do repositório, ambiente com torch):
    python3 -B doc/ml_spec/scripts/af_fp32_int8_divergencias.py > doc/ml_spec/dados/af_fp32_int8_divergencias.txt
"""
import hashlib
import sys
from pathlib import Path

import numpy as np

ROOT = Path(__file__).resolve().parents[3]
SRC = ROOT / "ml/af/target_hw/src"
CKPT = ROOT / "ml/af/target_hw/weights/v18_DualLead_ApplesToApples/afib_golden_model.pth"
CKPT_SHA = "3e9f58c3cc4633e8bc0f7312b519d9e69b7845af9947eaeeb02c9848a1c654a2"
sys.path.insert(0, str(SRC))
sys.path.insert(0, str(Path(__file__).resolve().parent))
sys.dont_write_bytecode = True

import torch  # noqa: E402
from torch.utils.data import DataLoader  # noqa: E402

import afib_golden as ag  # noqa: E402
from dsp_pipeline import fetch_inter_patient_data, ECGDataset  # noqa: E402
from export_weights import find_optimal_threshold_on_val  # noqa: E402
from model import AFib_ASIC  # noqa: E402
from af_int8_v18_metricas import SVH, HASH, svh_array  # noqa: E402

ESPERADO = {"gm_fp32": 89.07, "gm_int8": 89.00, "concordancia": 99.53, "tau": 0.1495}


def gmean(y, p):
    se = ((p == 1) & (y == 1)).sum() / (y == 1).sum()
    sp = ((p == 0) & (y == 0)).sum() / (y == 0).sum()
    return 100 * float(np.sqrt(se * sp))


def params_svh():
    import re
    s = SVH.read_text()
    assert re.search(r"AFIB_PARAM_HASH32 = 32'h([0-9A-F]+)", s).group(1) == HASH
    sh = dict(re.findall(r"SHIFT_(\w+)\s*=\s*(\d+)", s))
    return {
        "w1": svh_array(s, "W_CONV1").reshape(4, 1, 5),
        "w2": svh_array(s, "W_CONV2").reshape(8, 4, 5),
        "w3": svh_array(s, "W_CONV3").reshape(16, 8, 5),
        "b1": svh_array(s, "B_CONV1"), "b2": svh_array(s, "B_CONV2"), "b3": svh_array(s, "B_CONV3"),
        "w_fc": svh_array(s, "W_FC"), "b_fc": int(svh_array(s, "B_FC")[0]),
        "shift1": int(sh["CONV1"]), "shift2": int(sh["CONV2"]), "shift3": int(sh["CONV3"]),
    }


def main():
    sha = hashlib.sha256(CKPT.read_bytes()).hexdigest()
    assert sha == CKPT_SHA, f"checkpoint inesperado: {sha}"
    params = params_svh()
    h = ag.params_hash(params)
    print(f"# checkpoint FP32: {CKPT.relative_to(ROOT)} (sha256 {sha[:16]}...)")
    print(f"# parâmetros INT8: {SVH.relative_to(ROOT)} (hash32 {h[1]:08X})")

    X_train, _, X_val, y_val, X_test, y_test = fetch_inter_patient_data(target_fs=60, window_sec=25)
    y = np.asarray(y_test).flatten().astype(int)

    torch.manual_seed(0)
    model = AFib_ASIC()
    model.load_state_dict(torch.load(CKPT, map_location="cpu", weights_only=True))
    model.eval()
    best_th, tau, _ = find_optimal_threshold_on_val(
        model, DataLoader(ECGDataset(X_val, y_val), batch_size=256, shuffle=False), torch.device("cpu"))
    with torch.no_grad():
        z = []
        for bx, _ in DataLoader(ECGDataset(X_test, y_test), batch_size=256, shuffle=False):
            z.extend(model(bx).view(-1).numpy())
    z = np.asarray(z, dtype=np.float64)
    prob = 1.0 / (1.0 + np.exp(-np.clip(z, -30.0, 30.0)))
    p32 = (prob >= best_th).astype(int)

    scale_x = float(np.percentile(np.abs(X_train), 99.95)) / 127.0
    x_q = np.clip(np.round(X_test / scale_x), -128, 127).astype(np.int64)
    p8 = ag.bit_true_forward(x_q, params)["pred"].astype(int)

    n = len(y)
    div = p32 != p8
    conc = 100 * float((~div).mean())
    print(f"# tau recalculado: {tau:+.4f} (prob {best_th:.4f}); scale_x: {scale_x:.8f}; janelas de teste: {n}")
    print(f"G-Mean FP32={gmean(y, p32):.2f} INT8={gmean(y, p8):.2f}; concordância={conc:.2f}%")
    print(f"decisões divergentes: {int(div.sum())} de {n}")
    print(f"  FP32 FA -> INT8 normal: {int((div & (p32 == 1)).sum())}; FP32 normal -> INT8 FA: {int((div & (p32 == 0)).sum())}")
    print(f"  INT8 acerta e FP32 erra: {int((div & (p8 == y)).sum())}; FP32 acerta e INT8 erra: {int((div & (p32 == y)).sum())}")

    ok = (abs(gmean(y, p32) - ESPERADO["gm_fp32"]) < 0.005 and abs(gmean(y, p8) - ESPERADO["gm_int8"]) < 0.005
          and abs(conc - ESPERADO["concordancia"]) < 0.005 and abs(tau - ESPERADO["tau"]) < 0.00005)
    print("sanidade vs export_v18.log:", "OK" if ok else f"FALHOU (esperado {ESPERADO})")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
