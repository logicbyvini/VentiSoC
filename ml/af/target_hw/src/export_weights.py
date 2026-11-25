r"""
File: export_weights.py

Title: Sign-Off PTQ INT8 Exporter, Analytical 21-Bit Overflow Prover & Golden Vector Generator

Author: Vinícius Eduardo Lopes da Silva

Topic: Post-Training Quantization (PTQ) & Bit-True RTL Verification
    Implements the offline Batch Normalization folding, symmetric INT8
    quantization, analytical 21-bit accumulator overflow verification,
    SystemVerilog parameter header generation (`afib_params.svh`), and UVM
    test-vector export (`$readmemh` hex format) for the `AFIB_ASIC_MICRO_`
    1D-CNN accelerator (TSMC 65nm LP target).

    - *Algebraic BatchNorm Folding*: Fuses `BatchNorm1d` parameters (`gamma`,
      `beta`, `running_mean`, `running_var`, `eps`) into the preceding `Conv1d`
      weights ($W_{fold}$) and biases ($b_{fold}$) in IEEE 754 `float64`.
    - *Zero-Overhead Round-to-Nearest Requantization*: Embeds $+2^{\text{shift}-1}$
      (Half-LSB) directly into the 21-bit integer biases so that hardware
      arithmetic right shifts (`>>>`) perform round-to-nearest-integer without
      additional adder logic.
    - *Formal 21-Bit Overflow Proof (`F4` SVA)*: `compute_adversarial_acc_bounds`
      proves mathematically that no input sequence within `[-128, 127]` (Layer 1)
      or `[0, 127]` (Layers 2 and 3) can overflow `logic signed [20:0]`
      (`[-1,048,576, +1,048,575]`).
    - *GAP + FC Fusion & Frozen Clinical Calibration*: Replaces division by
      $N_{spatial}=55$ with `>> 6` (division by 64), compensates `scale_gap` by
      $64/55$, and absorbs both Empirical Bias Correction (Nagel et al., ICCV
      2019) and the validation-calibrated threshold `hw_logit_offset` (`tau`)
      strictly from `X_train`/`X_val` without touching `X_test`.
    - *Verification Artifacts (Spec Rev. 1.2 / vPlan Rev. 2.0)*: via
      `afib_golden.py`, emits `afib_params.svh` with `AFIB_PARAM_HASH32`,
      `afib_params.h` for the DPI-C reference model, and per-window checkpoint
      vectors (CP0..CP9) for balanced and decision-boundary windows, plus a
      `manifest.json`. A NumPy bit-true model cross-checks
      `simulate_asic_bit_true` on the whole test set before anything is exported.

See Also:
    - `afib_golden.py`: NumPy golden model, parameter hash and artifact writers.
    - `afib_ref_model.c`: DPI-C reference model compiled against `afib_params.h`.
    - `dsp_pipeline.py`: 60 Hz ECG preprocessing and inter-patient dataset split.
    - `model.py`: `AFib_ASIC` 1D-CNN architecture (921 trainable parameters).
    - `train.py`: Friendly-SAM training and Bayesian James-Stein calibration.
"""

import os
import math
import argparse
import numpy as np
import torch
import torch.nn.functional as F
from torch.utils.data import DataLoader
from sklearn.metrics import (
    confusion_matrix,
    f1_score,
    accuracy_score,
    recall_score,
    roc_auc_score,
)

from model import AFib_ASIC
from dsp_pipeline import fetch_inter_patient_data, ECGDataset
import afib_golden as ag


r"""
Group: Hardware & Calibration Constants
    VERSION_TAG (str): Frozen experiment tag matching `train.py`.
    TARGET_FS (int): Target ECG sampling frequency in Hz (`60`).
    WINDOW_SEC (int): Window duration in seconds (`25`).
    CALIB_MAX_LOGIT (float): Grid-search bound `[-0.65, +0.65]` for `tau`.
    CALIB_INTER_SIGMA (float): Smoothness width of the Bayesian clinical kernel (`0.45`).
    CALIB_SHRINKAGE (float): James-Stein shrinkage factor toward `z = 0` (`0.65`).
    SHIFT_GAP (int): Right-shift bit count (`6`, $2^6 = 64 \ge 55$) mapping GAP sum to `[0, 109]`.
    ACC_MIN_21B (int): Minimum signed 21-bit integer (`-1,048,576`).
    ACC_MAX_21B (int): Maximum signed 21-bit integer (`+1,048,575`).
    NUM_TB_VECTORS (int): Number of balanced test windows exported for UVM (`32`).
    NUM_BOUNDARY_VECTORS (int): Extra windows with the smallest |logit| (`16`, vPlan TP17).
"""
VERSION_TAG = "v17b_TapeOutCandidate"
TARGET_FS = 60
WINDOW_SEC = 25

CALIB_MAX_LOGIT = 0.65
CALIB_INTER_SIGMA = 0.45
CALIB_SHRINKAGE = 0.65

SHIFT_GAP = 6
ACC_MIN_21B = -(1 << 20)
ACC_MAX_21B = (1 << 20) - 1
NUM_TB_VECTORS = 32
NUM_BOUNDARY_VECTORS = 16


def compute_clinical_metrics(y_true, y_probs, threshold=0.50):
    """
    Function: compute_clinical_metrics

    Computes clinical diagnostic metrics (Accuracy, F1-Score, Sensitivity,
    Specificity, G-Mean, ROC-AUC, and Confusion Matrix counts) for sign-off
    comparison between the FP32 Golden Model and the bit-true INT8 ASIC model.

    Parameters:
        y_true (np.ndarray | list): Ground-truth binary labels (`0` Normal, `1` AFib).
        y_probs (np.ndarray | list): Predicted probabilities or binary hardware outputs.
        threshold (float, optional): Classification decision threshold. Defaults to `0.50`.

    Returns:
        dict[str, float | int | np.ndarray]: Dictionary containing `"acc"`, `"f1"`,
            `"sens"`, `"spec"`, `"gmean"`, `"auc"`, `"tp"`, `"fp"`, `"tn"`, `"fn"`,
            and `"preds"`.
    """
    y_true = np.asarray(y_true).flatten()
    y_probs = np.asarray(y_probs).flatten()
    y_pred = (y_probs > threshold).astype(np.float32)

    tn, fp, fn, tp = confusion_matrix(y_true, y_pred, labels=[0, 1]).ravel()
    sens = recall_score(y_true, y_pred, pos_label=1, zero_division=0)
    spec = tn / max(1, (tn + fp))
    gmean = float(np.sqrt(sens * spec))
    f1 = f1_score(y_true, y_pred, zero_division=0)
    acc = accuracy_score(y_true, y_pred)
    auc = roc_auc_score(y_true, y_probs) if len(np.unique(y_true)) > 1 else 0.5

    return {
        "acc": acc, "f1": f1, "sens": sens, "spec": spec,
        "gmean": gmean, "auc": auc, "tp": tp, "fp": fp, "tn": tn, "fn": fn, "preds": y_pred,
    }


@torch.no_grad()
def find_optimal_threshold_on_val(model, val_loader, device):
    """
    Function: find_optimal_threshold_on_val

    Reproduces the exact Bayesian calibration with James-Stein shrinkage on
    `X_val` (identical to `train.py`) to recover `best_th` and `shrunk_tau`
    without data leakage from `X_test`.

    Parameters:
        model (torch.nn.Module): Loaded FP32 Golden Model in `eval()` mode.
        val_loader (DataLoader): Validation set DataLoader.
        device (torch.device): Execution device (`cpu` or `cuda`).

    Returns:
        tuple[float, float, float]: `(best_th, shrunk_tau, val_auc)`.
    """
    model.eval()
    val_trues, val_logits = [], []
    for inputs, labels in val_loader:
        outputs = model(inputs.to(device))
        val_trues.extend(labels.view(-1).cpu().numpy())
        val_logits.extend(outputs.view(-1).cpu().numpy())

    val_trues = np.asarray(val_trues)
    val_logits = np.asarray(val_logits, dtype=np.float64)
    val_probs = 1.0 / (1.0 + np.exp(-np.clip(val_logits, -30.0, 30.0)))

    pos_logits = val_logits[val_trues == 1]
    neg_logits = val_logits[val_trues == 0]
    val_auc = roc_auc_score(val_trues, val_probs) if len(np.unique(val_trues)) > 1 else 0.5

    best_raw_tau = 0.0
    best_obj = -1e9
    s = CALIB_INTER_SIGMA

    for tau in np.linspace(-CALIB_MAX_LOGIT, CALIB_MAX_LOGIT, 261):
        smooth_sens = float(np.mean(1.0 / (1.0 + np.exp(-np.clip((pos_logits - tau) / s, -25.0, 25.0)))))
        smooth_spec = float(np.mean(1.0 / (1.0 + np.exp(-np.clip((tau - neg_logits) / s, -25.0, 25.0)))))
        smooth_gmean = float(np.sqrt(smooth_sens * smooth_spec))

        sens_deficit = max(0.0, smooth_spec - smooth_sens)
        balance_gap = abs(smooth_sens - smooth_spec)
        prior_reg = 0.08 * (tau ** 2)

        obj = smooth_gmean - 0.025 * balance_gap - 0.06 * sens_deficit - prior_reg
        if obj > best_obj:
            best_obj = obj
            best_raw_tau = float(tau)

    shrunk_tau = float(CALIB_SHRINKAGE * best_raw_tau)
    best_th = float(1.0 / (1.0 + np.exp(-shrunk_tau)))
    return best_th, shrunk_tau, float(val_auc)


def fold_conv_bn(conv_layer, bn_layer):
    r"""
    Function: fold_conv_bn

    Algebraically fuses a `BatchNorm1d` layer into its preceding `Conv1d`
    weights and biases per Equations (3) and (4) of `afib_asic_micro_spec.tex`:
        - $W_{fold} = \frac{\gamma}{\sqrt{\sigma^2 + \epsilon}} W_{conv}$
        - $b_{fold} = \frac{\gamma (b_{conv} - \mu)}{\sqrt{\sigma^2 + \epsilon}} + \beta$

    Parameters:
        conv_layer (torch.nn.Conv1d): Trained 1D convolutional layer.
        bn_layer (torch.nn.BatchNorm1d): Corresponding recalibrated BatchNorm layer.

    Returns:
        tuple[np.ndarray, np.ndarray]: `(w_fold, b_fold)` in `np.float64`.
    """
    w_conv = conv_layer.weight.detach().cpu().numpy().astype(np.float64)
    b_conv = conv_layer.bias.detach().cpu().numpy().astype(np.float64)

    gamma = bn_layer.weight.detach().cpu().numpy().astype(np.float64)
    beta = bn_layer.bias.detach().cpu().numpy().astype(np.float64)
    mean = bn_layer.running_mean.detach().cpu().numpy().astype(np.float64)
    var = bn_layer.running_var.detach().cpu().numpy().astype(np.float64)
    eps = bn_layer.eps

    inv_std = gamma / np.sqrt(var + eps)
    w_fold = w_conv * inv_std.reshape(-1, 1, 1)
    b_fold = (b_conv - mean) * inv_std + beta
    return w_fold, b_fold


def compute_adversarial_acc_bounds(w_int8, b_int21, x_min, x_max):
    """
    Function: compute_adversarial_acc_bounds

    Computes the exact mathematical worst-case minimum and maximum accumulator
    values (`mac + b`) across all possible adversarial input vectors bounded by
    `[x_min, x_max]`. Guarantees formal compliance with SVA assertion `F4`
    (`logic signed [20:0]`).

    Parameters:
        w_int8 (np.ndarray): Quantized INT8 convolutional weights `[C_out, C_in, K]`.
        b_int21 (np.ndarray): Quantized 21-bit biases `[C_out]`.
        x_min (int): Minimum possible input activation (`-128` for Layer 1; `0` post-ReLU).
        x_max (int): Maximum possible input activation (`127`).

    Returns:
        tuple[int, int]: `(worst_case_min, worst_case_max)` across all output channels.
    """
    w = w_int8.astype(np.int64)
    b = b_int21.astype(np.int64)
    p1 = w * int(x_min)
    p2 = w * int(x_max)
    max_prod = np.maximum(p1, p2).sum(axis=(1, 2))
    min_prod = np.minimum(p1, p2).sum(axis=(1, 2))
    return int(np.min(b + min_prod)), int(np.max(b + max_prod))


def quantize_conv_layer_bit_true(name, x_int8_calib, scale_in, w_fold, b_fold, is_first_layer=False):
    """
    Function: quantize_conv_layer_bit_true

    Quantizes a folded `Conv1d + BatchNorm1d` block to INT8 weights and 21-bit
    biases while selecting the optimal arithmetic right-shift (`SHIFT`) that
    minimizes post-ReLU Mean Squared Error (MSE) on `X_train` calibration data.

    Key Hardware Features:
        1. Enforces analytical 21-bit anti-overflow bounds (`[ACC_MIN_21B, ACC_MAX_21B]`).
        2. Pre-adds Half-LSB (`1 << (shift - 1)`) to `b_cand` so RTL `>>>`
           executes round-to-nearest-integer with zero gate overhead.
        3. Propagates exact power-of-two output scale (`scale_acc * 2**best_shift`).

    Parameters:
        name (str): Layer identifier for console logging (e.g., `"CONV1"`).
        x_int8_calib (torch.Tensor): Integer calibration activations `[N, C_in, L_in]`.
        scale_in (float): Input activation quantization scale.
        w_fold (np.ndarray): Folded FP64 convolutional weights.
        b_fold (np.ndarray): Folded FP64 convolutional biases.
        is_first_layer (bool, optional): `True` if input is signed `[-128, 127]`,
            `False` if post-ReLU `[0, 127]`. Defaults to `False`.

    Returns:
        tuple: `(w_int8, best_b_int21, best_shift, scale_out_exact, pooled_int8)`.
    """
    x_min_bound = -128 if is_first_layer else 0
    x_max_bound = 127

    max_w = float(np.max(np.abs(w_fold)))
    scale_w = max_w / 127.0

    for _ in range(10):
        w_int8 = np.clip(np.round(w_fold / scale_w), -127, 127).astype(np.int8)
        scale_acc = scale_in * scale_w
        b_raw = np.round(b_fold / scale_acc)
        b_test = np.clip(b_raw, ACC_MIN_21B, ACC_MAX_21B).astype(np.int32)
        wc_min, wc_max = compute_adversarial_acc_bounds(w_int8, b_test, x_min_bound, x_max_bound)
        if np.all(np.abs(b_raw) <= ACC_MAX_21B - 4096) and wc_min >= ACC_MIN_21B + 4096 and wc_max <= ACC_MAX_21B - 4096:
            break
        scale_w *= 1.15

    w_t = torch.tensor(w_int8, dtype=torch.float64)
    mac_sum = F.conv1d(x_int8_calib.to(torch.float64), w_t, stride=1, padding=2).round().to(torch.int64)

    x_float_approx = x_int8_calib.to(torch.float64) * scale_in
    ref_float_relu = F.relu(
        F.conv1d(x_float_approx, torch.tensor(w_fold), torch.tensor(b_fold), stride=1, padding=2)
    )

    p9995 = float(np.percentile(ref_float_relu.numpy(), 99.95))
    ideal_scale_out = max(1e-8, p9995 / 127.0)
    center_shift = max(0, int(round(math.log2(ideal_scale_out / scale_acc))))

    best_shift = center_shift
    best_b_int21 = None
    best_mse = float("inf")

    for s_cand in range(max(0, center_shift - 2), min(16, center_shift + 4)):
        half_lsb = (1 << (s_cand - 1)) if s_cand > 0 else 0
        b_cand = np.round(b_fold / scale_acc) + half_lsb
        if np.any(b_cand < ACC_MIN_21B) or np.any(b_cand > ACC_MAX_21B):
            continue
        b_cand_i32 = b_cand.astype(np.int32)

        wc_min_c, wc_max_c = compute_adversarial_acc_bounds(w_int8, b_cand_i32, x_min_bound, x_max_bound)
        if wc_min_c < ACC_MIN_21B or wc_max_c > ACC_MAX_21B:
            continue

        b_t = torch.tensor(b_cand_i32, dtype=torch.int64).view(1, -1, 1)
        acc_cand = mac_sum + b_t
        req_cand = torch.clamp(acc_cand >> s_cand, 0, 127)
        scale_cand = scale_acc * (2.0 ** s_cand)

        mse = float(((req_cand.to(torch.float64) * scale_cand - ref_float_relu) ** 2).mean().item())
        if mse < best_mse:
            best_mse = mse
            best_shift = s_cand
            best_b_int21 = b_cand_i32

    assert best_b_int21 is not None, f"Falha ao encontrar SHIFT seguro em 21 bits para {name}!"

    b_final_t = torch.tensor(best_b_int21, dtype=torch.int64).view(1, -1, 1)
    acc_final = mac_sum + b_final_t
    wc_min_f, wc_max_f = compute_adversarial_acc_bounds(w_int8, best_b_int21, x_min_bound, x_max_bound)
    obs_min, obs_max = int(acc_final.min().item()), int(acc_final.max().item())

    scale_out_exact = scale_acc * (2.0 ** best_shift)
    relu_int8 = torch.clamp(acc_final >> best_shift, 0, 127)
    pooled_int8 = F.max_pool1d(relu_int8.to(torch.float64), kernel_size=3, stride=3).to(torch.int64)

    bits_wc = math.ceil(math.log2(max(abs(wc_min_f), abs(wc_max_f), 1) + 1)) + 1
    print(
        f"   [{name}] SHIFT: {best_shift:2d} | Scale_Out: {scale_out_exact:.6f} | "
        f"Obs Acc: [{obs_min:7d}, {obs_max:7d}] | Worst-Case UVM: [{wc_min_f:8d}, {wc_max_f:8d}] ({bits_wc}/21 bits)"
    )

    return w_int8, best_b_int21, best_shift, scale_out_exact, pooled_int8


def simulate_asic_bit_true(X_float, scale_x, params):
    """
    Function: simulate_asic_bit_true

    Executes bit-true integer inference replicating the exact SystemVerilog
    datapath of `afib_target_top` (`8x8 -> 21-bit` Folded MAC, `>>>` shifts,
    `MaxPool1d(3, 3)`, `GAP >> 6`, and `pred_out = ~acc_fc[20]`).

    Parameters:
        X_float (np.ndarray): Z-score normalized ECG windows `[N, 1500]`.
        scale_x (float): Input INT8 quantization scale.
        params (dict): Dictionary of quantized weights, 21-bit biases, and shifts.

    Returns:
        tuple[np.ndarray, np.ndarray, np.ndarray]: `(preds_hw, acc_fc_np, x_q)`.
    """
    x_q = np.clip(np.round(X_float / scale_x), -128, 127).astype(np.int64)
    h = torch.tensor(x_q, dtype=torch.int64).unsqueeze(1)

    for idx in (1, 2, 3):
        w = torch.tensor(params[f"w{idx}"], dtype=torch.float64)
        b = torch.tensor(params[f"b{idx}"], dtype=torch.int64).view(1, -1, 1)
        shift = params[f"shift{idx}"]

        mac = F.conv1d(h.to(torch.float64), w, stride=1, padding=2).round().to(torch.int64)
        acc = mac + b
        assert acc.min().item() >= ACC_MIN_21B and acc.max().item() <= ACC_MAX_21B, f"Overflow em Conv{idx}!"

        h_relu = torch.clamp(acc >> shift, 0, 127)
        h = F.max_pool1d(h_relu.to(torch.float64), kernel_size=3, stride=3).to(torch.int64)

    assert h.shape[-1] == 55, f"Dimensão espacial incorreta no GAP: {h.shape[-1]}"
    gap_sum = h.sum(dim=-1)
    gap_int8 = torch.clamp(gap_sum >> SHIFT_GAP, 0, 127)

    w_fc = torch.tensor(params["w_fc"], dtype=torch.int64).view(1, 16)
    acc_fc = (gap_int8 * w_fc).sum(dim=-1) + int(params["b_fc"])
    assert acc_fc.min().item() >= ACC_MIN_21B and acc_fc.max().item() <= ACC_MAX_21B, "Overflow em FC!"

    acc_fc_np = acc_fc.numpy()
    preds_hw = (acc_fc_np >= 0).astype(np.float32)
    return preds_hw, acc_fc_np, x_q


# SV literal helpers live in afib_golden (single implementation); aliases kept for compatibility.
sv_lit = ag.sv_lit
format_3d_sv_array = ag.format_3d_sv_array


def write_svh_header(filepath, scale_x, max_val_x, hw_logit_offset, params):
    """
    Function: write_svh_header

    Generates the synthesis-ready `afib_params.svh` (same layout as before) and
    the matching C header `afib_params.h` in the same directory. Both carry the
    parameter hash `AFIB_PARAM_HASH32`.

    Parameters:
        filepath (str): Target output path for `afib_params.svh`.
        scale_x (float): Input quantization scale factor.
        max_val_x (float): 99.95th percentile input clipping magnitude.
        hw_logit_offset (float): Calibrated logit threshold `tau`.
        params (dict): Quantized weights, biases, and shifts dictionary.

    Returns:
        tuple[str, int]: `(sha256_hex, hash32)` of the exported parameters.
    """
    sha, h32 = ag.write_svh_header(filepath, params, VERSION_TAG, scale_x, max_val_x, hw_logit_offset)
    c_path = os.path.join(os.path.dirname(filepath), "afib_params.h")
    sha_c, _ = ag.write_c_header(c_path, params, VERSION_TAG)
    assert sha == sha_c
    return sha, h32


def export_uvm_test_vectors(tb_dir, x_q_test, y_test, acc_fc_hw, params, scale_x,
                            n_balanced=NUM_TB_VECTORS, n_boundary=NUM_BOUNDARY_VECTORS):
    """
    Function: export_uvm_test_vectors

    Exports `$readmemh` vectors for UVM (Features F8, F7/TP17) and NEORV32
    bring-up: per-window CP0..CP9 directories, `manifest.json`,
    `windows.list`, and the legacy `stimulus_ecg_int8.hex` /
    `expected_outputs.hex`.

    Parameters:
        tb_dir (str): Output directory for vector files.
        x_q_test (np.ndarray): Quantized INT8 test windows `[N, 1500]`.
        y_test (np.ndarray): Ground-truth binary test labels `[N]`.
        acc_fc_hw (np.ndarray): Bit-true 21-bit logits `[N]` (used for boundary mining).
        params (dict): Quantized weights, biases, and shifts.
        scale_x (float): Input quantization scale (recorded in the manifest).
        n_balanced (int, optional): Balanced windows (half per class).
        n_boundary (int, optional): Windows with the smallest |logit|.

    Returns:
        dict: Manifest written to `tb_dir/manifest.json`.
    """
    selection = ag.select_windows(y_test, acc_fc_hw, n_balanced=n_balanced, n_boundary=n_boundary)
    manifest = ag.write_test_vectors(tb_dir, x_q_test, y_test, selection, params, VERSION_TAG, scale_x=scale_x)
    boundary = [w["logit"] for w in manifest["windows"] if w["tag"] == "boundary"]
    print(f"   [UVM Vectors] {manifest['num_windows']} janelas exportadas em: {tb_dir} "
          f"({n_balanced} balanceadas + {len(boundary)} de fronteira, logits {boundary[:6]}...)")
    print(f"   [UVM Vectors] Hash dos parâmetros: {manifest['param_hash32']} | Formato v{manifest['format_version']}")
    return manifest


def main():
    """
    Function: main

    Executes the complete PTQ INT8 export and bit-true verification workflow:
        1. Loads the frozen `afib_golden_model.pth` (921 parameters).
        2. Recomputes the validation threshold `hw_logit_offset` on `X_val`.
        3. Folds BatchNorm and quantizes `CONV1`..`CONV3` and `GAP+FC` using
           only `X_train` calibration windows, proving 21-bit overflow safety.
        4. Writes `afib_params.svh` and evaluates bit-true agreement on `X_test`.
        5. Exports hexadecimal UVM/NEORV32 test vectors.
    """
    global VERSION_TAG
    parser = argparse.ArgumentParser(description="AFib_ASIC PTQ export and verification artifacts")
    parser.add_argument("--num-vectors", type=int, default=NUM_TB_VECTORS, help="balanced windows (half per class)")
    parser.add_argument("--num-boundary", type=int, default=NUM_BOUNDARY_VECTORS, help="windows with smallest |logit|")
    parser.add_argument("--version-tag", default=None,
                        help=f"experiment tag under ../weights/ (default: VERSION_TAG = {VERSION_TAG})")
    parser.add_argument("--out-dir", default=None,
                        help="directory for afib_params.svh/.h and tb_vectors/ (default: this script's folder)")
    args = parser.parse_args()

    # Optional overrides; without arguments the behaviour is unchanged. VERSION_TAG is a module
    # global read by write_svh_header / export_uvm_test_vectors, so it is rebound here.
    if args.version_tag:
        VERSION_TAG = args.version_tag

    current_dir = os.path.dirname(os.path.abspath(__file__))
    out_dir = os.path.abspath(args.out_dir) if args.out_dir else current_dir
    os.makedirs(out_dir, exist_ok=True)
    weights_path = os.path.abspath(os.path.join(current_dir, "..", "weights", VERSION_TAG, "afib_golden_model.pth"))
    svh_out_path = os.path.join(out_dir, "afib_params.svh")
    tb_vec_dir = os.path.join(out_dir, "tb_vectors")

    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    print(f"1. Carregando Golden Model FP32: {weights_path}")
    model = AFib_ASIC().to(device)
    model.load_state_dict(torch.load(weights_path, map_location=device, weights_only=True))
    model.eval()

    total_params = sum(p.numel() for p in model.parameters() if p.requires_grad)
    assert total_params == 921, f"Violação de arquitetura: esperado 921 parâmetros, encontrado {total_params}."

    print("\n2. Carregando partições Inter-Paciente (60Hz, 25s = 1500 amostras)...")
    X_train, y_train, X_val, y_val, X_test, y_test = fetch_inter_patient_data(
        target_fs=TARGET_FS, window_sec=WINDOW_SEC
    )

    val_loader = DataLoader(ECGDataset(X_val, y_val), batch_size=256, shuffle=False)
    best_th, hw_logit_offset, _ = find_optimal_threshold_on_val(model, val_loader, device)
    print(f"\n   [Threshold Clínico] Prob: {best_th:.4f} | Logit Offset (tau): {hw_logit_offset:+.4f}")

    max_val_x = float(np.percentile(np.abs(X_train), 99.95))
    scale_x = max_val_x / 127.0
    print(f"   [Quantização Entrada] Clip Z-Score: +/-{max_val_x:.4f} | Scale_X: {scale_x:.6f}")

    rng = np.random.default_rng(42)
    calib_idx = rng.choice(len(X_train), size=min(2048, len(X_train)), replace=False)
    X_calib_float = X_train[calib_idx]
    x_calib_int8 = torch.tensor(
        np.clip(np.round(X_calib_float / scale_x), -128, 127), dtype=torch.int64
    ).unsqueeze(1)

    print("\n3. Folding (Conv+BN) e Quantização PTQ com Prova Formal Anti-Overflow (21-bit):")
    w1_f, b1_f = fold_conv_bn(model.conv1, model.bn1)
    w2_f, b2_f = fold_conv_bn(model.conv2, model.bn2)
    w3_f, b3_f = fold_conv_bn(model.conv3, model.bn3)

    w1_q, b1_q, sh1, s_out1, h1 = quantize_conv_layer_bit_true(
        "CONV1", x_calib_int8, scale_x, w1_f, b1_f, is_first_layer=True
    )
    w2_q, b2_q, sh2, s_out2, h2 = quantize_conv_layer_bit_true(
        "CONV2", h1, s_out1, w2_f, b2_f, is_first_layer=False
    )
    w3_q, b3_q, sh3, s_out3, h3 = quantize_conv_layer_bit_true(
        "CONV3", h2, s_out2, w3_f, b3_f, is_first_layer=False
    )

    # 4. GAP + FC Fusion + Empirical Bias Correction (Nagel et al., ICCV 2019) + Clinical Offset
    n_spatial = h3.shape[-1]  # 55
    scale_gap = s_out3 * ((2.0 ** SHIFT_GAP) / float(n_spatial))

    w_fc_float = model.fc.weight.detach().cpu().numpy().astype(np.float64).flatten()
    scale_w_fc = float(np.max(np.abs(w_fc_float))) / 127.0
    w_fc_q = np.clip(np.round(w_fc_float / scale_w_fc), -127, 127).astype(np.int8)
    scale_acc_fc = scale_gap * scale_w_fc

    gap_int8_calib = torch.clamp(h3.sum(dim=-1) >> SHIFT_GAP, 0, 127)
    mac_fc_calib_float = (
        (gap_int8_calib * torch.tensor(w_fc_q, dtype=torch.int64).view(1, 16)).sum(dim=-1).numpy()
        * scale_acc_fc
    )
    with torch.no_grad():
        z_fp32_calib = []
        calib_loader = DataLoader(ECGDataset(X_calib_float, np.zeros(len(X_calib_float))), batch_size=256, shuffle=False)
        for bx, _ in calib_loader:
            z_fp32_calib.extend(model(bx.to(device)).view(-1).cpu().numpy())
        z_fp32_calib = np.asarray(z_fp32_calib, dtype=np.float64)

    b_fc_corrected_float = float(np.mean((z_fp32_calib - hw_logit_offset) - mac_fc_calib_float))
    b_fc_q = int(np.clip(round(b_fc_corrected_float / scale_acc_fc), ACC_MIN_21B, ACC_MAX_21B))

    fc_wc_max = b_fc_q + 109 * int(np.sum(w_fc_q[w_fc_q > 0]))
    fc_wc_min = b_fc_q + 109 * int(np.sum(w_fc_q[w_fc_q < 0]))
    assert fc_wc_min >= ACC_MIN_21B and fc_wc_max <= ACC_MAX_21B, "Overflow analítico na FC!"
    print(
        f"   [GAP+FC] Scale_GAP: {scale_gap:.6f} | B_FC (21b): {b_fc_q} | "
        f"Worst-Case UVM: [{fc_wc_min:8d}, {fc_wc_max:8d}]"
    )

    params = {
        "w1": w1_q, "b1": b1_q, "shift1": sh1,
        "w2": w2_q, "b2": b2_q, "shift2": sh2,
        "w3": w3_q, "b3": b3_q, "shift3": sh3,
        "w_fc": w_fc_q, "b_fc": b_fc_q,
    }

    ag.check_param_ranges(params)   # vPlan TP21: ranges and 21-bit adversarial bounds
    param_sha, param_h32 = write_svh_header(svh_out_path, scale_x, max_val_x, hw_logit_offset, params)
    print(f"\n4. Arquivo RTL gerado com sucesso (IEEE 1800-2017 compliant): {svh_out_path}")
    print(f"   [Parâmetros] afib_params.h gerado | AFIB_PARAM_HASH32 = {param_h32:08X} | SHA-256 {param_sha[:16]}...")

    print("\n5. Sign-Off Final no Conjunto de TESTE CEGO (5 Pacientes Inéditos):")
    with torch.no_grad():
        logits_fp32 = []
        test_loader = DataLoader(ECGDataset(X_test, y_test), batch_size=256, shuffle=False)
        for bx, _ in test_loader:
            logits_fp32.extend(model(bx.to(device)).view(-1).cpu().numpy())
        logits_fp32 = np.asarray(logits_fp32, dtype=np.float64)
        probs_fp32 = 1.0 / (1.0 + np.exp(-np.clip(logits_fp32, -30.0, 30.0)))

    preds_hw, acc_fc_hw, x_q_test = simulate_asic_bit_true(X_test, scale_x, params)

    # Cross-check: the two golden implementations must agree bit-exactly on the whole test set.
    ref_np = ag.bit_true_forward(x_q_test, params)
    if not (np.array_equal(ref_np["acc_fc"], np.asarray(acc_fc_hw, dtype=np.int64))
            and np.array_equal(ref_np["pred"], np.asarray(preds_hw).astype(np.uint8))):
        raise RuntimeError("Golden models diverge: simulate_asic_bit_true != afib_golden.bit_true_forward")
    print(f"   [Golden Cross-Check] PyTorch x NumPy bit-true: {len(acc_fc_hw)} logits idênticos")
    probs_hw_proxy = 1.0 / (1.0 + np.exp(-np.clip(acc_fc_hw * scale_acc_fc, -30.0, 30.0)))

    m_fp32 = compute_clinical_metrics(y_test, probs_fp32, threshold=best_th)
    m_asic = compute_clinical_metrics(y_test, preds_hw, threshold=0.50)
    m_asic["auc"] = roc_auc_score(y_test, probs_hw_proxy)
    agreement = float(np.mean(m_fp32["preds"] == preds_hw) * 100.0)

    print(f"   [PyTorch FP32] G-Mean: {m_fp32['gmean']*100:.2f}% | Sens: {m_fp32['sens']*100:.2f}% | "
          f"Spec: {m_fp32['spec']*100:.2f}% | F1: {m_fp32['f1']*100:.2f}% | AUC: {m_fp32['auc']*100:.2f}%")
    print(f"   [ASIC INT8   ] G-Mean: {m_asic['gmean']*100:.2f}% | Sens: {m_asic['sens']*100:.2f}% | "
          f"Spec: {m_asic['spec']*100:.2f}% | F1: {m_asic['f1']*100:.2f}% | AUC: {m_asic['auc']*100:.2f}%")
    # Decision agreement measures quantization fidelity (FP32 vs INT8); RTL bit-true equivalence
    # is a different property, verified in UVM against afib_golden / afib_ref_model.c.
    print(f"   [Concordância de decisão] PyTorch FP32 x pred_out INT8: {agreement:.2f}%")

    export_uvm_test_vectors(tb_vec_dir, x_q_test, y_test, acc_fc_hw, params, scale_x,
                            n_balanced=args.num_vectors, n_boundary=args.num_boundary)


if __name__ == "__main__":
    main()
