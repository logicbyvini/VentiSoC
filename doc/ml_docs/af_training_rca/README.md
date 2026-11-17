# AF Training — Version History and Root Cause Analyses

This directory records the changes made to the atrial fibrillation (AF) training pipeline
(`ml/af/target_hw/src/`) from `v1` to the tape-out candidate `v17`. Each change that fixed a
specific problem has a root cause analysis (RCA) record. The IDs use the `AF-ML-RCA-` prefix so they
do not collide with the VF verification records in [`doc/dv_docs/root_cause_analysis/`](../../dv_docs/root_cause_analysis/).

## RCA Records

| ID | Title | Version change |
| :--- | :--- | :--- |
| [AF-ML-RCA-001](AF-ML-RCA-001_overfitting_training_instability.md) | Overfitting and training instability | `v1` → `v2_inter` |
| [AF-ML-RCA-002](AF-ML-RCA-002_area_driven_channel_reduction.md) | Trade-off between classification metrics and model size (8/16/32 → 4/8/16 filters) | `v2_inter` → `v3_inter` |
| [AF-ML-RCA-003](AF-ML-RCA-003_dataset_imbalance_patient_coverage.md) | Class imbalance and missing patients in the training set | `v3_inter` → `v4_inter` |

New records follow the template in [`doc/dv_docs/root_cause_analysis/RCA_TEMPLATE.md`](../../dv_docs/root_cause_analysis/RCA_TEMPLATE.md).

## Version History

Each training run is identified by its `Config.VERSION_TAG`. The same tag names three directories
under `ml/af/target_hw/`:

| Directory | Content | Tracked by git |
| :--- | :--- | :---: |
| `weights/<tag>/` | Checkpoint (`afib_golden_model.pth`) | Yes |
| `metrics/<tag>/` | `medical_metrics.txt`, confusion matrix, learning curves | No |
| `images/<tag>/` | Example inferences (TP / FP / TN / FN windows) | No |

Version numbers are zero-padded (`v02` … `v17`) so the directories sort in order.

Since `metrics/` is not tracked, the table below is the only versioned copy of the test-set
results. All values are FP32, on the held-out test patients, copied from each
`metrics/<tag>/medical_metrics.txt`. "—" means the report does not contain the value. The rationale
column is filled in only where an RCA record exists; the other tags are listed as they were named.

| Tag | Accuracy | Sensitivity (AF) | Specificity | F1 (AF) | ROC-AUC | G-Mean | Threshold | TP / FP / TN / FN | Rationale |
| :--- | ---: | ---: | ---: | ---: | ---: | ---: | :---: | :--- | :--- |
| `v1` | — | — | — | — | — | — | — | — | Baseline (no checkpoint kept) |
| `v02_inter` | — | — | — | — | — | — | — | — | [AF-ML-RCA-001](AF-ML-RCA-001_overfitting_training_instability.md) |
| `v03_inter` | 77.35 % | 11.01 % | 99.46 % | 19.56 % | — | — | — | 178 / 26 / 4822 / 1438 | [AF-ML-RCA-002](AF-ML-RCA-002_area_driven_channel_reduction.md) |
| `v04_inter` | 44.84 % | 100.00 % | 0.00 % | 61.91 % | — | — | — | 4064 / 5000 / 0 / 0 | [AF-ML-RCA-003](AF-ML-RCA-003_dataset_imbalance_patient_coverage.md) |
| `v05_inter` | 50.47 % | 67.91 % | 36.30 % | 55.15 % | — | — | — | 2760 / 3185 / 1815 / 1304 | |
| `v06_DSP_CoDesign` | 64.24 % | 66.00 % | 63.06 % | 59.65 % | — | — | — | 1755 / 1470 / 2509 / 904 | |
| `v07_Augmentation` | 83.94 % | 88.94 % | 80.60 % | 81.61 % | — | — | — | 2365 / 772 / 3207 / 294 | |
| `v08_LabelSmoothing` | 72.27 % | 89.81 % | 60.54 % | 72.18 % | — | — | — | 2388 / 1570 / 2409 / 271 | |
| `v09_Golden` | 73.82 % | 57.99 % | 84.39 % | 63.96 % | — | — | — | 1542 / 621 / 3358 / 1117 | |
| `v10_MetricFix` | 64.52 % | 13.80 % | 98.42 % | 23.76 % | — | — | — | 367 / 63 / 3916 / 2292 | |
| `v11_GMeanFix` | 84.51 % | 78.86 % | 88.29 % | 80.31 % | — | — | — | 2097 / 466 / 3513 / 562 | |
| `v12_TimeWarpReg` | 68.45 % | 57.50 % | 75.77 % | 59.36 % | — | — | — | 1529 / 964 / 3015 / 1130 | |
| `v13_LightAug_Focal_AdamW` | 63.44 % | 80.03 % | 52.35 % | 63.68 % | — | — | — | 2128 / 1896 / 2083 / 531 | |
| `v14_SOTA_EMA_ExactFocal_60HzDSP` | 83.10 % | 94.32 % | 75.60 % | 81.72 % | — | 84.44 % | 0.675 | 2508 / 971 / 3008 / 151 | |
| `v15_BoundedKL_ZeroPhaseFFT_ASICReady` | 84.50 % | 64.91 % | 97.59 % | 77.04 % | — | 79.59 % | 0.805 | 1726 / 96 / 3883 / 933 | |
| `v16_StaffRefactor_MarginCalibrated_60HzASIC` | 79.17 % | 61.38 % | 91.05 % | 70.24 % | 88.92 % | 74.76 % | 0.731 | 1632 / 356 / 3623 / 1027 | |
| **`v17_TapeOutCandidate_SAM_CleanDSP_60HzASIC`** | **87.29 %** | **95.94 %** | **81.50 %** | **85.81 %** | **97.08 %** | **88.43 %** | **0.567** | **2551 / 736 / 3243 / 108** | Sign-off model |

Notes:

- The test set changed size twice: 6,464 windows in `v03` (before the AF-ML-RCA-003 fix), 9,064 in `v04`–`v05`, and 6,638 from `v06` on. Only versions with the same test-set size can be compared directly.
- The threshold is the decision threshold calibrated on the validation patients. During INT8 export its logit equivalent `tau` is folded into `fc.bias`, so the chip compares the logit with 0.
- The `v17` report contains the string "GO FOR Q4.12 QUANTIZATION / RTL". The datapath that was actually implemented is symmetric INT8 with an INT21 accumulator (see `doc/hw_docs/spec_af/af_spec.tex`); the string does not match it.
- The INT8 bit-true metrics of the exported model are printed by `export_weights.py` (`[ASIC INT8]` line) and are not recorded here yet. The exported threshold differs slightly from the one above; see *Known Divergences* in the root [`README.md`](../../../README.md#known-divergences).
