# VentiSoC — ECG Arrhythmia Detection with Hardware-Optimized 1D CNNs

![Status](https://img.shields.io/badge/Status-In%20Development-yellow)
![PyTorch](https://img.shields.io/badge/PyTorch-2.x-EE4C2C?logo=pytorch&logoColor=white)
![TensorFlow](https://img.shields.io/badge/TensorFlow-Keras-FF6F00?logo=tensorflow&logoColor=white)
![Vitis HLS](https://img.shields.io/badge/Xilinx-Vitis%20HLS-004B87)
![SystemVerilog](https://img.shields.io/badge/Hardware-SystemVerilog%20%2F%20UVM-brightgreen)
![ASIC](https://img.shields.io/badge/ASIC-TSMC%2065nm%20LP-blue)

Undergraduate thesis (B.Sc. in Electronic Engineering, University of Brasília — UnB). The project covers training, pruning, quantization and hardware implementation of one-dimensional convolutional neural networks (1D CNNs) that detect cardiac arrhythmias in electrocardiogram (ECG) signals. The hardware is integrated into a low-cost SoC built around the NEORV32 RISC-V processor.

The repository contains two independent applications:

| Application | Code | Task | Implemented in hardware? |
| :--- | :---: | :--- | :---: |
| **Ventricular Fibrillation** | `vf` | 3 classes: Normal / VF / Noise | Yes: RTL + UVM + synthesis, and an HLS IP for FPGA |
| **Atrial Fibrillation** | `af` | Binary: Normal / AF | Yes: RTL + UVM, targeting a TSMC 65 nm LP tape-out |

The software and hardware architecture of both applications is described, with diagrams, in [`doc/architecture.md`](doc/architecture.md).

---

## Overview

Ventricular fibrillation is a medical emergency with high mortality, and atrial fibrillation is the most common sustained arrhythmia. In both cases a fast and reliable diagnosis is decisive. Implantable devices and wearable or bedside monitors require:

1. **Low latency** and deterministic real-time processing.
2. **High energy and area efficiency**, with minimal power and logic resources.
3. **Robustness to clinical noise**, such as baseline wander, muscle noise, electrode noise and power-line interference.

### Common methodology (model stages)

The models of each application follow the same progression, reflected in the layout of `ml/<app>/`:

| Stage | Directory | Description |
| :--- | :--- | :--- |
| **Baseline** | `baseline/` | Replication of the state-of-the-art model (Phukan et al., 2025): 5 convolutional layers with 3×1 kernels (Table II of the paper). This is the metrics reference. |
| **Baseline with leakage** | `baseline_leakage/` *(VF only)* | The same replication with a random data split (`--mode leakage`), reproducing the data leakage the paper itself acknowledges. It only serves to show the difference from a patient-level split. |
| **Optimized software** | `optim_sw/` | Software-only architecture variations, aiming for better metrics than the state of the art and sizing the computational cost. |
| **Hardware target** | `target_hw/` | Compact, hardware-aware model (pruning, BN folding, fixed-point quantization). It is the source of the RTL/HLS parameters and of the verification vectors. |

Only the `target_hw/` models are implemented in hardware, so `hw/` and `sw/` only contain applications that have a `target_hw`.

---

## Models

### VF — Ventricular Fibrillation (`ml/vf/`)

| Feature | `baseline_leakage/` | `baseline/` | `target_hw/` |
| :--- | :--- | :--- | :--- |
| **Status** | Done | Done | Done: HLS IP generated; RTL with 20 UVM runs without `UVM_ERROR`/`UVM_FATAL` (`hw/vf/frontend/logs/`, local only) |
| **Framework** | TensorFlow / Keras | TensorFlow / Keras | PyTorch → hls4ml / hand-written RTL |
| **Classes (label)** | 0 = VT/VF, 1 = Normal, 2 = Noise | 0 = VT/VF, 1 = Normal, 2 = Noise | 0 = Normal, 1 = VF, 2 = Noise |
| **Databases (PhysioNet)** | `mitdb`, `cudb`, `nstdb` | `mitdb`, `cudb`, `nstdb` (`download_data.py` also downloads `vfdb`) | `mitdb`, `cudb`, `nstdb` |
| **Sampling / window** | 250 Hz / 1250 samples (5 s) | 250 Hz / 1250 samples (5 s) | 250 Hz / 1250 samples for training; 1000 samples in HLS/RTL (see [Known Divergences](#known-divergences)) |
| **Preprocessing** | Butterworth high-pass (order 4, 1 Hz) + per-window normalization | Butterworth high-pass (order 4, 1 Hz) + per-window normalization | Linear resampling + zero-phase Butterworth band-pass (0.5–25 Hz, order 4) |
| **Architecture** | 5× [Conv1D(k=3) + LeakyReLU + MaxPool(3)] with 8/16/32/64/128 filters → Dense 32/16/8 → Softmax(3) | Same as `baseline_leakage` | 3 Conv1D + BN + ReLU blocks (see topology table below) |
| **Data split** | Random (with leakage) | By patient (no leakage) | By patient |
| **Training** | Adam, class weights | Adam, class weights | Focal loss + data augmentation, fine-tuning after L1 pruning |
| **Quantization** | — | — | Fixed point Q6.10 (16 bits); stimuli scaled Q10 (×1024) |
| **Metrics (test)** | Accuracy 100 % (829 windows), macro F1 0.99 | Accuracy 92 % (1762 windows), macro F1 0.88; VT/VF recall 0.70 | Accuracy 87.65 %, VF sensitivity 98.64 %, VF precision 83.46 %, Normal specificity 68.92 %, macro F1 87.89 % |

> There is no `optim_sw/` stage for VF in the repository. The original unpruned model (16/32/48 filters, `cnn_fv_pytorch_melhor_3classes.pt`) is kept in `target_hw/weights/` (local only) and has no versioned training script.

#### Topology and pruning of the VF `target_hw` model

Structured magnitude pruning (L1, `prune_cnn_vf.py`) keeps 40 % of the filters of each convolutional layer.

| Layer | Original | Pruned | Kernel / padding | Activation / pooling |
| :--- | :---: | :---: | :---: | :---: |
| **Input** | 1 × 1250 | 1 × 1250 (1 × 1000 in HLS/RTL) | — | — |
| **Conv1D_1 + BN** | 16 filters | **6 filters** | k=11, p=5 | ReLU + MaxPool(5) |
| **Conv1D_2 + BN** | 32 filters | **12 filters** | k=7, p=3 | ReLU + MaxPool(5) |
| **Conv1D_3 + BN** | 48 filters | **19 filters** | k=5, p=2 | ReLU + AdaptiveAvgPool(1)¹ |
| **Classifier** | Linear(48, 3) | **Linear(19, 3)** | — | Dropout(0.4) + logits |

¹ In the RTL the global pooling is an `average_pooling_1d` with `POOL_SIZE = 40` in `cnn_top.sv`, which corresponds to a 1000-sample window (1000 / 5 / 5 = 40). With 1250 samples the value would be 50.

#### Hardware implementations (VF)

| Flow | Location | Details |
| :--- | :--- | :--- |
| **HLS (FPGA)** | `ml/vf/target_hw/hls/` | hls4ml → Vitis HLS, target Zynq-7000 `xc7z020clg400-1` (PYNQ-Z2), `io_stream` (AXI4-Stream). Global precision `ap_fixed<16,6>`; classifier `ap_fixed<18,8>` with `ReuseFactor = 57`; convolutions with reuse `11 / 42 / 60`. |
| **Hand-written RTL (ASIC)** | `hw/vf/frontend/rtl/` | `cnn_top.sv` with an AXI4-Stream interface (backpressure), Q6.10, 37-bit accumulators, weights in `weights_pkg.sv`. |
| **Verification** | `hw/vf/frontend/uvm_tb/` | UVM with a bit-true scoreboard against the golden model (TorchScript/DPI-C, `hw/vf/frontend/ref_model/`), coverage in Cadence Xcelium/IMC (`run_imc.sh`). Testplan: [`doc/hw_docs/spec_vf/TESTPLAN_AND_SPECS.md`](doc/hw_docs/spec_vf/TESTPLAN_AND_SPECS.md). |
| **Logic synthesis** | `hw/vf/backend/synthesis/` | Cadence Genus (`fv_detection.tcl`, `run_first.tcl`, `run_seeds.tcl`) with the `gsclib045` library (Cadence GPDK 45 nm). |
| **Firmware (SoC)** | `sw/vf/neorv32/` | Bare-metal C firmware for NEORV32: streams the ECG windows to the accelerator over AXI4-Stream (SLINK) and takes the argmax of the 3 logits. `sw/vf/data_test/` generates the validation `ecg_data.h`. |

---

### AF — Atrial Fibrillation (`ml/af/`)

| Feature | `baseline/` | `optim_sw/` | `target_hw/` |
| :--- | :--- | :--- | :--- |
| **Status** | Planned | Planned | Tape-out candidate (`v17_TapeOutCandidate_SAM_CleanDSP_60HzASIC`) |
| **Framework** | — | — | PyTorch |
| **Classes (label)** | — | — | 0 = Normal, 1 = AF (`pred_out = 1` ⇔ logit ≥ 0) |
| **Database (PhysioNet)** | — | — | MIT-BIH AFDB v1.0.0 (`afdb`) |
| **Data split** | — | — | Inter-patient: 15 training, 3 validation, 5 test patients |
| **Sampling / window** | — | — | 60 Hz / 1500 samples (25 s, no overlap) |
| **Preprocessing (host DSP)** | — | — | Butterworth high-pass (0.5 Hz, order 4), anti-aliasing low-pass (28 Hz, order 4), resampling to 60 Hz, per-window z-score, INT8 input quantization |
| **Architecture** | — | — | `AFib_ASIC`: 3 blocks [Conv1d(k=5, p=2) + BN + ReLU + MaxPool(3,3)] with 4/8/16 channels → GAP → Linear(16, 1); **921 parameters** |
| **Training** | — | — | Friendly-SAM + AdamW, EMA, *bounded KL loss* (logits within ±4), exact BN recalibration and a validation-calibrated threshold (0.567) |
| **Quantization** | — | — | Symmetric INT8 (PTQ) with BN folding, INT21 accumulator, requantization shifts 8/7/8 and GAP `>> 6` |
| **Metrics (test, FP32)** | — | — | Accuracy 87.29 %, ROC-AUC 97.08 %, G-Mean 88.43 %, sensitivity 95.94 %, specificity 81.50 %, F1 (AF) 85.81 % (6638 windows; TP 2551 / FP 736 / TN 3243 / FN 108) |
| **Metrics (INT8 bit-true)** | — | — | To be recorded (`[ASIC INT8]` line of `export_weights.py`) |

The changes from `v1` to `v17`, with the metrics of every version and the root cause analyses, are in [`doc/ml_docs/af_training_rca/`](doc/ml_docs/af_training_rca/README.md).

#### Topology of the AF `target_hw` model

| Block | Layers | Output | Parameters | Hardware mapping |
| :--- | :--- | :---: | :---: | :--- |
| **Input** | — | 1 × 1500 | — | Serial INT8 samples |
| **Block 1** | Conv1d(1,4,5,p=2), BN(4), ReLU, MaxPool(3,3) | 4 × 500 | 24 + 8 | LB1, folded MAC, clamp, pool tracker 1 |
| **Block 2** | Conv1d(4,8,5,p=2), BN(8), ReLU, MaxPool(3,3) | 8 × 166 | 168 + 16 | LB2, folded MAC, clamp, pool tracker 2 |
| **Block 3** | Conv1d(8,16,5,p=2), BN(16), ReLU, MaxPool(3,3) | 16 × 55 | 656 + 32 | LB3, folded MAC, clamp, pool tracker 3 |
| **Head** | AdaptiveAvgPool1d(1), Dropout, Linear(16,1) | 1 | 17 | GAP registers, `>> 6`, folded MAC, sign |
| **Total** | | | **921** | 836 INT8 weights, 29 INT21 biases, 3 shifts |

#### Hardware implementation (AF)

| Item | Specification |
| :--- | :--- |
| **Target technology** | TSMC 65 nm LP (MPW), with at most 8 signal pins |
| **Interface** | 8 pins: `clk`, `rst_n`, `en`, `valid_in`, `data_in` (serial, MSB first), `valid_out`, `pred_out`, `busy` |
| **Clock** | 10 MHz nominal, single clock pin; the datapath clock is gated in `IDLE`, and the host may stop `clk` while `busy = 0` |
| **Datapath** | One folded 8×8 → 21-bit MAC, time-multiplexed; fixed parameters in `afib_params.svh` (generated, with a consistency hash) |
| **Performance** | 215,296 MACs per window; end-of-window latency of 1549 cycles (154.9 µs); about 24 ms of processing per window at 10 MHz; duty cycle 0.096 % |
| **Estimated area** | ≈ 956 flip-flops |
| **RTL** | `hw/af/frontend/rtl/` (`afib_target_top.sv`, `fsm.sv`, `folded_mac.sv`, `shift_reg.sv`, `out_reg.sv`, `afib_clock_gate.sv`) |
| **Specification** | [`doc/hw_docs/spec_af/af_spec.tex`](doc/hw_docs/spec_af/af_spec.tex) (Rev. 1.2) |
| **Verification** | UVM on Synopsys VCS/Verdi (`hw/af/frontend/Makefile`), C reference model through DPI-C and bit-true vectors per checkpoint (CP0–CP9). Plan: [`doc/hw_docs/vplan_af/af_vplan.tex`](doc/hw_docs/vplan_af/af_vplan.tex) (Rev. 2.0). Last regression: 19 tests × 3 seeds, 57/57 PASS. |
| **Back end** | `hw/af/backend/` (to do) |
| **Firmware (host DSP)** | Not implemented yet. The specification moves the preprocessing to the NEORV32 host. |

---

## Repository Layout

```text
.
├── doc/
│   ├── architecture.md                # SW/HW architecture diagrams (Mermaid)
│   ├── dv_docs/root_cause_analysis/   # VF: verification RCAs (RCA-001..005) and RCA template
│   ├── hw_docs/
│   │   ├── spec_af/af_spec.tex        # AF: micro-architecture specification (Rev. 1.2)
│   │   ├── vplan_af/af_vplan.tex      # AF: verification plan (Rev. 2.0)
│   │   └── spec_vf/TESTPLAN_AND_SPECS.md  # VF: functional specification and testplan
│   ├── ml_docs/af_training_rca/       # AF: training version history and RCAs (AF-ML-RCA-001..003)
│   └── sw_docs/                       # (empty)
│
├── ml/
│   ├── af/
│   │   ├── baseline/                  # (planned)
│   │   ├── optim_sw/                  # (planned)
│   │   └── target_hw/
│   │       ├── src/                   # Single source of truth for the AF model and exporter
│   │       │   ├── dsp_pipeline.py    # AFDB download, 60 Hz DSP and inter-patient split
│   │       │   ├── model.py           # AFib_ASIC topology (921 parameters)
│   │       │   ├── train.py           # SAM/EMA/KL training and threshold calibration
│   │       │   ├── export_weights.py  # BN folding, INT8 PTQ, afib_params.svh/.h, tb_vectors
│   │       │   ├── afib_golden.py     # Bit-true NumPy model (checkpoints CP0..CP9)
│   │       │   ├── afib_export_ext/   # C model (DPI-C), sched_model.py and selftest
│   │       │   └── tb_vectors/        # Clinical vectors generated for the UVM testbench
│   │       ├── weights/               # Checkpoints per version (v02..v17); quantized_weights/ = copy of the exported afib_params.svh
│   │       ├── metrics/  images/      # Metrics and plots per version (not tracked by git)
│   │       └── data/                  # afdb-1.0.0, nsrdb-1.0.0 (not tracked by git)
│   │
│   └── vf/
│       ├── baseline/                  # Phukan et al. replicated, patient-level split
│       │   ├── src/ (download_data.py, train.py)
│       │   └── models/  results/  data/
│       ├── baseline_leakage/          # Phukan et al. replicated, strict/leakage modes
│       │   ├── src/ (data_download.py, model_replicated.py)
│       │   └── models/  results/  data/
│       └── target_hw/                 # Pruned CNN 6/12/19
│           ├── src/
│           │   ├── model.py           # Dataset, model and focal-loss fine-tuning
│           │   ├── prune_cnn_vf.py    # L1 structured pruning (16/32/48 → 6/12/19)
│           │   ├── export_model.py    # TorchScript golden model (DPI-C)
│           │   ├── export_weights.py  # Generates rtl/weights_pkg.sv (Q6.10)
│           │   ├── export_mitbih_stimuli.py  # Verification stimuli (Q10)
│           │   └── convert_hls4ml.py  # hls4ml / Vitis HLS conversion
│           ├── hls/                   # hls4ml/Vitis HLS project (firmware/, tb_data/)
│           ├── rtl/weights_pkg.sv
│           └── weights/  results/  data/  # *.pt and data/ not tracked by git
│
├── hw/
│   ├── af/
│   │   ├── frontend/
│   │   │   ├── rtl/                   # SystemVerilog RTL of the AF accelerator
│   │   │   ├── tb/                    # UVM: agent, env, seq, test, cov, scripts
│   │   │   ├── afib_export_ext/       # Copy of the exporter + C/DPI-C reference model used by the TB
│   │   │   └── Makefile               # VCS flow: vectors, comp, sim, regress, cov
│   │   └── backend/                   # (to do)
│   └── vf/
│       ├── frontend/
│       │   ├── rtl/                   # cnn_top.sv and layers (AXI4-Stream, Q6.10)
│       │   ├── uvm_tb/                # UVM testbench
│       │   ├── ref_model/             # Golden model, DPI-C wrapper, train_cnn_vf.py
│       │   └── run_imc.sh  clean.sh  debug_waves.tcl
│       └── backend/synthesis/         # Genus: constraints/, scripts/, work/, reports/
│
├── sw/
│   └── vf/
│       ├── neorv32/                   # Bare-metal SoC firmware (src/, out_files/)
│       └── data_test/                 # Generator of the validation ecg_data.h
│
├── ref/hw_optimized/                  # Reference papers (PDFs not tracked by git)
├── .gitignore
└── README.md
```

### Sources of truth and copies

| Artifact | Source | Copies (must stay identical) |
| :--- | :--- | :--- |
| AF exporter and golden model | `ml/af/target_hw/src/{export_weights,afib_golden}.py` | `hw/af/frontend/afib_export_ext/` |
| AF C/DPI-C model, `sched_model.py`, selftest | `ml/af/target_hw/src/afib_export_ext/` | `hw/af/frontend/afib_export_ext/` |
| AF parameters (generated, never edit by hand) | `ml/af/target_hw/src/afib_params.svh` | `hw/af/frontend/rtl/afib_params.svh`, `ml/af/target_hw/weights/quantized_weights/afib_params.svh` |
| VF weights package (generated) | `ml/vf/target_hw/src/export_weights.py` → `ml/vf/target_hw/rtl/weights_pkg.sv` | `hw/vf/frontend/{rtl,uvm_tb,ref_model}/weights_pkg.sv` |

---

## Databases (PhysioNet)

| Database | Use |
| :--- | :--- |
| **MIT-BIH Arrhythmia Database (`mitdb`)** | VF: normal rhythm and baseline arrhythmias |
| **Creighton University Ventricular Tachyarrhythmia Database (`cudb`)** | VF: ventricular tachycardia and fibrillation episodes |
| **MIT-BIH Noise Stress Test Database (`nstdb`)** | VF: electrode (`em`), muscle (`ma`) and baseline-wander (`bw`) noise |
| **MIT-BIH Malignant Ventricular Ectopy Database (`vfdb`)** | VF: downloaded by `ml/vf/baseline/src/download_data.py` |
| **MIT-BIH Atrial Fibrillation Database (`afdb`)** | AF: inter-patient training, validation and test |
| **MIT-BIH Normal Sinus Rhythm Database (`nsrdb`)** | AF: downloaded into `ml/af/target_hw/data/` but not used by the pipeline yet |

---

## How to Run

### Prerequisites

```bash
pip install torch numpy scipy matplotlib seaborn scikit-learn wfdb hls4ml tensorflow
```

EDA tools: Xilinx Vitis HLS (VF/FPGA), Cadence Xcelium/IMC/Genus (VF/ASIC) and Synopsys VCS/Verdi (AF).

### VF — Baselines

```bash
cd ml/vf/baseline/src
python download_data.py
python train.py --epochs 32 --batch_size 32

cd ../../baseline_leakage/src
python model_replicated.py --mode strict    # patient-level split
python model_replicated.py --mode leakage   # random split (reproduces the paper)
```

### VF — Hardware model

```bash
cd ml/vf/target_hw/src
python prune_cnn_vf.py                          # 16/32/48 → 6/12/19 (needs weights/cnn_fv_pytorch_melhor_3classes.pt)
python model.py --epochs 45 --lr 1e-4           # fine-tuning (focal loss + augmentation)
python export_model.py                          # TorchScript golden model for DPI-C
python export_weights.py                        # rtl/weights_pkg.sv
python export_mitbih_stimuli.py                 # Q10 stimuli
python convert_hls4ml.py                        # HLS IP for xc7z020clg400-1
```

### AF — Hardware model and verification

```bash
cd ml/af/target_hw/src
python train.py                                         # training and calibration
python export_weights.py --num-vectors 32 --num-boundary 16   # afib_params.svh/.h + tb_vectors

cd ../../../../hw/af/frontend
python3 afib_export_ext/selftest_afib_golden.py         # cross-check of the 4 implementations
make vectors && make comp
make regress SEEDS="1 2 3"                              # V1/V2/V3, summary in build/regress.log
make cov                                                # URG reports with waivers
```

> Before compiling, copy the `afib_params.svh` generated in `ml/af/target_hw/src/` to `hw/af/frontend/rtl/`. Never edit this file by hand. The coverage waivers (`hw/af/frontend/tb/cov/`) are valid only for `AFIB_PARAM_HASH32 = 772D2AC1`.

---

## Known Divergences

### Resolved

- **VF firmware labels.** `sw/vf/neorv32/src/main.c` named class 1 "Noise" and class 2 "Fibrillation", while Python uses `1 = VF` and `2 = Noise`. The numeric argmax already matched the Python labels, provided the SoC glue (not in the repository) splits the 48-bit FC output LSB-first into the two SLINK words (logit *i* is in bits `[16*i +: 16]`); the macros, variables and comments are now `LABEL_VF = 1` and `LABEL_NOISE = 2`.
- **VF technology in the testplan.** The testplan said CMOS 65 nm; it now states the 45 nm `gsclib045` library used by the synthesis scripts.
- **File names.** Portuguese or misspelled file names were renamed together with every reference: `sinding_window_buffer.v` → `sliding_window_buffer.v`, `podar_cnn_fv.py` → `prune_cnn_vf.py`, `exporta_mitbih.py` → `export_mitbih_stimuli.py`, `conversao_hls4ml.py` → `convert_hls4ml.py`, `treinar_cnn_fv.py` → `train_cnn_vf.py`, the VF result plots/CSV, and the AF RCA files (`rca0N.md` → `AF-ML-RCA-00N_<title>.md`). The local AF `metrics/` and `images/` folders now use the same zero-padded tags as `weights/` (`v02` … `v09`).
- **Duplicates.** `doc/dv_docs/vPlan.md` was a byte-identical copy of the VF testplan and was removed. The two AF `export_weights.py` copies are identical again, and `weights/quantized_weights/afib_params.svh` (stale, no hash, `tau = +0.2697`) was replaced by the exported file.
- **Untracked UVM environment.** The `env/` pattern in `.gitignore` (meant for Python virtual environments) also matched `hw/af/frontend/tb/env/`, so the AF scoreboard, coverage and environment classes were never versioned. The pattern is now anchored to the repository root.

### Open (need regeneration or a design decision)

- **VF window length.** Training (`model.py`), the baselines and `sw/vf/data_test` use 1250 samples (5 s at 250 Hz). The golden model (`export_model.py`, `WINDOW_SIZE = 1000`), the HLS project (1000-sample `input_t`, `input_shape = (1, 1, 1000)`) and the RTL (`AvgPool(40)` in `cnn_top.sv`) were generated for 1000 samples. The testplan was written for `POOL_SIZE = 50`. Fixing this means regenerating the golden model, the HLS IP and the RTL pooling, and re-running verification.
- **VF synthesis clock.** `fv_detection.tcl` sets `period_clk 0.8` (1.25 GHz), while the old comment said 10 MHz / 100 ns, and `in_delay = 1 ns` and `out_delay = 2.958 ns` are larger than the 0.8 ns period. The comment now says this; the intended period must be confirmed before sign-off.
- **VF pruned checkpoints.** `hw/vf/frontend/ref_model/cnn_fv_pytorch_melhor_3classes_PODADA.pt` and `ml/vf/target_hw/weights/cnn_fv_pytorch_melhor_3classes_PODADA.pt` have the same name but different contents. The `.pt` files were not renamed, because the scripts load them from local, untracked folders.
- **AF threshold of the exported hardware.** The README, the `train.py` docstring and `metrics/v17_.../medical_metrics.txt` report a calibrated threshold of 0.567 (`tau = +0.2697`). `export_weights.py` recomputes `tau` on the validation set, and the RTL parameters (`afib_params.svh`, hash `772D2AC1`) contain `tau = +0.2405` (threshold ≈ 0.560). The FP32 metrics above were therefore computed with a slightly different threshold from the one in silicon; the INT8 bit-true metrics of the exported model should be recorded.
- **AF metrics report string.** The `v17` report says "GO FOR Q4.12 QUANTIZATION / RTL", but the implemented datapath is INT8 with an INT21 accumulator.
- **AF RCA-003 patient ID.** The original text cites patient `08431`, which is not an AFDB record (`dsp_pipeline.py` has `08434`). To be confirmed by the author.
- **VF firmware binaries.** `sw/vf/neorv32/out_files/neorv32_exe.bin` and `neorv32_imem_image.vhd` were built from the previous `main.c` (Portuguese UART messages). They must be rebuilt with the NEORV32 toolchain.
- **Remaining Portuguese text.** Code comments and console messages in several scripts (mainly `ml/vf/`, `hw/vf/`, `sw/vf/data_test/`) are still in Portuguese.
