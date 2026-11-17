# AF-ML-RCA-002: Trade-off Between Classification Metrics and Model Size

| Field | Value |
| :--- | :--- |
| **Record ID** | AF-ML-RCA-002 |
| **Application** | Atrial Fibrillation (AF), `ml/af/target_hw/` |
| **Subsystem** | Model topology (`model.py`, `AFib_ASIC`) |
| **Affected version** | `v2_inter` |
| **Changed in** | `v3_inter` (checkpoint `weights/v03_inter/`) |
| **Driver** | Silicon area budget of the neural-network block |
| **Status** | Resolved (design decision) |

---

## 1. Problem Description

The `v2` model reached satisfactory metrics, including 100 % sensitivity for both atrial fibrillation and normal sinus rhythm.

The neural-network block, however, has a fixed area budget on the die. The ventricular fibrillation (VF) case study had already shown that a CNN of comparable size does **not** fit in the available area.

> **TODO:** insert the figure with the area result of the VF CNN (synthesis report from `hw/vf/backend/synthesis/`).

## 2. Root Cause Analysis

The accelerator's silicon area grows with the number of stored parameters (weight registers or ROM) and with the number of MAC operations per window. In `v2`, the three convolutional layers had **8, 16 and 32 filters** (output channels). Given the area limit seen in the VF design, this size was not compatible with the AF tape-out target.

## 3. Corrective Action

The number of filters in every convolutional layer was halved:

| Layer | `v2` filters | `v3` filters |
| :--- | :---: | :---: |
| Conv1d 1 | 8 | **4** |
| Conv1d 2 | 16 | **8** |
| Conv1d 3 | 32 | **16** |

With this change the model has **921 trainable parameters** (see the topology table in the root [`README.md`](../../../README.md)). The project accepts a small loss in classification metrics in exchange for the smaller model.

> *Translator's note:* the original text called `[8, 16, 32]` and `[4, 8, 16]` "input channels" and "hyperparameters", and called 921 the number of "weights". These values are the **filters (output channels)** of the three layers, and 921 is the total **parameter** count (836 weights plus biases and BatchNorm parameters before folding). The text has been corrected.

## 4. Closure Evidence

- The 4/8/16 topology is the one implemented in `ml/af/target_hw/src/model.py` and in the RTL (`hw/af/frontend/rtl/`).
- The `v3_inter` metrics are listed in the [version history](README.md#version-history). They are not representative because of the dataset problem described in [AF-ML-RCA-003](AF-ML-RCA-003_dataset_imbalance_patient_coverage.md).

---

[Index](README.md) · Previous: [AF-ML-RCA-001](AF-ML-RCA-001_overfitting_training_instability.md) · Next: [AF-ML-RCA-003](AF-ML-RCA-003_dataset_imbalance_patient_coverage.md)
