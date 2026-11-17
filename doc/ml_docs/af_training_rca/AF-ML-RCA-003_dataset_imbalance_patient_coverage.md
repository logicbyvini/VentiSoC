# AF-ML-RCA-003: Class Imbalance and Missing Patients in the Training Set

| Field | Value |
| :--- | :--- |
| **Record ID** | AF-ML-RCA-003 |
| **Application** | Atrial Fibrillation (AF), `ml/af/target_hw/` |
| **Subsystem** | Data pipeline (`dsp_pipeline.py`) and training configuration (`train.py`) |
| **Affected version** | `v3_inter` |
| **Fixed in** | `v4_inter` (checkpoint `weights/v04_inter/`) |
| **Severity** | Blocker (the metrics did not describe a usable model) |
| **Status** | Resolved |

---

## 1. Problem Description

The `v3` model produced unrealistic metrics. On the test set it reached 77.35 % accuracy and 99.46 % specificity, but only **11.01 % AF sensitivity** (178 true positives against 1,438 false negatives). The network predicted "normal" for almost every window.

## 2. Root Cause Analysis

1. **Missing patient.** Patient record `08431` was not in the local directory of ECG signals downloaded from PhysioNet, so training used only **3 patients**.

   > *Translator's note:* `08431` is not a record of the MIT-BIH Atrial Fibrillation Database. The record list in `dsp_pipeline.py` (`VALID_AFDB_RECORDS`) contains `08434` and `08455`. The original text probably means `08434`; the author should confirm.

2. **Class imbalance.** Of those 3 patients, one had about 75 % of its signal in AF and the other two were almost 100 % normal sinus rhythm. The training set had roughly 3 normal windows for every AF window, and very little patient diversity.

3. **Severe overfitting.** With so few patients, the network learned patient-specific ECG morphology instead of the arrhythmia.

## 3. Corrective Action

**Data pipeline.** The preprocessing script was refactored. ECG records are now fetched directly from the PhysioNet server instead of from a local copy, so a record can no longer be silently missing. Fourteen more patients were added to the 4 training patients of the previous version. Once training and test patients were kept in separate sets, the severe overfitting went away.

> *Translator's note:* the current `dsp_pipeline.py` uses 23 AFDB records with a strict inter-patient split: 15 for training, 3 for validation (`04015`, `04043`, `04126`) and 5 for testing (`04048`, `04746`, `05121`, `06995`, `08219`). Records `00735` and `03665` are excluded because PhysioNet provides no signal file for them.

**Training configuration.** These settings changed from `v3` to `v4`:

```python
class Config:
    VERSION_TAG = "v4_inter"
    BATCH_SIZE = 128       # Down from 256. Smaller batches add gradient noise, which acts as
                           # regularization and helps avoid memorized local minima.
    EPOCHS = 100
    LR_INIT = 0.0005       # Halved (0.001 -> 0.0005) to avoid aggressive steps early in training.
    WEIGHT_DECAY = 1e-4    # Down from 1e-3. A very high L2 penalty can freeze useful weights;
                           # regularization now relies mainly on dropout.
    DROPOUT_RATE = 0.5     # Up from 0.3. Half of the neurons are dropped during training to
                           # force the network to generalize.

    SCHEDULER_PATIENCE = 6
    SCHEDULER_FACTOR = 0.5
    EARLY_STOP_PATIENCE = 15
    MIN_DELTA = 0.0001

    TARGET_FS = 300
    WINDOW_SEC = 5

    # New key parameter
    POS_WEIGHT = 3.0       # Class-imbalance ratio (about 3 normal windows per AF window).

cfg = Config()
```

## 4. Closure Evidence

The `v4_inter` report shows that the bias moved to the opposite extreme: 100 % sensitivity and 0 % specificity, i.e. every window was classified as AF. The class weighting was over-corrected. The later versions dealt with this; see the [version history](README.md#version-history). The final sign-off model is `v17_TapeOutCandidate_SAM_CleanDSP_60HzASIC`.

---

[Index](README.md) · Previous: [AF-ML-RCA-002](AF-ML-RCA-002_area_driven_channel_reduction.md)
