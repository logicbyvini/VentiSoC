"""
File: train.py

Title: Hardware-Aware Training, SAM Optimization, and Calibration Pipeline (AFIB_ASIC_MICRO_)

Author: Vinícius Eduardo Lopes da Silva

Topic: Training Methodology & ASIC Sign-Off Alignment
    Orchestrates the end-to-end training, Exponential Moving Average (EMA)
    smoothing, exact BatchNorm population recalibration, and Bayesian threshold
    calibration for the `AFib_ASIC` 1D-CNN (921 trainable parameters, TSMC 65nm LP).

    - *Flat Minima for INT8 PTQ*: Employs Friendly-SAM (`SAM_RHO = 0.035`) with
      decoupled AdamW (`WEIGHT_DECAY` applied strictly to Conv1d/Linear kernels)
      to minimize accuracy degradation under symmetric INT8 Post-Training
      Quantization (`8x8 -> 21-bit` Folded MAC).
    - *Bounded KL Loss*: `CalibratedMedicalKLLoss` constrains raw output logits
      within `[-4.0, +4.0]` (`MAX_LOGIT_MARGIN = 4.00`) to prevent extreme
      outliers from stretching activation/output quantization scales.
    - *Exact BatchNorm Recalibration*: `recalibrate_bn_exact` recomputes clean
      population statistics (`momentum=None`) over 100% of unaugmented training
      windows for deterministic offline BatchNorm folding (`afib_spec` Sec. 4.4).
    - *Clinical Sign-Off Results (`v17_TapeOutCandidate_SAM_CleanDSP_60HzASIC`)*:
      Validated on 5 unseen test patients (6,638 windows):
      ROC-AUC 97.08%, G-Mean 88.43%, Sensitivity 95.94%, Specificity 81.50%,
      F1-Score 85.81%, calibrated threshold `0.567` (`tau = +0.2697`, absorbed
      as `-0.2697` into `fc.bias` during INT8 export).

See Also:
    - `dsp_pipeline.py`: 60 Hz DSP conditioning and strict inter-patient split.
    - `model.py`: 3-block 1D-CNN topology (`AFib_ASIC`, 921 parameters).
"""

import os
import copy
import random
import numpy as np
import torch
import torch.nn.functional as F
import torch.optim as optim
from torch.utils.data import DataLoader
from sklearn.metrics import (
    confusion_matrix,
    f1_score,
    accuracy_score,
    recall_score,
    roc_auc_score,
)

# Non-interactive backend required before importing pyplot (safe on headless Linux)
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import seaborn as sns

from model import AFib_ASIC
from dsp_pipeline import auditar_dataset, fetch_inter_patient_data, ECGDataset


class Config:
    """
    Class: Config

    Centralized hyperparameter and hardware-constraint configuration for
    reproducible `AFib_ASIC` training and Bayesian threshold calibration.

    Variables:
        VERSION_TAG (str): Experiment tag used for checkpoint, metric, and plot directories.
        SEED (int): Global PRNG seed across Python, NumPy, and PyTorch.
        BATCH_SIZE (int): Mini-batch size for SAM training (`64`).
        BN_BATCH_SIZE (int): Batch size for exact BatchNorm recalibration and inference (`256`).
        EPOCHS (int): Maximum training horizon for Cosine Annealing (`65`).
        WARMUP_EPOCHS (int): Linear learning-rate warmup epochs (`5`).
        LR_INIT (float): Peak learning rate (`3.5e-4`).
        LR_MIN (float): Minimum Cosine Annealing learning rate floor (`5.0e-6`).
        WEIGHT_DECAY (float): Decoupled L2 regularization on Conv1d/Linear kernels (`3.5e-2`).
        DROPOUT_RATE (float): Dropout probability prior to `fc` (`0.22`).
        GRAD_CLIP_NORM (float): Global gradient norm clipping bound (`1.0`).
        SAM_RHO (float): Friendly-SAM adversarial perturbation radius (`0.035`).
        LABEL_SMOOTHING (float): Target smoothing coefficient (`0.05`).
        MAX_LOGIT_MARGIN (float): Quadratic barrier margin (`4.00`) for INT8 scale stability.
        LOGIT_REG_WEIGHT (float): Penalty weight for `|z| > MAX_LOGIT_MARGIN` (`0.05`).
        CLASS_WEIGHT_EXP (float): Exponent scaling inverse class frequency (`0.20`).
        EMA_HALFLIFE_EPOCHS (float): Polyak-Ruppert EMA half-life in epochs (`1.25`).
        EARLY_STOP_PATIENCE (int): Patience window before halting (`20`).
        MIN_DELTA (float): Minimum clinical score improvement to reset patience (`0.04`).
        CALIB_MAX_LOGIT (float): Grid-search bound `[-0.65, +0.65]` for `tau`.
        CALIB_INTER_SIGMA (float): Smoothness width of the Bayesian clinical kernel (`0.45`).
        CALIB_SHRINKAGE (float): James-Stein shrinkage factor toward `z = 0` (`0.65`).
        TARGET_FS (int): Target ECG sampling frequency in Hz (`60`).
        WINDOW_SEC (int): ECG window length in seconds (`25`).
        CLEAN_ANCHOR_PROB (float): Fraction of unaugmented clean anchors per batch (`0.30`).
    """
    VERSION_TAG = "v17_TapeOutCandidate_SAM_CleanDSP_60HzASIC"
    SEED = 42

    # Optimization & Flat-Minima Convergence (SAM + AdamW)
    BATCH_SIZE = 64
    BN_BATCH_SIZE = 256
    EPOCHS = 65
    WARMUP_EPOCHS = 5
    LR_INIT = 3.5e-4
    LR_MIN = 5.0e-6
    WEIGHT_DECAY = 3.5e-2
    DROPOUT_RATE = 0.22
    GRAD_CLIP_NORM = 1.0
    SAM_RHO = 0.035

    # KL Loss Calibration & Hardware Dynamic Range (Symmetric INT8 PTQ)
    LABEL_SMOOTHING = 0.05
    MAX_LOGIT_MARGIN = 4.00
    LOGIT_REG_WEIGHT = 0.05
    CLASS_WEIGHT_EXP = 0.20

    # Polyak-Ruppert EMA, Early Stopping & Bayesian Shrinkage Calibration
    EMA_HALFLIFE_EPOCHS = 1.25
    EARLY_STOP_PATIENCE = 20
    MIN_DELTA = 0.04
    CALIB_MAX_LOGIT = 0.65
    CALIB_INTER_SIGMA = 0.45
    CALIB_SHRINKAGE = 0.65

    # Biomedical Signal Physical Constraints (60 Hz)
    TARGET_FS = 60
    WINDOW_SEC = 25
    CLEAN_ANCHOR_PROB = 0.30


cfg = Config()


def seed_everything(seed=42):
    """
    Function: seed_everything

    Enforces deterministic execution across Python, NumPy, CPU, and CUDA backends
    for reproducible hardware-software sign-off.

    Parameters:
        seed (int, optional): Random seed value. Defaults to `42`.

    Returns:
        None
    """
    random.seed(seed)
    np.random.seed(seed)
    torch.manual_seed(seed)
    if torch.cuda.is_available():
        torch.cuda.manual_seed_all(seed)
        torch.backends.cudnn.deterministic = True
        torch.backends.cudnn.benchmark = False


def setup_directories(version_tag):
    """
    Function: setup_directories

    Creates versioned output directories for model checkpoints, clinical
    metrics reports, and diagnostic plots.

    Parameters:
        version_tag (str): Experiment identifier tag from `Config.VERSION_TAG`.

    Returns:
        dict[str, str]: Mapping containing `"weights"`, `"metrics"`, `"images"`,
            and `"best_model"` checkpoint file path.
    """
    current_dir = os.path.dirname(os.path.abspath(__file__))
    base_ml_dir = os.path.abspath(os.path.join(current_dir, ".."))

    paths = {
        "weights": os.path.join(base_ml_dir, "weights", version_tag),
        "metrics": os.path.join(base_ml_dir, "metrics", version_tag),
        "images": os.path.join(base_ml_dir, "images", version_tag),
    }
    for d in paths.values():
        os.makedirs(d, exist_ok=True)
    paths["best_model"] = os.path.join(paths["weights"], "afib_golden_model.pth")
    return paths


class EarlyStopping:
    """
    Class: EarlyStopping

    Monitors the composite validation clinical score (`0.70 * Smooth G-Mean + 0.30 * ROC-AUC`)
    and saves the EMA Golden Model checkpoint with exact BatchNorm statistics.

    Variables:
        patience (int): Maximum consecutive epochs without improvement.
        min_delta (float): Minimum score gain required to reset `counter`.
        path (str): Destination `.pth` file path for the best model `state_dict`.
        counter (int): Current number of non-improving epochs.
        best_metric (float | None): Highest observed composite validation score.
        best_epoch (int): 1-based epoch index of `best_metric`.
        early_stop (bool): Flag set to `True` when `counter >= patience`.
    """

    def __init__(self, patience, min_delta, path):
        """
        Method: __init__

        Initializes early-stopping state and checkpoint path.

        Parameters:
            patience (int): Number of epochs to wait after last improvement.
            min_delta (float): Minimum improvement threshold.
            path (str): Output file path for saving the best `state_dict`.
        """
        self.patience = patience
        self.min_delta = min_delta
        self.path = path
        self.counter = 0
        self.best_metric = None
        self.best_epoch = 1
        self.early_stop = False

    def __call__(self, val_score, epoch_num, model):
        """
        Method: __call__

        Evaluates whether `val_score` improved and triggers checkpoint saving or
        increments the patience counter.

        Parameters:
            val_score (float): Composite validation clinical score in `[0, 100]`.
            epoch_num (int): Current 1-based epoch number.
            model (torch.nn.Module): EMA-smoothed model with recalibrated BatchNorm.
        """
        if self.best_metric is None or val_score > self.best_metric + self.min_delta:
            self.best_metric = val_score
            self.best_epoch = epoch_num
            self.counter = 0
            self.save_checkpoint(val_score, epoch_num, model)
        else:
            self.counter += 1
            print(
                f"   [Early Stopping] Contador: {self.counter:02d}/{self.patience:02d} "
                f"(Melhor Época: {self.best_epoch:02d} -> Score: {self.best_metric:.2f}%)"
            )
            if self.counter >= self.patience:
                self.early_stop = True

    def save_checkpoint(self, val_score, epoch_num, model):
        """
        Method: save_checkpoint

        Persists `model.state_dict()` to `self.path`.

        Parameters:
            val_score (float): Composite validation clinical score.
            epoch_num (int): Current epoch index.
            model (torch.nn.Module): Model instance to serialize.
        """
        print(
            f" Modelo de referência atualizado na época {epoch_num:02d} "
            f"(Score clínico Val: {val_score:.2f}%). Salvando em {self.path}..."
        )
        torch.save(model.state_dict(), self.path)


class CalibratedMedicalKLLoss(torch.nn.Module):
    """
    Class: CalibratedMedicalKLLoss

    Hardware-aware loss combining bounded Kullback-Leibler (KL) Divergence with
    a quadratic logit-margin barrier for TSMC 65nm LP INT8 PTQ deployment.

    Constraining output logits within `[-max_logit, +max_logit]` prevents extreme
    activation outliers from inflating symmetric INT8 quantization scales and
    preserves dynamic range inside the 21-bit Folded MAC accumulator.

    Variables:
        pos_weight (float): Weight multiplier for positive (AFib) samples.
        neg_weight (float): Weight multiplier for negative (Normal) samples.
        smoothing (float): Label-smoothing factor applied to binary targets.
        max_logit (float): Logit magnitude threshold triggering the quadratic barrier.
        logit_reg_weight (float): Scaling factor for the quadratic logit penalty.
        base_entropy (float): Precomputed label-smoothing entropy `H(y_smooth)`.
    """

    def __init__(self, pos_weight=1.0, neg_weight=1.0, smoothing=0.05, max_logit=4.0, logit_reg_weight=0.05):
        """
        Method: __init__

        Initializes class weights, smoothing parameters, and base entropy.

        Parameters:
            pos_weight (float, optional): Positive class weight. Defaults to `1.0`.
            neg_weight (float, optional): Negative class weight. Defaults to `1.0`.
            smoothing (float, optional): Label-smoothing coefficient. Defaults to `0.05`.
            max_logit (float, optional): Safe logit magnitude bound. Defaults to `4.0`.
            logit_reg_weight (float, optional): Quadratic barrier weight. Defaults to `0.05`.
        """
        super().__init__()
        self.pos_weight = pos_weight
        self.neg_weight = neg_weight
        self.smoothing = smoothing
        self.max_logit = max_logit
        self.logit_reg_weight = logit_reg_weight

        p_pos = 1.0 - 0.5 * smoothing
        p_neg = 0.5 * smoothing
        self.base_entropy = float(-(p_pos * np.log(p_pos) + p_neg * np.log(p_neg)))

    def forward(self, inputs, targets):
        """
        Method: forward

        Computes the class-weighted bounded KL divergence plus the quadratic
        logit-margin barrier penalty.

        Parameters:
            inputs (torch.Tensor): Raw unnormalized model logits.
            targets (torch.Tensor): Ground-truth binary labels (`0` or `1`).

        Returns:
            torch.Tensor: Scalar loss tensor.
        """
        inputs_flat = inputs.view(-1)
        targets_flat = targets.view(-1).float()
        smooth_targets = targets_flat * (1.0 - self.smoothing) + 0.5 * self.smoothing

        bce = F.binary_cross_entropy_with_logits(inputs_flat, smooth_targets, reduction="none")
        kl_div = torch.clamp(bce - self.base_entropy, min=0.0)

        sample_weights = targets_flat * self.pos_weight + (1.0 - targets_flat) * self.neg_weight
        weighted_kl = (kl_div * sample_weights).mean()

        excess_logit = F.relu(torch.abs(inputs_flat) - self.max_logit)
        logit_penalty = self.logit_reg_weight * (excess_logit ** 2).mean()

        return weighted_kl + logit_penalty


class ModelEMA:
    """
    Class: ModelEMA

    Polyak-Ruppert Exponential Moving Average (EMA) shadow-model tracker
    auto-scaled by training steps per epoch.

    Variables:
        ema (torch.nn.Module): Frozen evaluation copy holding smoothed weights.
        decay (float): Exponential decay factor derived from `halflife_epochs`.
        num_updates (int): Total EMA update steps applied.
    """

    def __init__(self, model, steps_per_epoch, halflife_epochs=1.25):
        """
        Method: __init__

        Creates a deep copy of `model` in evaluation mode and computes `decay`.

        Parameters:
            model (torch.nn.Module): Primary trainable model.
            steps_per_epoch (int): Number of optimizer steps per epoch.
            halflife_epochs (float, optional): EMA half-life in epochs. Defaults to `1.25`.
        """
        self.ema = copy.deepcopy(model).eval()
        halflife_steps = max(1.0, halflife_epochs * steps_per_epoch)
        self.decay = float(np.exp(-np.log(2.0) / halflife_steps))
        self.num_updates = 0
        for p in self.ema.parameters():
            p.requires_grad_(False)
        print(f"   [EMA] Decaimento calibrado para {self.decay:.5f} (Meia-vida: {halflife_epochs} épocas)")

    @torch.no_grad()
    def update(self, model):
        """
        Method: update

        Updates EMA parameters toward `model` with warmup ramp-up protection.

        Parameters:
            model (torch.nn.Module): Current trainable model.
        """
        self.num_updates += 1
        d = min(self.decay, (1.0 + self.num_updates) / (10.0 + self.num_updates))
        for ema_p, model_p in zip(self.ema.parameters(), model.parameters()):
            ema_p.mul_(d).add_(model_p.data, alpha=1.0 - d)


@torch.no_grad()
def recalibrate_bn_exact(model, clean_loader, device):
    """
    Function: recalibrate_bn_exact

    Recomputes exact cumulative population statistics (`running_mean`,
    `running_var` with `momentum=None`) for all BatchNorm layers over 100% of
    unaugmented training data, ensuring deterministic offline BatchNorm folding.

    Parameters:
        model (torch.nn.Module): Target model (typically `ema_helper.ema`).
        clean_loader (DataLoader): Non-shuffled DataLoader over clean `X_train`.
        device (torch.device): Execution device (`cpu` or `cuda`).

    Returns:
        None
    """
    bn_layers = [m for m in model.modules() if isinstance(m, torch.nn.modules.batchnorm._BatchNorm)]
    if not bn_layers:
        return

    was_training = model.training
    model.eval()
    momenta = {}
    for m in bn_layers:
        m.reset_running_stats()
        momenta[m] = m.momentum
        m.momentum = None
        m.train()

    for inputs, _ in clean_loader:
        model(inputs.to(device))

    for m in bn_layers:
        m.momentum = momenta[m]
        m.eval()
    model.train(was_training)


def build_decoupled_optimizer_and_scheduler(model):
    """
    Function: build_decoupled_optimizer_and_scheduler

    Builds a decoupled `AdamW` optimizer (applying weight decay strictly to
    Conv1d/Linear kernels while exempting BatchNorm and biases) paired with a
    linear-warmup Cosine Annealing `LambdaLR` scheduler.

    Parameters:
        model (torch.nn.Module): Target neural network model.

    Returns:
        tuple[torch.optim.AdamW, torch.optim.lr_scheduler.LambdaLR]: Configured
            `(optimizer, scheduler)` pair.
    """
    decay_params, no_decay_params = [], []
    for name, param in model.named_parameters():
        if not param.requires_grad:
            continue
        if param.ndim >= 2 and "bn" not in name.lower() and "norm" not in name.lower():
            decay_params.append(param)
        else:
            no_decay_params.append(param)

    optimizer = optim.AdamW(
        [
            {"params": decay_params, "weight_decay": cfg.WEIGHT_DECAY},
            {"params": no_decay_params, "weight_decay": 0.0},
        ],
        lr=cfg.LR_INIT,
        betas=(0.9, 0.99),
    )

    def lr_lambda(epoch):
        if epoch < cfg.WARMUP_EPOCHS:
            return float(epoch + 1) / float(max(1, cfg.WARMUP_EPOCHS))
        progress = float(epoch - cfg.WARMUP_EPOCHS) / float(max(1, cfg.EPOCHS - cfg.WARMUP_EPOCHS))
        cosine = 0.5 * (1.0 + np.cos(np.pi * min(1.0, progress)))
        min_ratio = cfg.LR_MIN / cfg.LR_INIT
        return min_ratio + (1.0 - min_ratio) * cosine

    return optimizer, optim.lr_scheduler.LambdaLR(optimizer, lr_lambda=lr_lambda)


def apply_data_augmentation(x):
    """
    Function: apply_data_augmentation

    Vectorized biomedical DSP augmentation pipeline designed to preserve Atrial
    Fibrillation morphology (4-11 Hz fibrillatory waves) while simulating
    inter-patient physiological variability.

    Stages:
        1. *Clean Anchors (30%)*: Preserves unwarped morphology to anchor BatchNorm.
        2. *C1-Continuous Circular Stitching*: Matches window tail amplitude and
           first derivative with candidate start positions to avoid spectral leakage.
        3. *Crest-Factor Perturbation*: Modulates R/S peak sharpness without
           altering RR-interval irregularity.
        4. *Zero-Phase 3-Band FFT Equalizer*: Adjusts T-wave, P/f-wave, and R-peak
           bands in frequency domain.
        5. *Respiratory Wander & High-Frequency EMG Noise*: Injects >15 Hz muscle
           artifacts and slow baseline drift, followed by AFE gain jitter.

    Parameters:
        x (torch.Tensor): Input ECG batch tensor of shape `(Batch, 1, 1500)`.

    Returns:
        torch.Tensor: Augmented ECG batch tensor of shape `(Batch, 1, 1500)`.
    """
    B, C, L = x.shape
    dev, dt = x.device, x.dtype

    orig_mean = x.mean(dim=-1, keepdim=True)
    orig_std = x.std(dim=-1, keepdim=True).clamp(min=1e-5)
    x_c = (x - orig_mean) / orig_std

    is_clean = (torch.rand(B, 1, 1, device=dev) < cfg.CLEAN_ANCHOR_PROB).to(dt)
    do_aug = 1.0 - is_clean

    # 1. C1-Continuous Cardiac-Phase-Locked Stitching
    tpl_len = 12
    search_len = 120
    tail = x_c[:, :, -tpl_len:]
    tail_diff = tail[:, :, 1:] - tail[:, :, :-1]

    cand = x_c[:, :, :search_len].unfold(2, tpl_len, 1)
    cand_diff = cand[:, :, :, 1:] - cand[:, :, :, :-1]

    cost = ((cand - tail.unsqueeze(2)) ** 2).mean(dim=-1) + 2.0 * (
        (cand_diff - tail_diff.unsqueeze(2)) ** 2
    ).mean(dim=-1)
    best_idx = cost.argmin(dim=-1)

    seg_len = L - search_len
    stitch_start = (best_idx + tpl_len).unsqueeze(-1)
    gather_idx = stitch_start + torch.arange(seg_len, device=dev).view(1, 1, seg_len)
    continuation = torch.gather(x_c, 2, gather_idx)
    x_ext = torch.cat([x_c, continuation], dim=2)
    L_ext = x_ext.shape[-1]

    start_idx = torch.randint(0, 1101, (B, 1), device=dev).to(dt)
    do_warp = do_aug.squeeze(2) * (torch.rand(B, 1, device=dev) < 0.60).to(dt)
    rate = 1.0 + do_warp * torch.empty(B, 1, device=dev, dtype=dt).uniform_(-0.06, 0.06)

    tau = torch.linspace(0.0, 1.0, L, device=dev, dtype=dt).unsqueeze(0)
    rsa_cycles = torch.empty(B, 1, device=dev, dtype=dt).uniform_(1.5, 3.0)
    rsa_phase = torch.empty(B, 1, device=dev, dtype=dt).uniform_(0.0, 2.0 * np.pi)
    rsa_depth = do_warp * torch.empty(B, 1, device=dev, dtype=dt).uniform_(0.0, 0.025)
    warped_tau = tau + (rsa_depth / (2.0 * np.pi * rsa_cycles)) * (
        torch.sin(2.0 * np.pi * rsa_cycles * tau + rsa_phase) - torch.sin(rsa_phase)
    )

    pos = start_idx + rate * float(L - 1) * warped_tau
    idx0 = torch.floor(pos).long().clamp(0, L_ext - 2)
    frac = (pos - idx0.to(dt)).clamp(0.0, 1.0).unsqueeze(1)
    s0 = torch.gather(x_ext, 2, idx0.unsqueeze(1))
    s1 = torch.gather(x_ext, 2, (idx0 + 1).unsqueeze(1))
    x_c = s0 + frac * (s1 - s0)

    # 2. Smooth Crest-Factor Perturbation
    do_gamma = do_aug * (torch.rand(B, 1, 1, device=dev) < 0.65).to(dt)
    gamma = 1.0 + do_gamma * torch.empty(B, 1, 1, device=dev, dtype=dt).uniform_(-0.14, 0.16)
    x_c = torch.sign(x_c) * (torch.abs(x_c) + 1e-3).pow(gamma)

    # 3. 3-Band Zero-Phase Physiological Equalizer (FFT Domain)
    mask_eq = do_aug * (torch.rand(B, 1, 1, device=dev) < 0.75).to(dt)
    if mask_eq.sum() > 0:
        X_fft = torch.fft.rfft(x_c, dim=-1)
        F_bins = X_fft.shape[-1]
        freqs_hz = torch.linspace(0.0, cfg.TARGET_FS / 2.0, F_bins, device=dev, dtype=dt).view(1, 1, F_bins)

        w_low = torch.sigmoid((3.5 - freqs_hz) / 0.8)
        w_high = torch.sigmoid((freqs_hz - 11.0) / 1.5)
        w_mid = (1.0 - w_low) * (1.0 - w_high)
        w_sum = (w_low + w_mid + w_high).clamp(min=1e-5)

        g_low = torch.empty(B, 1, 1, device=dev, dtype=dt).uniform_(0.80, 1.20)
        g_mid = torch.empty(B, 1, 1, device=dev, dtype=dt).uniform_(0.86, 1.14)
        g_high = torch.empty(B, 1, 1, device=dev, dtype=dt).uniform_(0.78, 1.22)

        raw_gain = (g_low * w_low + g_mid * w_mid + g_high * w_high) / w_sum
        spec_gain = 1.0 + mask_eq * (raw_gain - 1.0)
        spec_gain[:, :, 0] = 1.0
        x_c = torch.fft.irfft(X_fft * spec_gain, n=L, dim=-1)

    # 4. Respiratory Modulation + High-Frequency EMG Noise + Baseline Wander
    t = torch.linspace(0.0, float(cfg.WINDOW_SEC), L, device=dev, dtype=dt).view(1, 1, L)
    edr_env = 1.0 + do_aug * torch.empty(B, 1, 1, device=dev, dtype=dt).uniform_(0.0, 0.12) * torch.sin(
        2.0 * np.pi * torch.empty(B, 1, 1, device=dev, dtype=dt).uniform_(0.14, 0.34) * t
        + torch.empty(B, 1, 1, device=dev, dtype=dt).uniform_(0.0, 2.0 * np.pi)
    )
    x_c = x_c * edr_env

    raw_noise = torch.randn_like(x_c)
    hf_emg = raw_noise - F.avg_pool1d(raw_noise, kernel_size=5, stride=1, padding=2)
    do_burst = do_aug * (torch.rand(B, 1, 1, device=dev) < 0.40).to(dt)
    burst_c = torch.empty(B, 1, 1, device=dev, dtype=dt).uniform_(2.0, float(cfg.WINDOW_SEC) - 2.0)
    burst_w = torch.empty(B, 1, 1, device=dev, dtype=dt).uniform_(1.0, 3.5)
    burst_amp = do_burst * torch.empty(B, 1, 1, device=dev, dtype=dt).uniform_(0.02, 0.07)
    emg_artifact = burst_amp * hf_emg * torch.exp(-0.5 * ((t - burst_c) / burst_w) ** 2)

    do_wander = do_aug * (torch.rand(B, 1, 1, device=dev) < 0.35).to(dt)
    wander_c = torch.empty(B, 1, 1, device=dev, dtype=dt).uniform_(1.5, float(cfg.WINDOW_SEC) - 1.5)
    wander_w = torch.empty(B, 1, 1, device=dev, dtype=dt).uniform_(0.65, 1.80)
    wander_amp = do_wander * torch.empty(B, 1, 1, device=dev, dtype=dt).uniform_(-0.22, 0.22)
    baseline_wander = wander_amp * torch.exp(-0.5 * ((t - wander_c) / wander_w) ** 2)

    bg_noise = do_aug * torch.randn_like(x_c) * torch.empty(B, 1, 1, device=dev, dtype=dt).uniform_(0.01, 0.028)
    x_c = x_c + emg_artifact + baseline_wander + bg_noise

    x_c = (x_c - x_c.mean(dim=-1, keepdim=True)) / x_c.std(dim=-1, keepdim=True).clamp(min=1e-5)
    gain_jitter = 1.0 + do_aug * torch.empty(B, 1, 1, device=dev, dtype=dt).uniform_(-0.10, 0.10)

    return x_c * (orig_std * gain_jitter) + orig_mean


def compute_clinical_metrics(y_true, y_probs, threshold=0.50):
    """
    Function: compute_clinical_metrics

    Computes diagnostic classification metrics prioritizing Sensitivity (Recall),
    Specificity, and Geometric Mean (G-Mean) for Atrial Fibrillation screening.

    Parameters:
        y_true (np.ndarray | list): Ground-truth binary labels (`0` Normal, `1` AFib).
        y_probs (np.ndarray | list): Predicted Sigmoid probabilities in `[0, 1]`.
        threshold (float, optional): Decision boundary probability. Defaults to `0.50`.

    Returns:
        dict[str, float | np.ndarray]: Dictionary with `"acc"`, `"f1"`, `"sens"`,
            `"spec"`, `"gmean"`, `"auc"`, `"tp"`, `"fp"`, `"tn"`, `"fn"`, and `"preds"`.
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


def train_one_epoch_sam(model, train_loader, criterion, optimizer, ema_helper, device):
    """
    Function: train_one_epoch_sam

    Executes one training epoch using Sharpness-Aware Minimization (SAM) to
    converge toward flat loss minima resilient to INT8 quantization noise.

    Freezes BatchNorm momentum during the adversarial ascent pass (`w + eps`)
    to prevent double-updating running statistics, applies global gradient norm
    clipping, and updates the EMA shadow model after each step.

    Parameters:
        model (torch.nn.Module): Trainable `AFib_ASIC` model.
        train_loader (DataLoader): Shuffled training DataLoader.
        criterion (Callable): Bounded KL loss function.
        optimizer (torch.optim.Optimizer): Decoupled `AdamW` optimizer.
        ema_helper (ModelEMA): EMA tracker instance.
        device (torch.device): Execution device.

    Returns:
        tuple[float, float]: `(average_loss, training_accuracy_pct)` for the epoch.
    """
    model.train()
    running_loss, correct, total = 0.0, 0, 0

    bn_layers = [m for m in model.modules() if isinstance(m, torch.nn.modules.batchnorm._BatchNorm)]
    kernel_params = [
        p for n, p in model.named_parameters()
        if p.requires_grad and p.ndim >= 2 and "bn" not in n.lower() and "norm" not in n.lower()
    ]

    for inputs, labels in train_loader:
        inputs, labels = inputs.to(device), labels.to(device)
        inputs = apply_data_augmentation(inputs)

        # Step 1: Forward/Backward at current weights w
        optimizer.zero_grad()
        outputs = model(inputs)
        loss = criterion(outputs, labels)
        loss.backward()

        if cfg.SAM_RHO > 0.0 and len(kernel_params) > 0:
            grad_norm = torch.norm(
                torch.stack([p.grad.detach().norm(2) for p in kernel_params if p.grad is not None]), 2
            )
            scale = cfg.SAM_RHO / (grad_norm + 1e-12)
            saved_eps = []

            with torch.no_grad():
                for p in kernel_params:
                    if p.grad is None:
                        saved_eps.append(None)
                        continue
                    eps = p.grad.detach() * scale
                    p.add_(eps)
                    saved_eps.append(eps)

            # Step 2: Adversarial pass at (w + eps) with frozen BN statistics
            saved_momenta = [m.momentum for m in bn_layers]
            for m in bn_layers:
                m.momentum = 0.0

            optimizer.zero_grad()
            loss_adv = criterion(model(inputs), labels)
            loss_adv.backward()

            for m, mom in zip(bn_layers, saved_momenta):
                m.momentum = mom

            with torch.no_grad():
                for p, eps in zip(kernel_params, saved_eps):
                    if eps is not None:
                        p.sub_(eps)

        torch.nn.utils.clip_grad_norm_(model.parameters(), max_norm=cfg.GRAD_CLIP_NORM)
        optimizer.step()
        ema_helper.update(model)

        running_loss += loss.item()
        preds = (outputs.detach().view(-1) > 0.0).float()
        correct += (preds == labels.view(-1).float()).sum().item()
        total += labels.numel()

    return running_loss / len(train_loader), (correct / max(1, total)) * 100.0


@torch.no_grad()
def collect_inference(model, loader, device, criterion=None):
    """
    Function: collect_inference

    Runs gradient-free bulk inference over a DataLoader, collecting raw logits,
    clipped Sigmoid probabilities, ground-truth labels, and input waveforms.

    Parameters:
        model (torch.nn.Module): Model in evaluation mode.
        loader (DataLoader): Evaluation DataLoader.
        device (torch.device): Execution device.
        criterion (Callable, optional): Loss function for validation loss tracking.

    Returns:
        tuple: `(avg_loss, all_trues, all_logits, all_probs, all_signals)`.
    """
    model.eval()
    total_loss = 0.0
    all_trues, all_logits, all_signals = [], [], []

    for inputs, labels in loader:
        inputs, labels = inputs.to(device), labels.to(device)
        outputs = model(inputs)

        if criterion is not None:
            total_loss += criterion(outputs, labels).item()

        all_trues.extend(labels.view(-1).cpu().numpy())
        all_logits.extend(outputs.view(-1).cpu().numpy())
        all_signals.extend(inputs.cpu().numpy())

    avg_loss = total_loss / max(1, len(loader)) if criterion is not None else 0.0
    all_logits = np.asarray(all_logits, dtype=np.float64)
    all_probs = 1.0 / (1.0 + np.exp(-np.clip(all_logits, -30.0, 30.0)))

    return avg_loss, np.asarray(all_trues), all_logits, all_probs, all_signals


def find_optimal_threshold_on_val(model, val_loader, device):
    """
    Function: find_optimal_threshold_on_val

    Performs Bayesian threshold calibration with James-Stein shrinkage on `X_val`
    to determine the optimal decision boundary `shrunk_tau`.

    Hardware Mapping:
        Because the RTL classifier resolves `pred_out = ~acc_msb` (`logit >= 0`),
        the calibrated threshold `shrunk_tau` is subtracted from `fc.bias`
        (`-shrunk_tau` ASIC Bias Offset) during INT8 weight export.

    Parameters:
        model (torch.nn.Module): Trained EMA model.
        val_loader (DataLoader): Validation DataLoader.
        device (torch.device): Execution device.

    Returns:
        tuple[float, float, float, float]: `(best_th, shrunk_tau, shrunk_gmean, val_auc)`.
    """
    _, val_trues, val_logits, val_probs, _ = collect_inference(model, val_loader, device)

    pos_logits = val_logits[val_trues == 1]
    neg_logits = val_logits[val_trues == 0]
    val_auc = roc_auc_score(val_trues, val_probs) if len(np.unique(val_trues)) > 1 else 0.5

    best_raw_tau = 0.0
    best_obj = -1e9
    s = cfg.CALIB_INTER_SIGMA

    for tau in np.linspace(-cfg.CALIB_MAX_LOGIT, cfg.CALIB_MAX_LOGIT, 261):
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

    shrunk_tau = float(cfg.CALIB_SHRINKAGE * best_raw_tau)
    shrunk_sens = float(np.mean(1.0 / (1.0 + np.exp(-np.clip((pos_logits - shrunk_tau) / s, -25.0, 25.0)))))
    shrunk_spec = float(np.mean(1.0 / (1.0 + np.exp(-np.clip((shrunk_tau - neg_logits) / s, -25.0, 25.0)))))
    shrunk_gmean = float(np.sqrt(shrunk_sens * shrunk_spec))

    best_th = float(1.0 / (1.0 + np.exp(-shrunk_tau)))
    return best_th, shrunk_tau, shrunk_gmean, float(val_auc)


def plot_training_curves(train_losses, val_losses, train_accs, val_gmeans, val_aucs, best_epoch, metrics_dir):
    """
    Function: plot_training_curves

    Saves loss convergence and inter-patient clinical metric curves (`learning_curves.png`),
    marking the Golden Epoch selected by `EarlyStopping`.

    Parameters:
        train_losses (list[float]): Per-epoch training KL loss.
        val_losses (list[float]): Per-epoch validation KL loss.
        train_accs (list[float]): Per-epoch training accuracy (%).
        val_gmeans (list[float]): Per-epoch validation smooth G-Mean (%).
        val_aucs (list[float]): Per-epoch validation ROC-AUC (%).
        best_epoch (int): Selected Golden Epoch index.
        metrics_dir (str): Output directory for `learning_curves.png`.

    Returns:
        None
    """
    epochs = range(1, len(train_losses) + 1)
    plt.figure(figsize=(12, 5))

    plt.subplot(1, 2, 1)
    plt.plot(epochs, train_losses, "b-", label="Train KL Loss")
    plt.plot(epochs, val_losses, "r-", label="Val KL Loss (EMA)")
    plt.axvline(x=best_epoch, color="k", linestyle="--", alpha=0.7, label=f"Golden Epoch ({best_epoch})")
    plt.title("Convergence Curve (SAM + Bounded KL)")
    plt.xlabel("Epochs")
    plt.ylabel("KL Loss")
    plt.legend()
    plt.grid(True)

    plt.subplot(1, 2, 2)
    plt.plot(epochs, train_accs, "b-", alpha=0.75, label="Train Acc")
    plt.plot(epochs, val_gmeans, "r-", linewidth=2, label="Val Smooth G-Mean")
    plt.plot(epochs, val_aucs, "g--", linewidth=1.8, label="Val ROC-AUC")
    plt.axvline(x=best_epoch, color="k", linestyle="--", alpha=0.7, label=f"Golden Epoch ({best_epoch})")
    plt.title("Inter-Patient Clinical Evolution")
    plt.xlabel("Epochs")
    plt.ylabel("Metric (%)")
    plt.legend()
    plt.grid(True)

    plt.tight_layout()
    plt.savefig(os.path.join(metrics_dir, "learning_curves.png"), dpi=300)
    plt.close()


def plot_logit_histogram(test_logits, test_trues, threshold_tau, paths):
    """
    Function: plot_logit_histogram

    Generates `logit_calibration_distribution.png` comparing Normal vs. AFib
    output logit densities against `threshold_tau` and the `[-4.0, +4.0]`
    dynamic range bounds for Symmetric INT8 PTQ (21-bit MAC).

    Parameters:
        test_logits (np.ndarray): Unnormalized test logits.
        test_trues (np.ndarray): Ground-truth test labels.
        threshold_tau (float): Calibrated logit threshold `tau`.
        paths (dict[str, str]): Output directory mapping.

    Returns:
        None
    """
    plt.figure(figsize=(8, 5))
    sns.histplot(test_logits[test_trues == 0], color="blue", label="Normal", kde=True, stat="density", bins=40, alpha=0.5)
    sns.histplot(test_logits[test_trues == 1], color="red", label="AFib", kde=True, stat="density", bins=40, alpha=0.5)
    plt.axvline(x=threshold_tau, color="black", linestyle="-", linewidth=2, label=f"HW Threshold ({threshold_tau:+.2f})")

    plt.axvline(x=-4.0, color="gray", linestyle=":", label="INT8 Margin (-4.0)")
    plt.axvline(x=4.0, color="gray", linestyle=":", label="INT8 Margin (+4.0)")
    plt.xlim(-6, 6)

    plt.title("Test Logit Distribution vs. RTL Calibration (INT8 / 21-bit MAC)")
    plt.xlabel("Z (Output Logit before Sigmoid)")
    plt.ylabel("Density")
    plt.legend()
    plt.tight_layout()
    plt.savefig(os.path.join(paths["metrics"], "logit_calibration_distribution.png"), dpi=300)
    plt.close()


def evaluate_and_plot(model, test_loader, device, paths, threshold=0.50, hw_logit_offset=0.0):
    """
    Function: evaluate_and_plot

    Executes final blind-test sign-off evaluation, writes `medical_metrics.txt`,
    saves `confusion_matrix.png` and `logit_calibration_distribution.png`, and
    exports representative TP, FP, TN, and FN ECG waveforms.

    Parameters:
        model (torch.nn.Module): Best EMA Golden Model.
        test_loader (DataLoader): Blind test DataLoader (5 unseen patients).
        device (torch.device): Execution device.
        paths (dict[str, str]): Output directory mapping.
        threshold (float, optional): Calibrated probability threshold. Defaults to `0.50`.
        hw_logit_offset (float, optional): Calibrated logit threshold `tau`. Defaults to `0.0`.

    Returns:
        None
    """
    print("\n 4 - Performance Evaluation and Artifact Extraction for Tape-Out ")

    _, y_true, test_logits, y_probs, all_signals = collect_inference(model, test_loader, device)

    m_cal = compute_clinical_metrics(y_true, y_probs, threshold=threshold)
    m_raw = compute_clinical_metrics(y_true, y_probs, threshold=0.50)

    tapeout_ready = (m_cal["gmean"] >= 0.84) and (m_cal["sens"] >= 0.85) and (m_cal["spec"] >= 0.80)
    status_str = "APPROVED (GO FOR INT8 PTQ / TSMC 65nm RTL)" if tapeout_ready else "REQUIRES FINE TUNING (NO-GO)"

    report = (
        f"  Performance Metrics Report ({cfg.VERSION_TAG}) \n"
        f"Tape-Out Status: {status_str}\n"
        f"Calibrated Threshold (Val Shrinkage): {threshold:.3f} (ASIC Bias Offset: {-hw_logit_offset:+.4f})\n"
        f"Global Accuracy:  {m_cal['acc']*100:.2f}%\n"
        f"Global ROC-AUC:   {m_cal['auc']*100:.2f}%\n"
        f"Medical G-Mean:   {m_cal['gmean']*100:.2f}%  "
        f"[Without offset @0.50: {m_raw['gmean']*100:.2f}% (Sens {m_raw['sens']*100:.1f}% | Spec {m_raw['spec']*100:.1f}%)]\n"
        f"F1-Score (AFib):  {m_cal['f1']*100:.2f}%\n"
        f"Sensitivity:      {m_cal['sens']*100:.2f}% (Prevents False Negatives)\n"
        f"Specificity:      {m_cal['spec']*100:.2f}% (Prevents False Positives)\n"
        f"Logit Z Range:    [Min: {np.min(test_logits):+.2f} | P01: {np.percentile(test_logits, 1):+.2f} | "
        f"P99: {np.percentile(test_logits, 99):+.2f} | Max: {np.max(test_logits):+.2f}]\n"
        f"Confusion Matrix: [TP: {m_cal['tp']} | FP: {m_cal['fp']} | TN: {m_cal['tn']} | FN: {m_cal['fn']}]\n"
    )
    print(report)

    with open(os.path.join(paths["metrics"], "medical_metrics.txt"), "w") as f:
        f.write(report)

    plt.figure(figsize=(6, 5))
    cm = np.array([[m_cal["tn"], m_cal["fp"]], [m_cal["fn"], m_cal["tp"]]])
    sns.heatmap(cm, annot=True, fmt="d", cmap="Blues", xticklabels=["Normal", "AFib"], yticklabels=["Normal", "AFib"])
    plt.ylabel("True Label (Golden)")
    plt.xlabel("Predicted Label (Model)")
    plt.title(f"Inter-Patient Confusion Matrix\n({cfg.VERSION_TAG})", fontsize=10)
    plt.tight_layout()
    plt.savefig(os.path.join(paths["metrics"], "confusion_matrix.png"), dpi=300)
    plt.close()

    plot_logit_histogram(test_logits, y_true, hw_logit_offset, paths)

    cases = {"TP": -1, "FP": -1, "TN": -1, "FN": -1}
    for i in range(len(y_true)):
        t, p = y_true[i], m_cal["preds"][i]
        if t == 1 and p == 1 and cases["TP"] == -1:
            cases["TP"] = i
        elif t == 0 and p == 1 and cases["FP"] == -1:
            cases["FP"] = i
        elif t == 0 and p == 0 and cases["TN"] == -1:
            cases["TN"] = i
        elif t == 1 and p == 0 and cases["FN"] == -1:
            cases["FN"] = i

    for label_name, idx in cases.items():
        if idx != -1:
            signal_array = all_signals[idx][0]
            t_label = "AFib" if y_true[idx] == 1 else "Normal"
            p_label = "AFib" if m_cal["preds"][idx] == 1 else "Normal"

            plt.figure(figsize=(10, 4))
            plt.plot(signal_array, color="blue" if t_label == p_label else "red")
            plt.title(f"Test Case: {label_name} | True: {t_label} | Pred: {p_label} (Z: {test_logits[idx]:+.2f})")
            plt.xlabel("Samples (60Hz)")
            plt.ylabel("Normalized Amplitude")
            plt.grid(True)
            plt.tight_layout()
            plt.savefig(os.path.join(paths["images"], f"inference_{label_name}.png"))
            plt.close()


def main():
    """
    Function: main

    Primary orchestrator for the `AFib_ASIC` hardware-aware training workflow:
        1. Seeds all RNGs and extracts strictly isolated inter-patient splits.
        2. Instantiates `AFib_ASIC` and enforces the 921-parameter silicon cap.
        3. Trains with Friendly-SAM + EMA + exact BatchNorm recalibration.
        4. Calibrates `tau` via James-Stein shrinkage and runs blind-test sign-off.

    Raises:
        AssertionError: If trainable parameter count deviates from `921`.
    """
    seed_everything(cfg.SEED)
    paths = setup_directories(cfg.VERSION_TAG)

    print(" 1 - Signal Extraction and Strict Inter-Patient Split (Zero Leakage)")
    X_train, y_train, X_val, y_val, X_test, y_test = fetch_inter_patient_data(cfg.TARGET_FS, cfg.WINDOW_SEC)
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

    train_dataset = ECGDataset(X_train, y_train)
    train_loader = DataLoader(train_dataset, batch_size=cfg.BATCH_SIZE, shuffle=True, drop_last=True)
    clean_bn_loader = DataLoader(train_dataset, batch_size=cfg.BN_BATCH_SIZE, shuffle=False, drop_last=False)
    val_loader = DataLoader(ECGDataset(X_val, y_val), batch_size=cfg.BN_BATCH_SIZE, shuffle=False)
    test_loader = DataLoader(ECGDataset(X_test, y_test), batch_size=cfg.BN_BATCH_SIZE, shuffle=False)

    print("\n 2 - ASIC Initialization (921 parameters) and SAM + AdamW Optimizer")
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    model = AFib_ASIC(dropout_rate=cfg.DROPOUT_RATE).to(device)

    total_params = sum(p.numel() for p in model.parameters() if p.requires_grad)
    assert total_params == 921, f"Silicon Violation! Expected 921 parameters, found {total_params}."

    ema_helper = ModelEMA(model, steps_per_epoch=len(train_loader), halflife_epochs=cfg.EMA_HALFLIFE_EPOCHS)
    criterion = CalibratedMedicalKLLoss(
        pos_weight=pos_w,
        neg_weight=neg_w,
        smoothing=cfg.LABEL_SMOOTHING,
        max_logit=cfg.MAX_LOGIT_MARGIN,
        logit_reg_weight=cfg.LOGIT_REG_WEIGHT,
    )
    optimizer, scheduler = build_decoupled_optimizer_and_scheduler(model)
    early_stopping = EarlyStopping(cfg.EARLY_STOP_PATIENCE, cfg.MIN_DELTA, paths["best_model"])

    print(f"\n 3 - Starting training loop for {cfg.EPOCHS} epochs (Friendly-SAM rho={cfg.SAM_RHO})")
    train_losses, train_accs, val_losses, val_gmeans, val_aucs = [], [], [], [], []

    for epoch in range(cfg.EPOCHS):
        current_lr = optimizer.param_groups[0]["lr"]
        t_loss, t_acc = train_one_epoch_sam(model, train_loader, criterion, optimizer, ema_helper, device)

        eval_model = ema_helper.ema
        recalibrate_bn_exact(eval_model, clean_bn_loader, device)

        v_loss, _, _, _, _ = collect_inference(eval_model, val_loader, device, criterion=criterion)
        _, v_tau, v_smooth_gmean, v_auc = find_optimal_threshold_on_val(eval_model, val_loader, device)

        v_gmean_pct = v_smooth_gmean * 100.0
        v_auc_pct = v_auc * 100.0
        val_clinical_score = 0.70 * v_gmean_pct + 0.30 * v_auc_pct

        train_losses.append(t_loss)
        train_accs.append(t_acc)
        val_losses.append(v_loss)
        val_gmeans.append(v_gmean_pct)
        val_aucs.append(v_auc_pct)

        print(
            f"Epoch [{epoch+1:02d}/{cfg.EPOCHS}] | LR: {current_lr:.6f} | "
            f"Train KL: {t_loss:.4f} Acc: {t_acc:.1f}% | "
            f"Val KL: {v_loss:.4f} G-Mean: {v_gmean_pct:.2f}% AUC: {v_auc_pct:.2f}% (tau: {v_tau:+.2f})"
        )

        scheduler.step()

        early_stopping(val_clinical_score, epoch + 1, eval_model)
        if early_stopping.early_stop:
            print("\n [Early Stopping] Optimal flat inter-patient minimum reached.")
            break

    print("\nTraining completed. Generating convergence curves...")
    plot_training_curves(
        train_losses, val_losses, train_accs, val_gmeans, val_aucs, early_stopping.best_epoch, paths["metrics"]
    )

    print("\n 4 - Final ASIC Offset Calibration and Blind Test Inference")
    model.load_state_dict(torch.load(paths["best_model"], map_location=device, weights_only=True))

    best_th, hw_logit_offset, _, _ = find_optimal_threshold_on_val(model, val_loader, device)
    print(
        f"\n Optimal Final Threshold (Val Shrinkage): {best_th:.3f} | "
        f"Logit Threshold (tau): {hw_logit_offset:+.4f} | ASIC Bias Offset (-tau): {-hw_logit_offset:+.4f}"
    )

    evaluate_and_plot(model, test_loader, device, paths, threshold=best_th, hw_logit_offset=hw_logit_offset)


if __name__ == "__main__":
    main()
