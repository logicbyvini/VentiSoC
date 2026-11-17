# RCA-004: Reference Model Audit and Definition of the New Golden Model

| Field | Value |
| :--- | :--- |
| **Record ID** | RCA-004 |
| **Application** | Ventricular Fibrillation (VF) |
| **Subsystem / module** | `ml/vf/baseline*/`, `ml/vf/target_hw/src/` |
| **Targets** | Xilinx Zynq-7020 FPGA (PYNQ-Z2) and ASIC tape-out |
| **Tools** | Python / PyTorch / TensorFlow |
| **Severity** | Blocker (the published reference could not be used as a specification) |
| **Status** | Resolved |

---

## 1. Executive Summary

While reproducing the reference model published in *IEEE Transactions on Instrumentation and Measurement* (2025), the reported sensitivity and accuracy (about 99.99 %) could not be reached under a clinically and methodologically sound protocol.

The investigation found **serious methodological flaws in the paper**, specifically **data leakage**: training and test patients were not isolated, and the data was split after overlapping windows had been created.

As a countermeasure, a **new golden model in PyTorch** was built with **inter-patient validation** and stronger generalization techniques (*focal loss*, temporal *data augmentation* and *weighted random sampling*). On unseen patients the model reached **98.63 % VF sensitivity**, which makes it a trustworthy, clinically safe reference that is optimized for hardware synthesis (HLS/RTL).

## 2. Audit of the Reference Paper (IEEE TIM 2025)

The paper proposes a 1D-CNN for three-class ECG classification (VT/VF, non-VT/VF and noise). It reports accuracy and F1-score above 99.98 %, with an inference time of 1.93 ms on a Raspberry Pi 4.

### 2.1 Root cause of the irreproducibility (data leakage)

The results cannot be replicated because of two methodological flaws:

1. **No patient-level isolation.** The authors state in Section IV (Conclusion):
   > *"Although patient-level isolation was not strictly enforced during testing, it was not followed during training."*

   The ECG windows were split randomly 80/20 after all records had been pooled, so segments of the same patient ended up in both the training and the test sets. Each person's ECG morphology is unique, so the network memorized the "patient signature" instead of learning the arrhythmia, which produced artificially perfect metrics.

2. **Extra leakage from overlapping windows.** Section II.B.1 reports a 20 % overlap. When contiguous, overlapping segments are distributed randomly between training and test, the model is tested on 1-second stretches of signal it has literally already seen in training.

**Conclusion on the paper.** The published model does not generalize clinically and would fail in the field. Using it as the specification for an ASIC would produce an integrated circuit that does not work in the real world.

This is reproduced in the repository: `ml/vf/baseline_leakage/` (random split, `--mode leakage`) against `ml/vf/baseline/` (patient-level split).

## 3. The New Golden Model (PyTorch)

A hardware-oriented architecture was built and evaluated under realistic clinical conditions to drive the RTL/ASIC development.

### 3.1 Methodological fixes

- **Strict split by record/patient.** The test patients (`106, 108, 115, 116`, `cu05, cu06, cu11, cu12`) are **never** seen by the network during training.
- **Adaptive loss.** `Focal Loss (gamma = 2.0)` together with a `WeightedRandomSampler` to handle the strong class imbalance of biomedical signals.
- **On-the-fly data augmentation.** Gaussian noise, baseline wander, amplitude scaling and time shifts are injected during training.

### 3.2 Hardware-oriented architecture

The architecture is designed to minimize silicon area (standard cells on the ASIC, LUTs/DSPs on the FPGA):

- **1D convolutional layers.** Reduced channel counts ($C_1 = 6$, $C_2 = 12$, $C_3 = 19$) with decreasing odd kernels ($11 \to 7 \to 5$).
- **No dynamic pooling.** `MaxPool1d` with fixed strides instead of adaptive pools with division, which eases pipeline timing in Verilog.
- **Batch normalization.** Trained with `BatchNorm1d`, planning for **batch-normalization folding** at RTL synthesis time ($\gamma$, $\beta$, $\mu$, $\sigma$ merged into the convolution weights).

## 4. Experimental Results

Training ran for 15 epochs with early stopping and a dynamic learning rate.

```text
==================================================
PERFORMANCE METRICS (TEST ON UNSEEN PATIENTS)
==================================================
Overall accuracy:          87.65 %
VF sensitivity:            98.63 %  <-- [critical life-support metric]
VF precision:              83.46 %
Specificity (Normal):      68.91 %
Macro F1-score:            87.89 %
==================================================
```

> *Translator's note:* the root `README.md` reports 98.64 % VF sensitivity and 68.92 % specificity for the same model. The difference is rounding.
