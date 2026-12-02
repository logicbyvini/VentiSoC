<div align="center">

# VentiSoC

### ECG arrhythmia detection with hardware-optimized 1D CNNs, from PyTorch to GDSII

**Undergraduate thesis (TCC), B.Sc. in Electronic Engineering, University of Brasília (UnB)**

![Status](https://img.shields.io/badge/status-TCC2%20in%20progress-yellow)
![AF model](https://img.shields.io/badge/AF%20model-v18%20%C2%B7%204EBF3FF6-6f42c1)
![UVM](https://img.shields.io/badge/UVM%20(VCS)-57%2F57%20PASS-brightgreen)
![Back end](https://img.shields.io/badge/back%20end-Nangate45%20%C2%B7%2010%20MHz-blue)
![FPGA](https://img.shields.io/badge/FPGA-Basys%203%20%2B%20NEORV32-orange)
![PyTorch](https://img.shields.io/badge/PyTorch-2.x-EE4C2C?logo=pytorch&logoColor=white)
![SystemVerilog](https://img.shields.io/badge/RTL-SystemVerilog-informational)

</div>

The project trains, quantizes and implements in hardware two small one-dimensional convolutional neural networks that detect cardiac arrhythmias in ECG signals. The accelerators are meant to work next to a low-cost SoC built around the [NEORV32](https://github.com/stnolting/neorv32) RISC-V processor.

| Application | Task | Hardware status |
| :--- | :--- | :--- |
| **AF**: atrial fibrillation | Binary (Normal / AF), 25 s windows at 60 Hz | INT8 RTL verified bit-exact, RTL-to-GDSII back end closed on Nangate45, FPGA prototype on Basys 3 |
| **VF**: ventricular fibrillation | 3 classes (non-VF / VF / Noise), 4 s windows at 250 Hz | Legacy RTL, UVM and HLS exist; the model is being retrained (`target_hw_v2`) after a label audit |

> [!IMPORTANT]
> Every number below comes from a versioned file, linked next to it. The consolidated, cell-by-cell source is the ML specification, chapter 7 ([`doc/ml_spec/capitulos/07_matriz.tex`](doc/ml_spec/capitulos/07_matriz.tex), PDF [`main_ml.pdf`](doc/ml_spec/main_ml.pdf)). Where this README and that document disagree, the document wins.

---

## Contents

- [Status at a glance](#status-at-a-glance)
- [AF: atrial fibrillation](#af-atrial-fibrillation)
- [VF: ventricular fibrillation](#vf-ventricular-fibrillation)
- [Documentation map](#documentation-map)
- [Open work](#open-work)
- [How to run](#how-to-run)
- [Repository layout](#repository-layout)
- [Databases](#databases-physionet)
- [History and known divergences](#history-and-known-divergences)

---

## Status at a glance

State of the repository on 2026-11-28 (branch `fpga-af-v18`).

| Deliverable | Status | Key result | Source |
| :--- | :---: | :--- | :--- |
| AF model `v18_DualLead_ApplesToApples` | ✅ Official | INT8 G-Mean **89.00 %**, Se 93.08 %, Sp 85.10 % (internal test, consulted during selection: optimistic) | [`export_v18.log`](doc/ml_spec/evidencias/export_v18.log) |
| AF tape-out RTL + UVM | ✅ v18 | **57/57 PASS** (19 tests × 3 seeds); raw functional coverage **95.25 %** | [`evidencias/regress_v18/`](doc/ml_spec/evidencias/regress_v18/) |
| AF back end (Synopsys, Nangate45) | ✅ v18 | Formality 945/945; post-route GLS 48/48; **8 580.91 µm²**; **4.61 µJ / inference** | [`README_v18.md`](hw/af/backend_v18/README_v18.md), [`af_backend.pdf`](doc/hw_docs/backend_af/build/af_backend.pdf) |
| AF FPGA prototype (Basys 3 + NEORV32) | ✅ Run on the board | **6 638 / 6 638 test windows with the same decision as the INT8 model on the board** (G-Mean 89.00 %); 50 MHz, WNS +6.841 ns | [`af_v18_stream/`](sw/af_v18_stream/README.md), [`af_fpga.pdf`](doc/sw_docs/fpga_af/build/af_fpga.pdf) |
| AF external test (LTAFDB / NSRDB) | ⏳ Pending | Single evaluation of the frozen v18, still to be run | [`lacunas.md`](doc/ml_spec/lacunas.md) |
| VF baselines, revalidated labels | ✅ Done | Strict split, corrected labels: accuracy 0.906 ± 0.006, VT/VF recall 0.862 ± 0.011 (5 seeds) | [`ml/vf/baseline_rotulos/`](ml/vf/baseline_rotulos/PROTOCOLO.md) |
| VF `target_hw_v2` (pre-registered retraining) | 🟡 Test opened once | Pruned 6/12/19 model, FP32: S 0.9765, Se 0.9628, Sp 0.9904; not yet in chapter 7 | [`teste_resumo.txt`](ml/vf/target_hw_v2/results/fase4/teste_resumo.txt) |
| VF legacy hardware (RTL, UVM, HLS) | ⚠️ Historical | Built for the legacy model, trained with invalid labels and selected on the test set | [`07_matriz.tex`](doc/ml_spec/capitulos/07_matriz.tex) |

---

## AF: atrial fibrillation

### End-to-end flow

```mermaid
flowchart LR
    A["AFDB<br/>23 patients<br/>15 / 3 / 5 split"] --> B["dsp_pipeline.py<br/>HP 0.5 Hz, LP 28 Hz<br/>250 → 60 Hz, z-score"]
    B --> C["train.py<br/>AFib_ASIC, 921 params<br/>v18, epoch 61"]
    C --> D["export_weights.py<br/>BN fold, INT8 PTQ<br/>afib_params.svh"]
    D --> E["RTL afib_target_top<br/>UVM 57/57"]
    E --> F["Back end<br/>FC / Formality / PT<br/>GLS 48/48"]
    E --> G["FPGA<br/>Basys 3 + NEORV32<br/>AXI4-Stream"]
```

### Model

The network is `AFib_ASIC` ([`model.py`](ml/af/target_hw/src/model.py)). Its topology is fixed because it is implemented in silicon. The v18 changes only the data and the training protocol relative to v17b.

| Block | Layers | Output | Params | Hardware mapping |
| :--- | :--- | :---: | :---: | :--- |
| Input | — | 1 × 1500 | — | Serial INT8 samples |
| Block 1 | Conv1d(1,4,5,p=2), BN, ReLU, MaxPool(3,3) | 4 × 500 | 24 + 8 | LB1, folded MAC, clamp, pool tracker |
| Block 2 | Conv1d(4,8,5,p=2), BN, ReLU, MaxPool(3,3) | 8 × 166 | 168 + 16 | LB2, folded MAC, clamp, pool tracker |
| Block 3 | Conv1d(8,16,5,p=2), BN, ReLU, MaxPool(3,3) | 16 × 55 | 656 + 32 | LB3, folded MAC, clamp, pool tracker |
| Head | GAP, Dropout(0.22), Linear(16,1) | 1 | 17 | GAP registers, `>> 6`, folded MAC, sign |
| **Total** | | | **921** | 836 INT8 weights, 29 INT21 biases, 3 shifts (7 297 bits) |

MACs per window: **216 256**, the full tensors the RTL executes with its 2/2/2 trailing flush. The minimal 2/0/1 schedule would run 215 296 and is recorded as a future optimization. Source: [`af_spec.tex`](doc/hw_docs/spec_af/af_spec.tex) rev. 1.6, *Workload* table, and [`04_fa_modelo.tex`](doc/ml_spec/capitulos/04_fa_modelo.tex).

<details>
<summary><b>Data, signal processing and training (v18)</b></summary>

| Item | v18 configuration |
| :--- | :--- |
| Database | MIT-BIH AFDB v1.0.0, inter-patient split: 15 training, 3 validation, 5 test patients (fixed since v09) |
| Signal chain | Butterworth HP 0.5 Hz (order 4), LP 28 Hz (order 4), both zero-phase `filtfilt`; FFT resampling 250 → 60 Hz (6250 → 1500 samples); per-window z-score; INT8 input with `scale_x = 0.052807` |
| Extra data | ECG2 lead of the 15 training patients, same labels (`USE_AUX_LEAD`) |
| Loss | Bounded KL over label-smoothed BCE (0.05), class-weighted, with a quadratic barrier keeping the logit within ±4 |
| Optimizer | AdamW + SAM (ρ = 0.035), warm-up and cosine LR (3.5e-4 → 5e-6, 65 epochs), EMA, exact BN recalibration every epoch |
| Sampling | Per-(patient, class) weight ∝ n^-0.5; polarity flip (p = 0.5); class-independent heart-rate resampling U(0.75, 1.40) (p = 0.5) |
| Selection | Validation score S = 0.7·G_s + 0.3·AUC, best epoch **61** (S = 90.32); threshold τ = **+0.1495** (probability 0.537), folded into `B_FC` |

Sources: [`04_fa_modelo.tex`](doc/ml_spec/capitulos/04_fa_modelo.tex) (tables of signal chain and training), [`train_v18.log`](ml/af/target_hw/train_v18.log), git tag `af-v18` (commit `e12525a`). The training run itself has not been reproduced: the code and checkpoint are versioned, but a repeated run is not on record ([`07_matriz.tex`](doc/ml_spec/capitulos/07_matriz.tex), §7.3).

</details>

### Classification results (internal test, 6 638 windows, 5 patients)

| Metric | FP32 (z ≥ τ) | INT8 bit-true (z ≥ 0, −τ in `B_FC`) |
| :--- | :---: | :---: |
| G-Mean | 89.07 % | **89.00 %** |
| Sensitivity (AF) | 93.16 % | 93.08 % |
| Specificity | 85.17 % | 85.10 % |
| F1 (AF) | 86.52 % | 86.43 % |
| ROC-AUC | 95.64 % | 95.66 % |
| Accuracy | 88.37 % | 88.29 % |
| TP / FP / TN / FN | 2477 / 590 / 3389 / 182 | 2475 / 593 / 3386 / 184 |

FP32 and INT8 decisions agree on **99.53 %** of the test windows. Sources: [`medical_metrics.txt`](ml/af/target_hw/metrics/v18_DualLead_ApplesToApples/medical_metrics.txt) (FP32), [`export_v18.log`](doc/ml_spec/evidencias/export_v18.log) (INT8), [`af_int8_v18_metricas.txt`](doc/ml_spec/dados/af_int8_v18_metricas.txt) (INT8 accuracy and confusion counts).

> [!WARNING]
> The test set was consulted between iterations (v1 to v18) and in the choice of v18. These figures are a second validation, **not** an unbiased estimate on new patients. That estimate is the pending external test (item 5).

<p align="center">
  <img src="ml/af/target_hw/metrics/v18_DualLead_ApplesToApples/learning_curves.png" width="80%" alt="v18 learning curves"/>
</p>

### Accelerator (`afib_target_top`)

| Item | Specification ([`af_spec.pdf`](doc/hw_docs/spec_af/build/af_spec.pdf), rev. 1.6) |
| :--- | :--- |
| Target | TSMC 65 nm LP MPW, at most 8 signal pins. The physical flow was closed on **Nangate45** as a stand-in |
| Pins | `clk`, `rst_n`, `en`, `valid_in`, `data_in` (serial INT8, MSB first), `valid_out`, `pred_out`, `busy` |
| Clock | 10 MHz nominal; datapath clock gated in IDLE |
| Datapath | One folded 8×8 → 21-bit MAC, hard-wired parameters in the generated `afib_params.svh` (hash `4EBF3FF6`) |
| Latency | **240 920 cycles per window** (≈ 24 ms at 10 MHz) for a 25 s acquisition window |
| Host partition | Filtering, resampling, z-score and input quantization run on the host. Today they run in Python; no host DSP firmware exists yet |
| RTL | [`hw/af/frontend/rtl/`](hw/af/frontend/rtl/): `afib_target_top.sv`, `fsm.sv`, `folded_mac.sv`, `shift_reg.sv`, `out_reg.sv`, `afib_clock_gate.sv`, `afib_pkg.sv` |

### Verification

| Check | Result | Source |
| :--- | :--- | :--- |
| UVM regression on the tape-out RTL (VCS) | **57/57 PASS**, 19 tests × 3 seeds | [`evidencias/regress_v18/`](doc/ml_spec/evidencias/regress_v18/) |
| Same regression on the FPGA copy `hw/af_soc_v18` | 57/57 PASS | [`phase2_uvm_regress_stdout.log`](sw/af_v18/reports/local_logs/phase2_uvm_regress_stdout.log) |
| Clinical windows, all checkpoints CP0–CP9 (on `hw/af_soc_v18`) | 48/48 (manifest) and 32/32 (firmware set): **77 distinct test windows** of 6 638, RTL equal to the reference model. M2 (C/DPI-C) is checked by hash only | [`06_fa_int8.tex`](doc/ml_spec/capitulos/06_fa_int8.tex), §6.5 |
| Functional coverage | **95.25 % raw.** There is no waived figure for v18: waivers W1/W2 were refuted on v18 | [`evidencias/prove_acc/`](doc/ml_spec/evidencias/prove_acc/), [`evidencias/acc_witness/`](doc/ml_spec/evidencias/acc_witness/) |
| Clean rebuild after the VCS cache fix (`6a1de59`) | Identical results; the defect fails loudly (0/57), not silently | [`handoff_cap7.md`](doc/ml_spec/handoff_cap7.md), §9 |

"Bit-exact" means equality of every quantity the reference model defines. It excludes the 32 extra convolution outputs per window produced by the 2/2/2 flush, which no pooling group consumes ([`06_fa_int8.tex`](doc/ml_spec/capitulos/06_fa_int8.tex), §6.5.2). Verification plan: [`af_vplan.pdf`](doc/hw_docs/vplan_af/build/af_vplan.pdf) (rev. 2.0).

### Physical implementation (back end, v18)

Synopsys Fusion Compiler, Formality, PrimeTime and VCS X-2025.06-SP2 on Nangate45, single `typ` corner (1.10 V, 25 °C), 10 MHz.

<table>
<tr>
<td width="55%">

| Metric | v18 |
| :--- | ---: |
| Cell area, post-route (PrimeTime) | 8 580.91 µm² |
| Core area / utilization | 15 285.42 µm² / 0.5614 |
| Leaf cells | 3 907 |
| Setup WNS / TNS | +39.339 ns / 0 |
| Hold WNS / TNS | +0.000383 ns / 0 |
| Routing DRC hard / soft | 0 / 1 |
| Window power (SAIF) | 191.3 µW |
| Cycles per window (GLS) | 240 922 |
| **Energy per inference** | **4.61 µJ** |
| Formality RTL × syn / post-route | 945 / 945 |
| GLS: zero delay / SDF max / SDF min | 48/48 · 48/48 · 4/4 |

</td>
<td>
<img src="doc/hw_docs/backend_af/img/layout_gds.png" alt="AF accelerator layout (Nangate45)"/>
</td>
</tr>
</table>

Source: [`07_matriz.tex`](doc/ml_spec/capitulos/07_matriz.tex), table *Back-end de FA, v17 × v18*, with file and line of each value in `hw/af/backend_v18/reports/` and [`evidencias/backend_v18/`](doc/ml_spec/evidencias/backend_v18/). Full report: [`af_backend.pdf`](doc/hw_docs/backend_af/build/af_backend.pdf) (rev. 2.0).

Limits of these numbers:
- Only the typical corner exists in the library, and hold closed with no margin.
- The GLS compares only `pred_out`. Bit-level equality comes from Formality and the UVM checkpoints.
- The GLS count of 240 922 is 240 920 plus 2 idle cycles left by the GLS host after samples 1 and 2.

### FPGA prototype (Basys 3 + NEORV32)

[`sw/af_v18/`](sw/af_v18/README.md) is a self-contained Vivado bundle. It holds the unchanged tape-out core (v18, hash `4EBF3FF6`) behind an AXI4-Stream wrapper, connected to the NEORV32 SLINK. The firmware streams 32 pre-quantized test windows and checks each decision against the INT8 model. [`sw/af_v18_stream/`](sw/af_v18_stream/README.md) adds a UART stream mode and a PC host (`afib_live.py`) that pushed the whole internal test split through the board. Full report: [`doc/sw_docs/`](doc/sw_docs/README.md) ([PDF](doc/sw_docs/fpga_af/build/af_fpga.pdf)).

| Item | Result (Vivado 2023.2, local) |
| :--- | :--- |
| Clock | 50 MHz through the MMCM. The core alone does not close 100 MHz (WNS −1.820 ns OOC); this is a limit of the FPGA prototype, not of the 10 MHz ASIC |
| Resources (post-route) | 3 147 LUT (15.1 %), 2 470 FF (5.9 %), 21 BRAM36 (42 %), 0 DSP ([`recursos.md`](sw/af_v18/reports/recursos.md)) |
| SoC co-simulation (xsim, real firmware) | PASS: 4/4 windows (quick) and 1/1 at 115 200 baud. The 32-window run did not finish |
| Build | BUILD PASS, WNS +6.841 ns, WHS +0.055 ns |
| Latency per window | 242 419 cycles = 240 920 (core) + 1 499 (wrapper, approved divergence D3) |
| Tape-out RTL integrity | sha256 manifest diff empty, 1 542 files ([`tapeout_integrity/`](sw/af_v18/reports/tapeout_integrity/)) |
| Board run (2026-11-28) | Self-test 32/32 PASS ([log](sw/af_v18_stream/results/board_selftest_uart_manual.txt)); **6 638 / 6 638 windows with the same decision** as the bit-true INT8 model (the board returns only the decision), 0 errors; Se 93.08 %, Sp 85.10 %, G-Mean 89.00 %, identical to the INT8 export; `hw_cycles` 242 419 on every window ([`results/`](sw/af_v18_stream/results/)) |

> [!NOTE]
> The bundle documents (`README.md`, `divergencia_latencia.md`) predate spec rev. 1.4 and still compare the latency to 239 925 cycles, calling the gap divergence "D6, open" (the bundle's own numbering). Spec rev. 1.4 aligned the specification to the RTL flush (2/2/2, 240 920 cycles), which resolved it (D5 in [`divergencias_tcc.md`](doc/ml_spec/divergencias_tcc.md)).

---

## VF: ventricular fibrillation

A label audit (2026-11-21) found that the legacy VF models labelled whole CUDB records as VF, while VF only spans the annotated `[ … ]` segment. **0 of 220** legacy `target_hw` test windows labelled "VF" lay inside annotated VF ([`PROTOCOLO.md`](ml/vf/target_hw_v2/PROTOCOLO.md), finding A1). The legacy `target_hw` model also selected epochs on the test set. Its numbers are therefore kept as records only, and VF performance claims come from the work below.

### Baselines revalidated with corrected labels (item 16, closed)

Replication of Phukan et al. (2025), 5 seeds per configuration, design frozen before training ([`PROTOCOLO.md`](ml/vf/baseline_rotulos/PROTOCOLO.md)).

| Labels | Split | n VT/VF (test) | Accuracy | VT/VF recall | Macro F1 |
| :--- | :--- | ---: | :---: | :---: | :---: |
| original | patient (strict) | 202 | 0.906 ± 0.025 | 0.750 ± 0.040 | 0.878 ± 0.028 |
| original | random (leakage) | 101 | 0.992 ± 0.004 | 0.990 ± 0.012 | 0.988 ± 0.005 |
| corrected | patient (strict) | 42 | 0.906 ± 0.006 | 0.862 ± 0.011 | 0.908 ± 0.006 |
| corrected | random (leakage) | 25 | 0.993 ± 0.002 | 0.936 ± 0.022 | 0.974 ± 0.007 |

Sources: [`avaliacao_original.txt`](ml/vf/baseline_rotulos/results/avaliacao_original.txt), [`avaliacao_corrigido.txt`](ml/vf/baseline_rotulos/results/avaliacao_corrigido.txt). The correction only removes windows, so the change between rows reflects the window set, not a better model. Main limit: 72 of the 74 VT/VF training windows come from one patient (cu01).

### `target_hw_v2`: pre-registered retraining (item 15)

Protocol: [`ml/vf/target_hw_v2/PROTOCOLO.md`](ml/vf/target_hw_v2/PROTOCOLO.md). Windows of 1000 samples at 250 Hz (4 s) throughout. Labels come from the rhythm annotations; VT is kept out of training. The data are VFDB, CUDB (only inside `[ … ]`) and MITDB, with NSTDB noise added to non-VF windows. Selection used 5-fold subject-grouped CV (15 dense runs, 105 pruning fine-tunes). The pruning rule chose retention r = 0.40: channels **6/12/19**, **1 875 parameters**, **212 457 MACs** ([`cv_resumo.txt`](ml/vf/target_hw_v2/results/cv_resumo.txt)).

The test set was opened **once**, on 2026-11-23, by a script committed before the run (`e629c2a`). Results are PyTorch FP32, 4 689 windows from 17 subjects:

| Model | S | Se (VF, macro) | Sp (VF) | AUC (VF) | S, 95 % CI (subject bootstrap) |
| :--- | :---: | :---: | :---: | :---: | :---: |
| Dense 16/32/48 | 0.9898 | 0.9882 | 0.9915 | 0.9954 | [0.9798, 0.9998] |
| **Pruned 6/12/19 (r = 0.40)** | **0.9765** | **0.9628** | **0.9904** | 0.9963 | [0.9553, 0.9942] |

Source: [`teste_resumo.txt`](ml/vf/target_hw_v2/results/fase4/teste_resumo.txt) (commit `6c01ec2`). Pruned minus dense, S: [−0.0360, −0.0001].

> [!CAUTION]
> Only 6 test subjects have VF, and one of them (vfdb_426) holds 158 of the 222 VF windows, so the intervals are wide. These results are not yet in chapter 7 of the ML specification. The hardware of this model (hls4ml csim, item 17a) has not been generated yet.

### Legacy hardware (historical)

These artifacts were generated for the legacy pruned model (6/12/19 channels, Q6.10, 1000-sample input). Training used 1250-sample windows.

| Flow | Location | State |
| :--- | :--- | :--- |
| HLS (hls4ml → Vitis HLS, `xc7z020clg400-1`) | [`ml/vf/target_hw/hls/`](ml/vf/target_hw/hls/) | csynth estimate only. No csim, no cosim, no power |
| Hand-written RTL, AXI4-Stream | [`hw/vf/frontend/rtl/`](hw/vf/frontend/rtl/) | `cnn_top.sv`, Q6.10, 37-bit accumulators |
| UVM | [`hw/vf/frontend/uvm_tb/`](hw/vf/frontend/uvm_tb/) | Bit-true scoreboard against a TorchScript golden model (Xcelium). Testplan: [`TESTPLAN_AND_SPECS.md`](doc/hw_docs/spec_vf/TESTPLAN_AND_SPECS.md) |
| Synthesis (Genus, `gsclib045`) | [`hw/vf/backend/synthesis/`](hw/vf/backend/synthesis/) | Intended clock period unconfirmed (`period_clk 0.8` in the script) |
| NEORV32 firmware | [`sw/vf/neorv32/`](sw/vf/neorv32/) | `main.c` uses `1 = VF`, `2 = Noise`; binaries in `out_files/` predate that change |

Legacy reported metrics (accuracy 0.8765, VF sensitivity 0.9864) are in [`performance_metrics_3classes.csv`](ml/vf/target_hw/results/performance_metrics_3classes.csv). They come from **invalid labels and selection on the test set**. They are records only, not a measure of performance.

---

## Documentation map

| Document | Content | Rev. | Source / PDF |
| :--- | :--- | :---: | :--- |
| **ML specification** | Protocol, AF reference, scripts, model, iterations v1 → v18, INT8 equivalence, comparison matrix and pending work (ch. 1–7, Portuguese) | — | [`doc/ml_spec/`](doc/ml_spec/) · [PDF](doc/ml_spec/main_ml.pdf) |
| AF microarchitecture spec (`AFIB_ASIC_MICRO`) | Interface, protocol, FSM, quantization, cycle budget, back end §11 | 1.6 | [`af_spec.tex`](doc/hw_docs/spec_af/af_spec.tex) · [PDF](doc/hw_docs/spec_af/build/af_spec.pdf) |
| AF verification plan | UVM architecture, checkpoints CP0–CP9, coverage | 2.0 | [`af_vplan.tex`](doc/hw_docs/vplan_af/af_vplan.tex) · [PDF](doc/hw_docs/vplan_af/build/af_vplan.pdf) |
| AF back-end report (`AFIB_ASIC_BACKEND`) | Scripts, v18 signoff, v17/v18 comparison, bring-up issues BE-01..BE-19 | 2.0 | [`af_backend.tex`](doc/hw_docs/backend_af/af_backend.tex) · [PDF](doc/hw_docs/backend_af/build/af_backend.pdf) |
| AF FPGA and software report (`AFIB_FPGA_SW`) | SoC, firmware, stream protocol, host, methodology, board results, divergences | 1.1 | [`af_fpga.tex`](doc/sw_docs/fpga_af/af_fpga.tex) · [PDF](doc/sw_docs/fpga_af/build/af_fpga.pdf) |
| AF FPGA bundles | Windows/Vivado step-by-step, evidence, conformance | — | [`sw/README.md`](sw/README.md) |
| AF training RCAs | v1 → v04 root causes, metrics per tag | — | [`af_training_rca/`](doc/ml_docs/af_training_rca/README.md) |
| VF testplan (legacy) | Functional spec of the legacy VF RTL | — | [`TESTPLAN_AND_SPECS.md`](doc/hw_docs/spec_vf/TESTPLAN_AND_SPECS.md) |
| Architecture diagrams | SW/HW block diagrams (Mermaid) | — | [`doc/architecture.md`](doc/architecture.md) |
| Working documents | Traceability, gaps, thesis-text divergences, session handoffs | — | [`rastreabilidade.md`](doc/ml_spec/rastreabilidade.md) · [`lacunas.md`](doc/ml_spec/lacunas.md) · [`divergencias_tcc.md`](doc/ml_spec/divergencias_tcc.md) · [`handoff_cap7.md`](doc/ml_spec/handoff_cap7.md) |

---

## Open work

The full list of 21 items, with priorities approved on 2026-11-21, is in tables 7.5 (AF) and 7.6 (VF and cross-cutting) of [`07_matriz.tex`](doc/ml_spec/capitulos/07_matriz.tex). The open items that block the thesis are:

| # | Item | Case |
| :---: | :--- | :---: |
| 5 | External test of the frozen v18 (LTAFDB, NSRDB for Sp), FP32 and INT8, as a single pre-registered evaluation | AF |
| 14 | Revise the thesis VF results that have no source file (89.90 / 91.34 / 85.76; RF 176; 1250 × 1000) | VF |
| 15 | `target_hw_v2`: test done; consolidation into chapter 7 pending | VF |
| 17a | hls4ml C simulation: fixed-point × PyTorch agreement for the v2 model | VF |
| 18 | Parameter and MAC counts for the VF baselines and the legacy `target_hw` | VF |

Desirable before the defense: repeat the spec's 78/78 equivalence run with the v18 parameters (6), exercise the 21-bit FC extreme in simulation (7), rebaseline the vPlan against spec rev. 1.4 (8), and the AF `baseline` (9).

---

## How to run

> [!WARNING]
> These are the **commands of record**. Run them in a `git archive` copy outside the repository. Inside the tree they overwrite versioned official evidence:
> - `train.py` writes `weights/` and `metrics/` of the version tag (the v18 checkpoint);
> - `export_weights.py` rewrites the verified `staging/v18` export;
> - the back-end `make` rewrites `reports/`, which chapter 7 cites by line, and the flow is not bit-reproducible;
> - the VF scripts rewrite `results/`.
>
> The v18 training has not been reproduced, so a rerun would not give back the official checkpoint.

> [!TIP]
> Python with `wfdb`, `torch` and `scipy` is enough for the ML side. EDA tools: Synopsys VCS/Verdi (AF UVM), Fusion Compiler/Formality/PrimeTime (AF back end), Vivado 2023.2 (AF FPGA), Cadence Xcelium/Genus and Vitis HLS (legacy VF).

<details>
<summary><b>AF: export and RTL verification</b></summary>

```bash
# Commands that produced v18 (ML spec, ch. 3, table "Comandos"). Code frozen at tag af-v18.
cd ml/af/target_hw/src
python -u -c "import torch; torch.set_num_threads(4); import train; train.main()" > ../train_v18.log
cd ../../../..
python ml/af/target_hw/src/export_weights.py --version-tag v18_DualLead_ApplesToApples \
       --out-dir ml/af/target_hw/staging/v18

# Tape-out RTL: UVM regression and coverage (Synopsys VCS)
cd hw/af/frontend
python3 afib_export_ext/selftest_afib_golden.py   # cross-check of the reference implementations
make vectors && make comp
make regress SEEDS="1 2 3"                        # 19 tests x 3 seeds
make cov                                          # URG report (raw coverage is the official figure)
```

Never edit `afib_params.svh` by hand: it is generated, and every copy must carry `AFIB_PARAM_HASH32 = 4EBF3FF6`. Do not run `make clean` in the source tree: it deletes logs cited as evidence. Run verification campaigns in a `git archive` copy ([`cache_vcs_rodadas.sh`](doc/ml_spec/scripts/cache_vcs_rodadas.sh)).

</details>

<details>
<summary><b>AF: back end (v18)</b></summary>

```bash
cd hw/af/backend_v18
make all    # ndm syn fm_syn pnr fm_pnr sta gls_zd gls gls_min power summary  (~1 h 20 min)
```

`work/` is not versioned; logs cited by the documentation are copied to [`doc/ml_spec/evidencias/backend_v18/`](doc/ml_spec/evidencias/backend_v18/). `hw/af/backend/` is the frozen v17 run; do not edit it.

</details>

<details>
<summary><b>AF: FPGA prototype</b></summary>

See [`sw/README.md`](sw/README.md) and [`sw/af_v18/README.md`](sw/af_v18/README.md). In short, on Windows with Vivado 2023.2: `run_all.bat` (co-simulation, then build), then `vivado -mode batch -source scripts\program.tcl`, and a terminal at 115 200 8N1.

</details>

<details>
<summary><b>VF: revalidated baselines and target_hw_v2</b></summary>

```bash
# Item 16: baselines with original and corrected labels, 5 seeds each
cd ml/vf/baseline_rotulos
for r in original corrigido; do bash src/roda_treinos.sh $r; done
python src/avalia.py original; python src/avalia.py corrigido   # refuses to overwrite existing results

# Item 15: CV of the dense model and the pruning sweep (resumable; never reads the test set)
cd ../target_hw_v2
bash src/roda_fase1.sh && python src/avalia.py
```

The v2 test evaluation (`src/avalia_teste.py`) has already run and **refuses to run again** (`results/fase4/` exists). Raw data and caches are not versioned; their sha256 are in [`MANIFEST.sha256`](ml/vf/target_hw_v2/MANIFEST.sha256). Use `curl -L` for PhysioNet downloads.

</details>

---

## Repository layout

<details>
<summary><b>Show tree</b></summary>

```text
.
├── doc/
│   ├── ml_spec/                    # ML specification (LaTeX, ch. 1–7) + evidence, data, checking scripts
│   │   ├── capitulos/              # 01_protocolo … 07_matriz
│   │   ├── evidencias/             # Logs cited by the text (regressions, back end, prove-acc, …)
│   │   ├── dados/  scripts/        # Derived data and the scripts that produce/check it
│   │   └── analises/               # v17 / v17b re-exports (history)
│   ├── hw_docs/
│   │   ├── spec_af/                # AF microarchitecture spec, rev. 1.6 (+ frozen v17 §11)
│   │   ├── vplan_af/               # AF verification plan, rev. 2.0
│   │   ├── backend_af/             # AF back-end report, rev. 2.0 (+ frozen v17)
│   │   └── spec_vf/                # Legacy VF testplan
│   ├── ml_docs/af_training_rca/    # AF training RCAs and per-tag metrics
│   ├── sw_docs/fpga_af/            # AF FPGA prototype and software report, rev. 1.1
│   ├── dv_docs/root_cause_analysis/# VF verification RCAs
│   └── architecture.md
│
├── ml/
│   ├── af/target_hw/
│   │   ├── src/                    # dsp_pipeline, model, train, export_weights, afib_golden, export_ecg_vectors
│   │   ├── staging/v18/            # v18 export used by the FPGA flow
│   │   ├── weights/                # Checkpoints v02 … v18 (v18 = official)
│   │   └── metrics/                # Only v18 and v18b are versioned
│   └── vf/
│       ├── baseline/  baseline_leakage/   # Phukan et al. replication (legacy labels)
│       ├── baseline_rotulos/       # Item 16: revalidation with corrected labels
│       ├── target_hw/              # Legacy pruned model + hls4ml project
│       └── target_hw_v2/           # Item 15: pre-registered retraining
│
├── hw/
│   ├── af/
│   │   ├── frontend/               # Tape-out RTL, UVM testbench, Makefile (VCS)
│   │   ├── backend_v18/            # Back end, official (v18)
│   │   └── backend/                # Back end, v17 (frozen history)
│   ├── af_soc_v18/                 # FPGA copy of the RTL + UVM + AXI4-Stream wrapper
│   └── vf/                         # Legacy VF RTL, UVM, reference model, Genus synthesis
│
├── sw/
│   ├── af_v18/                     # Self-contained Basys 3 / NEORV32 Vivado bundle (firmware v1, self-test)
│   ├── af_v18_stream/              # Firmware v2 (stream mode), PC host, board results of the test split
│   ├── board_bringup/              # Basys 3 blink test (board, cable, hardware manager)
│   └── vf/                         # Legacy VF NEORV32 firmware and test-data generator
│
└── ref/                            # Reference papers (PDFs not versioned)
```

</details>

### Generated parameters and their copies

All copies of the AF parameter package carry hash `4EBF3FF6` (v18) since commit `211f08f` ([`06_fa_int8.tex`](doc/ml_spec/capitulos/06_fa_int8.tex), table of artifact hashes).

| Artifact | Copies |
| :--- | :--- |
| `afib_params.svh` (generated by `export_weights.py`) | `ml/af/target_hw/staging/v18/`, `ml/af/target_hw/src/`, `ml/af/target_hw/weights/quantized_weights/`, `hw/af/frontend/rtl/`, `hw/af_soc_v18/rtl/` |
| AF exporter, golden and C/DPI-C models | `ml/af/target_hw/src/` → `hw/af/frontend/afib_export_ext/`, `hw/af_soc_v18/afib_export_ext/` |
| VF `weights_pkg.sv` (legacy) | `ml/vf/target_hw/rtl/` → `hw/vf/frontend/{rtl,uvm_tb,ref_model}/` |

---

## Databases (PhysioNet)

| Database | Use |
| :--- | :--- |
| MIT-BIH Atrial Fibrillation (`afdb`) | AF: training, validation and internal test |
| Long-Term AF (`ltafdb`), Normal Sinus Rhythm (`nsrdb`) | AF: reserved for the external test (pending) |
| MIT-BIH Malignant Ventricular Ectopy (`vfdb`) | VF v2: VF and non-VF (co-primary) |
| Creighton University Ventricular Tachyarrhythmia (`cudb`) | VF: VF inside the annotated `[ … ]` segment only |
| MIT-BIH Arrhythmia (`mitdb`) | VF: non-VF rhythms |
| MIT-BIH Noise Stress Test (`nstdb`) | VF: baseline wander, electrode and muscle noise |

---

## History and known divergences

<details>
<summary><b>AF model history: v1 → v17b → v18</b></summary>

- **v1 → v04**: changes documented by RCA ([`af_training_rca/`](doc/ml_docs/af_training_rca/README.md)).
- **v05 → v16**: tags and test metrics only, with no causal attribution ([`05_fa_iteracoes.tex`](doc/ml_spec/capitulos/05_fa_iteracoes.tex)).
- **v17 / v17b**: **discarded** on 2026-11-21. The v17 back end (`772D2AC1`, [`hw/af/backend/`](hw/af/backend/)) was closed with a checkpoint whose test G-Mean is 69.43 % FP32, not the 88.43 % reported as "v17". It remains as a demonstration of the flow.
- **v18**: chosen because it fixes the train/validation curve divergence raised by the advisor. The gap came mostly from validation record 04043 (tachycardic sinus rhythm), which points to heart rate as a possible confounder. No ablation shows the model relies on it ([`05_fa_iteracoes.tex`](doc/ml_spec/capitulos/05_fa_iteracoes.tex)).

</details>

<details>
<summary><b>Known divergences</b></summary>

The authoritative list is [`divergencias_tcc.md`](doc/ml_spec/divergencias_tcc.md) (thesis text and documents) together with the pending-work tables of chapter 7. Points that matter when reading the repository:

- **AF latency (D5, resolved).** The RTL always used the 2/2/2 flush. Spec rev. 1.4 adopted it: 240 920 cycles. The 2/0/1 schedule (−995 cycles, 0.41 %) is a future optimization.
- **AF technology (D6 of `divergencias_tcc.md`).** The spec targets TSMC 65 nm LP. The back end was closed on generic Nangate45.
- **AF vPlan.** Rev. 2.0 predates spec revs. 1.3–1.6, and no vPlan item checks cycles per window yet (item 8).
- **AF coverage waivers.** W1/W2 were proven for v17 (`772D2AC1`) and are reachable on v18. They stay in the `.el` with a warning, and only the raw 95.25 % is quoted.
- **VF legacy window length.** Training used 1250 samples; the golden model, HLS and RTL use 1000 (`AvgPool(40)`). `target_hw_v2` uses 1000 samples end to end.
- **VF legacy checkpoints.** Two `*_PODADA.pt` files share a name but differ in content.
- **AF-ML-RCA-003.** It cites record `08431`, which is not in the AFDB (probably `08434`; to be confirmed by the author).

</details>

---

<div align="center">
<sub>VentiSoC · University of Brasília · Electronic Engineering · 2026</sub>
</div>
