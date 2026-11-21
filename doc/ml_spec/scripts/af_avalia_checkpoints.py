"""Avalia checkpoints da FA no protocolo "apples-to-apples" do train.py (somente leitura).

Para cada checkpoint: limiar τ recalibrado na validação (`find_optimal_threshold_on_val`
do train.py), e `evaluate_split` (modelo em eval(), ECG1 limpo, mesma perda) em treino,
validação e teste com z >= 0; tabelas por paciente com z >= τ (`per_patient_report`).
Não treina nem grava nada fora de doc/ml_spec. Controle: v18 e v18b devem reproduzir
o bloco "Golden epoch" e as tabelas por paciente de metrics/<tag>/medical_metrics.txt.
Uso (da raiz do repo): <python> doc/ml_spec/scripts/af_avalia_checkpoints.py > doc/ml_spec/dados/af_avalia_checkpoints.txt
"""
import os, sys
import numpy as np
import torch
from torch.utils.data import DataLoader

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
SRC = os.path.join(ROOT, "ml", "af", "target_hw", "src")
sys.path.insert(0, SRC)
import train as T  # noqa: E402
from dsp_pipeline import fetch_inter_patient_data  # noqa: E402
from model import AFib_ASIC  # noqa: E402

TAGS = ["v18_DualLead_ApplesToApples", "v18b_DualLead_FlipBalance",
        "v17b_TapeOutCandidate", "v17_TapeOutCandidate_SAM_CleanDSP_60HzASIC"]


def main():
    T.seed_everything(T.cfg.SEED)
    Xtr, ytr, Xva, yva, Xte, yte, (idtr, idva, idte) = fetch_inter_patient_data(
        T.cfg.TARGET_FS, T.cfg.WINDOW_SEC, return_patient_ids=True)
    na, nn = int(np.sum(ytr == 1)), int(np.sum(ytr == 0))
    raw = (nn / max(1, na)) ** T.cfg.CLASS_WEIGHT_EXP
    nf = (na + nn) / (na * raw + nn)
    crit = T.CalibratedMedicalKLLoss(pos_weight=float(raw * nf), neg_weight=float(nf),
                                     smoothing=T.cfg.LABEL_SMOOTHING, max_logit=T.cfg.MAX_LOGIT_MARGIN,
                                     logit_reg_weight=T.cfg.LOGIT_REG_WEIGHT)
    bs = T.cfg.BN_BATCH_SIZE
    L = {k: DataLoader(T.ECGDataset(X, y), batch_size=bs, shuffle=False)
         for k, X, y in (("Train", Xtr, ytr), ("Val", Xva, yva), ("Test", Xte, yte))}
    dev = torch.device("cpu")
    print(f"# pesos KL: AFib {raw*nf:.3f} | Normal {nf:.3f}; janelas treino/val/teste {len(ytr)}/{len(yva)}/{len(yte)}")
    for tag in TAGS:
        p = os.path.join(ROOT, "ml", "af", "target_hw", "weights", tag, "afib_golden_model.pth")
        m = AFib_ASIC(dropout_rate=T.cfg.DROPOUT_RATE).to(dev)
        m.load_state_dict(torch.load(p, map_location=dev, weights_only=True))
        m.eval()
        th, tau, _, _ = T.find_optimal_threshold_on_val(m, L["Val"], dev)
        print(f"\n=== {tag}\n τ = {tau:+.4f} (prob {th:.3f})")
        print(f"{'Split':>6} {'Loss':>8} {'Acc':>7} {'BalAcc':>7} {'AUC':>7}   (z >= 0)")
        res = {}
        for k in ("Train", "Val", "Test"):
            r = T.evaluate_split(m, L[k], crit, dev, 0.0)
            res[k] = r
            print(f"{k:>6} {r['loss']:8.4f} {r['acc']*100:7.2f} {r['bal_acc']*100:7.2f} {r['auc']*100:7.2f}")
        print(T.per_patient_report(res["Val"]["trues"], res["Val"]["logits"], idva, tau, "Per-patient VALIDATION"))
        print(T.per_patient_report(res["Test"]["trues"], res["Test"]["logits"], idte, tau, "Per-patient TEST"))
        sys.stdout.flush()


if __name__ == "__main__":
    main()
