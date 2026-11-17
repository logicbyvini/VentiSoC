# AF-ML-RCA-001: Overfitting and Training Instability

| Field | Value |
| :--- | :--- |
| **Record ID** | AF-ML-RCA-001 |
| **Application** | Atrial Fibrillation (AF), `ml/af/target_hw/` |
| **Subsystem** | Training script (`train.py`): regularization settings |
| **Affected version** | `v1` |
| **Fixed in** | `v2_inter` (checkpoint `weights/v02_inter/`) |
| **Severity** | High (the model did not generalize) |
| **Status** | Resolved |

---

## 1. Problem Description

The `v1` model was trained with these settings:

| Hyperparameter | `v1` value |
| :--- | :--- |
| Batch size | 32 windows |
| Learning rate | 1e-3 |
| Weight decay (L2) | 1e-6 |
| Dropout | none |

The loss-per-epoch curves showed two symptoms:

1. **Overfitting.** The training loss fell abruptly to almost zero and stayed there. The network memorized the training set instead of learning general patterns that carry over to unseen windows.
2. **High variance.** The curves were very noisy from one epoch to the next.

## 2. Root Cause Analysis

- **Overfitting.** The L2 penalty (`weight_decay = 1e-6`) was too weak to constrain the weights, and nothing else regularized the model (no dropout). The network was free to fit the training windows exactly.
- **High variance.** A batch of 32 windows is tiny compared with the 88,368 windows of the training set. Each gradient step was estimated from about 0.04 % of the data, so the stochastic noise in the weight updates was large.

## 3. Corrective Action

Two changes were made for `v2`:

1. **Stronger weight decay: 1e-6 → 1e-3.** This *increases* the L2 penalty by three orders of magnitude. The weights are pulled towards zero, which reduces overfitting.

   > *Translator's note:* the original Portuguese text called this change a "reduction" of the weight decay. Going from 1e-6 to 1e-3 increases the penalty, so the text has been corrected.

2. **Dropout before the final linear layer.** During training, `torch.nn.Dropout(p, inplace=False)` zeroes each element of its input tensor with probability `p`. A different random subset of neurons is disabled at every iteration. As a result:
   - each neuron has to learn useful features on its own, instead of relying on other neurons to correct its errors (less co-adaptation);
   - training behaves like an ensemble of many sub-networks that share weights;
   - generalization improves.

   Reference: <https://docs.pytorch.org/docs/stable/generated/torch.nn.Dropout.html>

   > *Translator's note:* the original link was broken (`ttps://`, pointing to a documentation version that does not exist). It now points to the stable documentation page.

## 4. Closure Evidence

| Version | Settings |
| :--- | :--- |
| `v1` (before) | Batch 32, LR 1e-3, weight decay 1e-6, no dropout |
| `v2_inter` (after) | Weight decay 1e-3, dropout before the final linear layer |

- The `v2_inter` checkpoint is in `ml/af/target_hw/weights/v02_inter/`.
- Its learning curves and confusion matrix are in `ml/af/target_hw/metrics/v02_inter/` (local only, not tracked by git). No `medical_metrics.txt` report was produced for `v2`.

---

[Index](README.md) · Next: [AF-ML-RCA-002](AF-ML-RCA-002_area_driven_channel_reduction.md)
