"""
File: dsp_pipeline.py

Title: ECG Signal DSP Preprocessing and Inter-Patient Dataset Builder (MIT-BIH AFDB)

Author: Vinícius Eduardo Lopes da Silva

Topic: Architecture & Hardware/Software Boundary
    This module implements the digital signal processing (DSP), PhysioNet
    extraction, class-balancing, and PyTorch dataset packaging pipeline for the
    `AFIB_ASIC_MICRO_` 1D-CNN accelerator (TSMC 65nm LP target).

    - *Sampling & Input Shape*: Raw 250 Hz MIT-BIH AFDB recordings are
      conditioned and resampled to 60 Hz over non-overlapping 25 s windows,
      yielding 1500 samples per window (`[N, 1, 1500]` input tensor).
    - *ASIC vs. Host Boundary (NEORV32 / MCU)*: The RTL top-level module
      (`afib_target_top`) accepts bit-serialized INT8 samples (MSB first) via
      `data_in` and does not implement IIR filtering, resampling, or Z-score
      normalization in silicon. Consequently, this pipeline (followed by
      symmetric INT8 quantization using the Golden Model `Scale_x`) must run
      offline in Python for post-tape-out silicon validation (e.g., streamed
      via a NEORV32 softcore) or be ported to causal equivalents in host firmware
      for real-time ADC acquisition.
    - *DSP & Dataset Audit Notes*:
        1. `butter_highpass_filter` and `butter_lowpass_filter` use
           `scipy.signal.filtfilt` (zero-phase, non-causal bidirectional IIR),
           while `preprocess_ecg_segment` uses `scipy.signal.resample`
           (FFT-based spectral resampling).
        2. Per PhysioNet AFDB documentation, records `04043`, `08405`, and
           `08434` contain isolated 10.24 s flat-zero blocks from unreadable
           1983 tape segments. Statistical auditing of the frozen splits
           confirmed 0 all-zero windows (0.00%) and <0.05% flat/ringing
           anomalies across Train (14,730 windows), Validation (2,698 windows),
           and Test (6,638 windows).

See Also:
    - PhysioNet MIT-BIH AFDB v1.0.0: https://physionet.org/content/afdb/
    - SciPy Signal Processing Reference: https://docs.scipy.org/doc/scipy/reference/signal.html
"""

import os
import warnings
import numpy as np
import wfdb
from scipy import signal
import torch
from torch.utils.data import Dataset

warnings.filterwarnings('ignore')  # Suppresses verbose WFDB annotation parser warnings

"""
Constant: VALID_AFDB_RECORDS
    Official list of the 23 complete recordings (containing `.hea`, `.dat`, and
    `.atr` files) from the MIT-BIH Atrial Fibrillation Database v1.0.0.
    Records `'00735'` and `'03665'` are omitted because PhysioNet provides only
    `.atr`, `.hea`, and `.qrs` files without `.dat` waveform data.
"""
VALID_AFDB_RECORDS = [
    '04015', '04043', '04048', '04126', '04746', '04908', '04936', '05091',
    '05121', '05261', '06426', '06453', '06995', '07162', '07859', '07879',
    '07910', '08215', '08219', '08378', '08405', '08434', '08455'
]

"""
Constants: TEST_RECORDS, VAL_RECORDS, TRAIN_RECORDS
    Frozen inter-patient split (unchanged since v09). Exposed at module level
    so auxiliary loaders reuse exactly the same patient partition.
"""
TEST_RECORDS = ('04048', '04746', '05121', '06995', '08219')
VAL_RECORDS = ('04015', '04043', '04126')
TRAIN_RECORDS = tuple(r for r in VALID_AFDB_RECORDS if r not in TEST_RECORDS and r not in VAL_RECORDS)


def ensure_afdb_downloaded(base_data_dir, records):
    """
    Function: ensure_afdb_downloaded

    Verifies local WFDB file integrity and downloads missing MIT-BIH AFDB records
    directly from PhysioNet.

    For each record in `records`, checks that all three mandatory WFDB files
    (`.hea` header, `.dat` raw waveform, and `.atr` manual rhythm annotations)
    exist on disk and have non-zero byte size. Any missing or empty record is
    retrieved via `wfdb.dl_files`.

    Parameters:
        base_data_dir (str): Target local directory path for AFDB files.
        records (list[str]): List of PhysioNet record identifiers (e.g., `VALID_AFDB_RECORDS`).

    Returns:
        None
    """
    os.makedirs(base_data_dir, exist_ok=True)
    required_exts = ('hea', 'dat', 'atr')
    missing_records = []

    for rec in records:
        for ext in required_exts:
            fpath = os.path.join(base_data_dir, f"{rec}.{ext}")
            if not os.path.exists(fpath) or os.path.getsize(fpath) == 0:
                missing_records.append(rec)
                break

    if not missing_records:
        print(f"[PhysioNet] Todos os {len(records)} registros do AFDB já estão íntegros no disco.")
        return

    print(f"[PhysioNet] Baixando {len(missing_records)} registros oficiais do MIT-BIH AFDB via terminal...")
    for idx, rec in enumerate(missing_records, 1):
        files_to_get = [f"{rec}.{ext}" for ext in required_exts]
        print(f"   -> [{idx:02d}/{len(missing_records):02d}] Baixando paciente {rec} (.hea, .dat, .atr)...")
        wfdb.dl_files('afdb', base_data_dir, files_to_get, keep_subdirs=False, overwrite=True)
    print("[PhysioNet] Download concluído e verificado com sucesso!\n")


def butter_highpass_filter(data, cutoff, fs, order=4):
    """
    Function: butter_highpass_filter

    Applies a zero-phase Butterworth high-pass IIR filter to remove baseline wander.

    Designs a digital Butterworth filter via `scipy.signal.butter` normalized by
    the Nyquist frequency (`0.5 * fs`) and applies forward-backward filtering
    via `scipy.signal.filtfilt` to achieve zero phase distortion, preserving
    P-wave and QRS morphological alignment.

    Parameters:
        data (np.ndarray): 1D raw ECG signal segment.
        cutoff (float): High-pass cutoff frequency in Hz (pipeline default: `0.5`).
        fs (float): Sampling frequency of `data` in Hz (e.g., `250.0`).
        order (int, optional): Butterworth filter order. Defaults to `4`.

    Returns:
        np.ndarray: Baseline-corrected 1D ECG signal.

    See Also:
        https://docs.scipy.org/doc/scipy/reference/signal.html
    """
    nyq = 0.5 * fs
    normal_cutoff = cutoff / nyq
    b, a = signal.butter(order, normal_cutoff, btype='high', analog=False)
    filtered_data = signal.filtfilt(b, a, data)
    return filtered_data


def butter_lowpass_filter(data, cutoff, fs, order=4):
    """
    Function: butter_lowpass_filter

    Applies a zero-phase Butterworth low-pass anti-aliasing guard filter.

    Attenuates high-frequency components (such as EMG noise and power-line
    interference) above `cutoff` before downsampling to `target_fs` (60 Hz,
    Nyquist = 30 Hz), satisfying the Nyquist-Shannon sampling theorem.

    Parameters:
        data (np.ndarray): 1D ECG signal segment.
        cutoff (float): Low-pass cutoff frequency in Hz (pipeline default: `28.0`).
        fs (float): Sampling frequency of `data` in Hz.
        order (int, optional): Butterworth filter order. Defaults to `4`.

    Returns:
        np.ndarray: Band-limited 1D ECG signal with zero phase distortion.
    """
    nyq = 0.5 * fs
    normal_cutoff = cutoff / nyq
    b, a = signal.butter(order, normal_cutoff, btype='low', analog=False)
    filtered_data = signal.filtfilt(b, a, data)
    return filtered_data


def preprocess_ecg_segment(segment, orig_fs, target_fs=60):
    """
    Function: preprocess_ecg_segment

    Executes the full DSP conditioning chain on a single ECG window.

    Processing stages:
        1. *Baseline Wander Removal*: 4th-order Butterworth high-pass at 0.5 Hz.
        2. *Anti-Aliasing Guard*: 4th-order Butterworth low-pass at 28.0 Hz
           when `orig_fs > target_fs` (guarding the 30 Hz Nyquist limit).
        3. *Spectral Resampling*: Resamples to `target_fs` (60 Hz) using
           `scipy.signal.resample` (FFT-based spectral truncation/zero-padding).
        4. *Z-Score Normalization*: Standardizes each window to zero mean and
           unit variance (`(x - mean) / std`) for electrode-gain invariance.
           Returns a zero-filled vector if `std <= 1e-6` to prevent division
           by zero.

    Notes:
        For post-silicon ASIC verification, the float32 output of this function
        is symmetrically quantized to INT8 using the Golden Model input scale
        (`Scale_x`) prior to serial transmission over `data_in`.

    Parameters:
        segment (np.ndarray): Raw 1D ECG window (e.g., 6250 samples at 250 Hz).
        orig_fs (float): Original recording sampling rate in Hz.
        target_fs (int, optional): Target sampling rate in Hz. Defaults to `60`.

    Returns:
        np.ndarray: Normalized 1D ECG array of length `int(len(segment) * target_fs / orig_fs)`.
    """
    filtered = butter_highpass_filter(segment, cutoff=0.5, fs=orig_fs, order=4)

    if orig_fs > target_fs:
        filtered = butter_lowpass_filter(filtered, cutoff=28.0, fs=orig_fs, order=4)

    if orig_fs != target_fs:
        num_samples = int(len(filtered) * target_fs / orig_fs)
        resampled = signal.resample(filtered, num_samples)
    else:
        resampled = filtered

    mean_val = np.mean(resampled)
    std_val = np.std(resampled)
    if std_val > 1e-6:
        normalized = (resampled - mean_val) / std_val
    else:
        normalized = np.zeros_like(resampled)

    return normalized


def extract_windows_from_records(records, base_data_dir, target_fs, window_sec, max_per_patient_class=800,
                                 channel=0, return_ids=False):
    """
    Function: extract_windows_from_records

    Extracts pure, rhythm-verified, and per-patient-balanced ECG windows from
    local WFDB recordings.

    Execution steps per patient record:
        1. Reads channel 0 (`channels=[0]`) via `wfdb.rdrecord` and `.atr`
           rhythm annotations via `wfdb.rdann`.
        2. Constructs a sample-accurate `rhythm_map` (`int8` array initialized
           to `-1`) from `ann.sample` and `ann.aux_note`:
               - `'(AFIB'` -> `1` (Atrial Fibrillation)
               - `'(N'`    -> `0` (Normal Sinus Rhythm)
               - Other rhythms (e.g., `'(AFL'`, `'(J'`) -> `-1` (excluded)
        3. Slides non-overlapping windows of `step = int(window_sec * fs)`
           samples and retains only 100% pure windows (`np.all(win_rhythm == 1)`
           or `np.all(win_rhythm == 0)`), eliminating transition artifacts.
        4. Applies uniform temporal subsampling via `np.linspace` whenever a
           class exceeds `max_per_patient_class` within a single patient.
        5. Rejects segments containing `NaN` or `std(raw_segment) <= 1e-5`,
           runs `preprocess_ecg_segment`, and appends valid `window_samples`
           vectors.

    Parameters:
        records (list[str]): Patient record IDs to process.
        base_data_dir (str): Local directory containing `.hea`, `.dat`, `.atr`.
        target_fs (int): Target sampling frequency in Hz (e.g., `60`).
        window_sec (int): Window duration in seconds (e.g., `25`).
        max_per_patient_class (int, optional): Maximum windows per class per
            patient to prevent single-subject dominance. Defaults to `800`.
        channel (int, optional): AFDB lead index (`0` = ECG1, the lead streamed
            to the ASIC; `1` = ECG2). Both leads share the same rhythm
            annotations, so ECG2 windows are used only as extra *training*
            morphologies. Defaults to `0` (original behaviour).
        return_ids (bool, optional): Also return the record id of every window.
            Defaults to `False`.

    Returns:
        tuple[np.ndarray, np.ndarray]: `(X_all, y_all)` cast to `np.float32`,
            with shapes `[N, target_fs * window_sec]` and `[N]`.
    """
    X_all, y_all, id_all = [], [], []
    window_samples = target_fs * window_sec

    for rec in records:
        local_rec_path = os.path.join(base_data_dir, rec)
        try:
            record = wfdb.rdrecord(local_rec_path, channels=[channel])
            ann = wfdb.rdann(local_rec_path, 'atr')
            sig = record.p_signal.flatten()
            fs = record.fs
            step = int(window_sec * fs)

            rhythm_map = np.full(len(sig), -1, dtype=np.int8)
            current_label = -1
            last_idx = 0

            for samp_idx, note in zip(ann.sample, ann.aux_note):
                clean_note = note.strip('\x00').strip()
                if clean_note:
                    rhythm_map[last_idx:samp_idx] = current_label

                    if clean_note.startswith('(AFIB'):
                        current_label = 1
                    elif clean_note.startswith('(N'):
                        current_label = 0
                    else:
                        current_label = -1
                    last_idx = samp_idx

            rhythm_map[last_idx:] = current_label

            afib_starts, norm_starts = [], []
            for i in range(0, len(sig) - step, step):
                win_rhythm = rhythm_map[i : i + step]
                if np.all(win_rhythm == 1):
                    afib_starts.append(i)
                elif np.all(win_rhythm == 0):
                    norm_starts.append(i)

            for label_val, starts in [(1, afib_starts), (0, norm_starts)]:
                if len(starts) > max_per_patient_class:
                    idx_sel = np.linspace(0, len(starts) - 1, max_per_patient_class, dtype=int)
                    starts = [starts[k] for k in idx_sel]

                for i in starts:
                    raw_segment = sig[i : i + step]
                    if not np.isnan(raw_segment).any() and np.std(raw_segment) > 1e-5:
                        clean_seg = preprocess_ecg_segment(raw_segment, orig_fs=fs, target_fs=target_fs)
                        if len(clean_seg) == window_samples:
                            X_all.append(clean_seg)
                            y_all.append(label_val)
                            id_all.append(rec)

            print(f"   Paciente {rec}: {min(len(afib_starts), max_per_patient_class):4d} AFib | "
                  f"{min(len(norm_starts), max_per_patient_class):4d} Normal")

        except Exception as e:
            print(f"Arquivo não encontrado ou erro no disco: {local_rec_path} - {e}")

    if return_ids:
        return np.array(X_all, dtype=np.float32), np.array(y_all, dtype=np.float32), np.array(id_all)
    return np.array(X_all, dtype=np.float32), np.array(y_all, dtype=np.float32)


def fetch_inter_patient_data(target_fs=60, window_sec=25, return_patient_ids=False):
    """
    Function: fetch_inter_patient_data

    Orchestrates PhysioNet AFDB download and strict inter-patient dataset
    partitioning (zero patient overlap across splits).

    Split allocation:
        - *Train (15 patients)*: Remaining records in `VALID_AFDB_RECORDS`
          (`max_per_patient_class=800`).
        - *Validation (3 patients)*: `['04015', '04043', '04126']`
          (`max_per_patient_class=800`), used to guide Early Stopping.
        - *Test (5 patients)*: `['04048', '04746', '05121', '06995', '08219']`
          (`max_per_patient_class=1000`), held out for final unseen evaluation.

    Parameters:
        target_fs (int, optional): Target sampling rate in Hz. Defaults to `60`.
        window_sec (int, optional): Window duration in seconds. Defaults to `25`.
        return_patient_ids (bool, optional): If `True`, appends a 7th element
            `(id_train, id_val, id_test)` with the record id of every window.
            Defaults to `False` (original 6-tuple, used by `export_weights.py`).

    Returns:
        tuple[np.ndarray, ...]: `(X_train, y_train, X_val, y_val, X_test, y_test)`
            as `np.float32` arrays (plus the id tuple if requested).
    """
    print("Iniciando extração DSP inter-paciente (Apenas AFDB)")

    current_dir = os.path.dirname(os.path.abspath(__file__))
    base_data_dir = os.path.abspath(os.path.join(current_dir, "..", "data", "afdb-1.0.0"))

    ensure_afdb_downloaded(base_data_dir, VALID_AFDB_RECORDS)

    test_records = list(TEST_RECORDS)
    val_records = list(VAL_RECORDS)
    train_records = list(TRAIN_RECORDS)

    print(f"Extraindo treino ({len(train_records)} pacientes):")
    X_train, y_train, id_train = extract_windows_from_records(
        train_records, base_data_dir, target_fs, window_sec, max_per_patient_class=800, return_ids=True
    )

    print(f"\nExtraindo validação ({len(val_records)} pacientes para guiar o Early Stopping):")
    X_val, y_val, id_val = extract_windows_from_records(
        val_records, base_data_dir, target_fs, window_sec, max_per_patient_class=800, return_ids=True
    )

    print(f"\nExtraindo teste ({len(test_records)} pacientes inéditos trancados no cofre):")
    X_test, y_test, id_test = extract_windows_from_records(
        test_records, base_data_dir, target_fs, window_sec, max_per_patient_class=1000, return_ids=True
    )

    if return_patient_ids:
        return X_train, y_train, X_val, y_val, X_test, y_test, (id_train, id_val, id_test)
    return X_train, y_train, X_val, y_val, X_test, y_test


def fetch_auxiliary_lead_train_data(target_fs=60, window_sec=25, channel=1, return_ids=False):
    """
    Function: fetch_auxiliary_lead_train_data

    Extracts the secondary AFDB lead (ECG2 by default) for the *training*
    patients only, with the same DSP chain and per-patient caps used by
    `fetch_inter_patient_data`. Validation and test patients are never read,
    so the inter-patient isolation is preserved.

    Rationale:
        The ASIC receptive field spans only ~1-2 heartbeats, so the network
        easily memorizes patient-specific QRS/T morphology instead of rhythm
        irregularity. Feeding a second lead of the *same* rhythm (same labels)
        doubles morphological diversity at no labelling cost and pushes the
        network toward lead-invariant AFib cues.

    Parameters:
        target_fs (int, optional): Target sampling rate in Hz. Defaults to `60`.
        window_sec (int, optional): Window duration in seconds. Defaults to `25`.
        channel (int, optional): AFDB lead index. Defaults to `1` (ECG2).
        return_ids (bool, optional): Also return the record id per window.

    Returns:
        tuple[np.ndarray, np.ndarray]: `(X_train_aux, y_train_aux)` as `np.float32`
            (plus the record-id array if `return_ids`).
    """
    current_dir = os.path.dirname(os.path.abspath(__file__))
    base_data_dir = os.path.abspath(os.path.join(current_dir, "..", "data", "afdb-1.0.0"))
    ensure_afdb_downloaded(base_data_dir, VALID_AFDB_RECORDS)

    print(f"\nExtraindo derivação auxiliar ECG{channel + 1} do treino ({len(TRAIN_RECORDS)} pacientes):")
    return extract_windows_from_records(
        TRAIN_RECORDS, base_data_dir, target_fs, window_sec, max_per_patient_class=800, channel=channel,
        return_ids=return_ids,
    )


def auditar_dataset(X, y, nome_split="Train"):
    """
    Function: auditar_dataset

    Performs statistical integrity and class-balance auditing on an extracted
    dataset split.

    Checks and prints:
        1. Global AFib vs. Normal class counts and percentages.
        2. Post-filter all-zero windows (`std < 1e-6`).
        3. Partially flat windows (>5% of samples with `|diff| < 1e-3`).
        4. Extreme amplitude outliers (>15 standard deviations) caused by
           step-discontinuity filter ringing.

    Parameters:
        X (np.ndarray): Preprocessed ECG windows with shape `[N, L]`.
        y (np.ndarray): Binary ground-truth labels with shape `[N]`.
        nome_split (str, optional): Split label for console logging. Defaults to `"Train"`.

    Returns:
        None
    """
    total = len(X)
    n_afib = int(np.sum(y == 1))
    n_norm = int(np.sum(y == 0))

    stds = np.std(X, axis=1)
    idx_zeradas = np.where(stds < 1e-6)[0]

    diffs = np.abs(np.diff(X, axis=1))
    frac_plano = np.mean(diffs < 1e-3, axis=1)
    idx_planos = np.where((frac_plano > 0.05) & (stds >= 1e-6))[0]

    max_abs = np.max(np.abs(X), axis=1)
    idx_picos = np.where(max_abs > 15.0)[0]

    print(f"=== Auditoria [{nome_split}] ===")
    print(f"Total: {total} janelas | AFib: {n_afib} ({100*n_afib/total:.1f}%) | Normal: {n_norm} ({100*n_norm/total:.1f}%)")
    print(f"  - Janelas 100% zeradas:        {len(idx_zeradas):4d} ({100*len(idx_zeradas)/total:.2f}%)")
    print(f"  - Janelas com trecho plano:    {len(idx_planos):4d} ({100*len(idx_planos)/total:.2f}%)")
    print(f"  - Janelas com pico/ringing>15: {len(idx_picos):4d} ({100*len(idx_picos)/total:.2f}%)\n")


class ECGDataset(Dataset):
    """
    Class: ECGDataset

    PyTorch `Dataset` wrapper formatted for the 1D-CNN hardware-aware model
    (`afib_target_top`).

    Reshapes input arrays into single-channel 1D tensors `[N, 1, 1500]` and
    target labels into `[N, 1]` using `torch.float32` precision.

    Variables:
        X (torch.Tensor): Single-channel ECG tensor of shape `(N, 1, 1500)`
            and dtype `torch.float32`.
        y (torch.Tensor): Binary rhythm label tensor of shape `(N, 1)` and
            dtype `torch.float32` (`1.0` = AFib, `0.0` = Normal).
    """

    def __init__(self, X, y):
        """
        Method: __init__

        Initializes the dataset tensors by inserting the channel dimension
        (`dim=1`) required by `torch.nn.Conv1d`.

        Parameters:
            X (np.ndarray): Preprocessed ECG matrix of shape `(N, 1500)`.
            y (np.ndarray): Binary label vector of shape `(N,)`.
        """
        self.X = torch.tensor(X, dtype=torch.float32).unsqueeze(1)
        self.y = torch.tensor(y, dtype=torch.float32).unsqueeze(1)

    def __len__(self):
        """
        Method: __len__

        Returns the total number of ECG windows in the dataset.

        Returns:
            int: Number of samples `N`.
        """
        return len(self.X)

    def __getitem__(self, idx):
        """
        Method: __getitem__

        Retrieves the `(signal, label)` sample pair at index `idx`.

        Parameters:
            idx (int): Sample index in `[0, len(self) - 1]`.

        Returns:
            tuple[torch.Tensor, torch.Tensor]: Tuple `(X[idx], y[idx])` with
                shapes `(1, 1500)` and `(1,)`.
        """
        return self.X[idx], self.y[idx]
