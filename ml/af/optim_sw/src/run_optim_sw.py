"""
File: run_optim_sw.py

Title: optim_sw experiment for AFib (FP32 only). Cost of the v18 hardware width constraint.

Runs the v18 training protocol of `ml/af/target_hw/src/train.py` unchanged, varying
only the network width (`AFib_ASIC(channels=...)`) and the seed.

Everything is imported from `train.py` (Config, Protocol, loss, SAM step, EMA, exact BN
recalibration, augmentation, patient-balanced sampler, threshold calibration, metrics)
and from `dsp_pipeline.py` (same split, same DSP chain, ECG2 of the training patients).
`train.py` and the v18 checkpoint are not modified.

`main_variant()` below is a copy of `train.main()` (af-v18) with these differences only,
each marked `[optim_sw]`:
    1. `seed` and `channels` come from the command line (`Config.SEED` is set to the seed).
    2. The `assert total_params == 921` is replaced by recording the parameter count.
    3. Outputs go to `ml/af/optim_sw/runs/<variant>_s<seed>/` instead of
       `ml/af/target_hw/{weights,metrics,images}/<tag>/`.
    4. The final test evaluation runs a single inference pass on the test split
       (after the epoch and tau were selected on validation) and writes `result.json`.
       The test is not used for any choice. No plots or example waveforms are saved.

Usage (from the repository root):
    python ml/af/optim_sw/src/run_optim_sw.py --variant optim_sw_x2 --seed 7
"""

import argparse
import json
import os
import sys
import time

import numpy as np
import torch
from torch.utils.data import DataLoader

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", "..", ".."))
sys.path.insert(0, os.path.join(ROOT, "ml", "af", "target_hw", "src"))

import train as T  # noqa: E402  (v18 training code, used as is)
from model import AFib_ASIC  # noqa: E402
from dsp_pipeline import (  # noqa: E402
    auditar_dataset,
    fetch_inter_patient_data,
    fetch_auxiliary_lead_train_data,
    ECGDataset,
)

VARIANTS = {
    "target_hw": (4, 8, 16),
    "optim_sw_x2": (8, 16, 32),
    "optim_sw_x4": (16, 32, 64),
}


def macs_per_window(channels, length=1500, k=5):
    """Multiply-accumulates per 25 s window with full PyTorch tensors (Conv1d + Linear;
    BN, ReLU, pooling and GAP not counted). For (4, 8, 16) this gives 216 256, the
    value in af_spec.tex (rev. 1.4)."""
    c1, c2, c3 = channels
    l1, l2, l3 = length, length // 3, (length // 3) // 3
    return l1 * c1 * 1 * k + l2 * c2 * c1 * k + l3 * c3 * c2 * k + c3


def main_variant(variant, seed, out_dir, max_epochs=None):
    channels = VARIANTS[variant]
    cfg, proto = T.cfg, T.proto
    cfg.SEED = seed  # [optim_sw] 1
    cfg.VERSION_TAG = f"{variant}_s{seed}"
    if max_epochs is not None:  # timing probe only, never used for reported runs
        cfg.EPOCHS = max_epochs
    t_start = time.time()

    T.seed_everything(cfg.SEED)
    os.makedirs(out_dir, exist_ok=True)  # [optim_sw] 3
    paths = {"metrics": out_dir, "images": out_dir, "weights": out_dir,
             "best_model": os.path.join(out_dir, "afib_model.pth")}

    print(" 1 - Signal Extraction and Strict Inter-Patient Split (Zero Leakage)")
    X_train, y_train, X_val, y_val, X_test, y_test, (id_train, id_val, id_test) = fetch_inter_patient_data(
        cfg.TARGET_FS, cfg.WINDOW_SEC, return_patient_ids=True
    )
    print(f"\nTrain: {len(X_train)} windows | Validation: {len(X_val)} | Test: {len(X_test)}")

    auditar_dataset(X_train, y_train, "Train")
    auditar_dataset(X_val, y_val, "Val")
    auditar_dataset(X_test, y_test, "Test")

    num_afib, num_normal = int(np.sum(y_train == 1)), int(np.sum(y_train == 0))
    total_train = max(1, num_afib + num_normal)
    raw_ratio = (num_normal / max(1, num_afib)) ** cfg.CLASS_WEIGHT_EXP
    norm_factor = total_train / (num_afib * raw_ratio + num_normal * 1.0)
    pos_w, neg_w = float(raw_ratio * norm_factor), float(norm_factor)
    print(f"KL Loss Weights -> AFib: {pos_w:.3f} | Normal: {neg_w:.3f}")

    clean_train_dataset = ECGDataset(X_train, y_train)
    X_pool, y_pool, id_pool = X_train, y_train, id_train
    if proto.USE_AUX_LEAD:
        X_aux, y_aux, id_aux = fetch_auxiliary_lead_train_data(
            cfg.TARGET_FS, cfg.WINDOW_SEC, channel=1, return_ids=True
        )
        auditar_dataset(X_aux, y_aux, "Train ECG2 (aux)")
        X_pool = np.concatenate([X_train, X_aux])
        y_pool = np.concatenate([y_train, y_aux])
        id_pool = np.concatenate([id_train, id_aux])
    train_dataset = ECGDataset(X_pool, y_pool)

    if proto.PATIENT_BALANCE_EXP > 0.0:
        sampler = torch.utils.data.WeightedRandomSampler(
            torch.as_tensor(T.patient_balanced_weights(y_pool, id_pool, proto.PATIENT_BALANCE_EXP)),
            num_samples=len(X_train), replacement=True,
        )
    else:
        sampler = torch.utils.data.RandomSampler(train_dataset, replacement=False, num_samples=len(X_train))
    train_loader = DataLoader(train_dataset, batch_size=cfg.BATCH_SIZE, sampler=sampler, drop_last=True)

    clean_bn_loader = DataLoader(clean_train_dataset, batch_size=cfg.BN_BATCH_SIZE, shuffle=False, drop_last=False)
    val_loader = DataLoader(ECGDataset(X_val, y_val), batch_size=cfg.BN_BATCH_SIZE, shuffle=False)
    test_loader = DataLoader(ECGDataset(X_test, y_test), batch_size=cfg.BN_BATCH_SIZE, shuffle=False)

    print(f"\n 2 - Model {variant} channels={channels} and SAM + AdamW Optimizer")
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    model = AFib_ASIC(dropout_rate=cfg.DROPOUT_RATE, channels=channels).to(device)

    total_params = sum(p.numel() for p in model.parameters() if p.requires_grad)  # [optim_sw] 2
    print(f"Trainable parameters: {total_params} | MACs/window: {macs_per_window(channels)}")

    ema_helper = T.ModelEMA(model, steps_per_epoch=len(train_loader), halflife_epochs=cfg.EMA_HALFLIFE_EPOCHS)
    criterion = T.CalibratedMedicalKLLoss(
        pos_weight=pos_w,
        neg_weight=neg_w,
        smoothing=cfg.LABEL_SMOOTHING,
        max_logit=cfg.MAX_LOGIT_MARGIN,
        logit_reg_weight=cfg.LOGIT_REG_WEIGHT,
    )
    optimizer, scheduler = T.build_decoupled_optimizer_and_scheduler(model)
    early_stopping = T.EarlyStopping(cfg.EARLY_STOP_PATIENCE, cfg.MIN_DELTA, paths["best_model"])

    print(f"\n 3 - Starting training loop for {cfg.EPOCHS} epochs (Friendly-SAM rho={cfg.SAM_RHO})")
    keys = ["loss", "acc", "bal_acc", "gmean", "auc"]
    history = {f"{s}_{k}": [] for s in ("train", "val") for k in keys}
    history.update({"train_loss_online": [], "val_smooth_gmean": [], "val_score": [], "epoch_seconds": []})

    for epoch in range(cfg.EPOCHS):
        t_ep = time.time()
        current_lr = optimizer.param_groups[0]["lr"]
        t_loss_online, _ = T.train_one_epoch_sam(model, train_loader, criterion, optimizer, ema_helper, device)

        eval_model = ema_helper.ema
        T.recalibrate_bn_exact(eval_model, clean_bn_loader, device)

        tr = T.evaluate_split(eval_model, clean_bn_loader, criterion, device, proto.EVAL_THRESHOLD_LOGIT)
        va = T.evaluate_split(eval_model, val_loader, criterion, device, proto.EVAL_THRESHOLD_LOGIT)

        _, v_tau, v_smooth_gmean, v_auc = T.find_optimal_threshold_on_val(eval_model, val_loader, device)
        val_clinical_score = 0.70 * v_smooth_gmean * 100.0 + 0.30 * v_auc * 100.0

        for k in keys:
            history[f"train_{k}"].append(tr[k])
            history[f"val_{k}"].append(va[k])
        history["train_loss_online"].append(t_loss_online)
        history["val_smooth_gmean"].append(v_smooth_gmean)
        history["val_score"].append(val_clinical_score)

        print(
            f"Epoch [{epoch+1:02d}/{cfg.EPOCHS}] | LR: {current_lr:.6f} | "
            f"Loss tr/val: {tr['loss']:.4f}/{va['loss']:.4f} | "
            f"Acc tr/val: {tr['acc']*100:.1f}/{va['acc']*100:.1f}% | "
            f"BalAcc tr/val: {tr['bal_acc']*100:.1f}/{va['bal_acc']*100:.1f}% | "
            f"AUC tr/val: {tr['auc']*100:.2f}/{va['auc']*100:.2f}% | "
            f"Score: {val_clinical_score:.2f} (tau {v_tau:+.2f})"
        )

        scheduler.step()

        early_stopping(val_clinical_score, epoch + 1, eval_model)
        history["epoch_seconds"].append(time.time() - t_ep)
        print(f"   [time] epoch {epoch+1}: {history['epoch_seconds'][-1]:.1f} s", flush=True)
        if early_stopping.early_stop:
            print("\n [Early Stopping] Optimal flat inter-patient minimum reached.")
            break

    with open(os.path.join(out_dir, "training_history.json"), "w") as f:
        json.dump({"best_epoch": early_stopping.best_epoch, **history}, f, indent=1)

    if max_epochs is not None:  # timing probe: stop before any threshold or test evaluation
        print(f"[probe] wall {time.time() - t_start:.1f} s, epoch seconds {history['epoch_seconds']}")
        return None

    print("\n 4 - Threshold calibration on validation, then one test evaluation")
    model.load_state_dict(torch.load(paths["best_model"], map_location=device, weights_only=True))

    best_th, hw_logit_offset, _, _ = T.find_optimal_threshold_on_val(model, val_loader, device)

    # [optim_sw] 4: single test pass after all choices were made on validation.
    _, y_true, test_logits, y_probs, _ = T.collect_inference(model, test_loader, device)
    m_cal = T.compute_clinical_metrics(y_true, y_probs, threshold=best_th)

    _, va_trues, va_logits, _, _ = T.collect_inference(model, val_loader, device)
    val_pp = {}
    for rec in sorted(np.unique(id_val)):
        msk = id_val == rec
        y, p = va_trues[msk], (va_logits[msk] >= hw_logit_offset)
        val_pp[str(rec)] = {
            "n_afib": int((y == 1).sum()), "n_normal": int((y == 0).sum()),
            "sens": float(p[y == 1].mean()) if (y == 1).any() else None,
            "spec": float(1 - p[y == 0].mean()) if (y == 0).any() else None,
        }

    result = {
        "variant": variant, "channels": list(channels), "seed": seed,
        "params": int(total_params), "macs_per_window": macs_per_window(channels),
        "epochs_run": len(history["val_score"]), "best_epoch": int(early_stopping.best_epoch),
        "val_score_S": float(early_stopping.best_metric),
        "tau": float(hw_logit_offset), "threshold_prob": float(best_th),
        "test": {"sens": float(m_cal["sens"]), "spec": float(m_cal["spec"]), "gmean": float(m_cal["gmean"]),
                 "auc": float(m_cal["auc"]), "acc": float(m_cal["acc"]),
                 "tp": int(m_cal["tp"]), "fp": int(m_cal["fp"]), "tn": int(m_cal["tn"]), "fn": int(m_cal["fn"])},
        "val_per_patient_at_tau": val_pp,
        "windows": {"train": int(len(y_train)), "val": int(len(y_val)), "test": int(len(y_test))},
        "wall_seconds": time.time() - t_start,
        "torch": torch.__version__, "threads": torch.get_num_threads(),
        "checkpoint_sha256": __import__("hashlib").sha256(open(paths["best_model"], "rb").read()).hexdigest(),
    }
    with open(os.path.join(out_dir, "result.json"), "w") as f:
        json.dump(result, f, indent=1)
    print(json.dumps({k: result[k] for k in ("variant", "seed", "params", "best_epoch", "val_score_S", "tau", "test")}, indent=1))
    return result


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--variant", required=True, choices=sorted(VARIANTS))
    ap.add_argument("--seed", type=int, required=True)
    ap.add_argument("--out", default=None)
    ap.add_argument("--max-epochs", type=int, default=None, help="timing probe only")
    ap.add_argument("--threads", type=int, default=None)
    a = ap.parse_args()
    if a.threads:
        torch.set_num_threads(a.threads)
    out = a.out or os.path.join(ROOT, "ml", "af", "optim_sw", "runs", f"{a.variant}_s{a.seed}")
    if a.max_epochs is None and os.path.exists(os.path.join(out, "result.json")):
        sys.exit(f"refusing to overwrite {out}/result.json")
    main_variant(a.variant, a.seed, out, a.max_epochs)
