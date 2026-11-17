# VentiSoC — Software and Hardware Architecture

This document describes the architecture of both applications with Mermaid diagrams (rendered by GitHub). The diagrams are derived from the source code: module names, ports and file names match the repository. Items marked *planned* do not exist yet.

- [1. System overview](#1-system-overview)
- [2. AF — atrial fibrillation accelerator](#2-af--atrial-fibrillation-accelerator)
- [3. VF — ventricular fibrillation accelerator](#3-vf--ventricular-fibrillation-accelerator)

---

## 1. System Overview

Both accelerators are built the same way: a host conditions the ECG signal, the accelerator runs a fixed-weight 1D-CNN, and the host reads the class. The models are trained in `ml/`, their parameters are exported to SystemVerilog, and the RTL is checked bit-true against a software golden model.

```mermaid
flowchart LR
    ECG["ECG front end<br/>(electrodes + ADC)"] --> HOST
    subgraph HOST["Host (NEORV32 RISC-V SoC)"]
        DSP["Signal conditioning (planned;<br/>today done in Python)<br/>filtering, resampling,<br/>normalization, quantization"]
        FW["Firmware<br/>stream samples, read result"]
        DSP --> FW
    end
    FW -- "AF: 8-pin serial interface" --> AF["AF accelerator<br/>afib_target_top<br/>TSMC 65 nm LP"]
    FW -- "VF: AXI4-Stream (SLINK)" --> VF["VF accelerator<br/>cnn_top<br/>GPDK 45 nm / Zynq-7020"]
    AF -- "pred_out, valid_out" --> FW
    VF -- "3 logits (Q6.10)" --> FW
```

| | AF | VF |
| :--- | :--- | :--- |
| Task | Binary: Normal / AF | 3 classes: Normal / VF / Noise |
| Window | 1500 samples (25 s at 60 Hz) | 1000 samples in RTL/HLS (see *Known Divergences* in the README) |
| Arithmetic | INT8 × INT8 → INT21, one folded MAC | Q6.10 (16 bit), parallel PEs, 37-bit accumulators |
| Interface | 8 pins, bit-serial input | AXI4-Stream with backpressure |
| Host DSP | *Planned* on NEORV32 (today done in Python) | Done in Python (`sw/vf/data_test/`) |

---

## 2. AF — Atrial Fibrillation Accelerator

### 2.1 Software flow: training → export → verification

`ml/af/target_hw/src/` is the single source of truth for the model and the exporter. `hw/af/frontend/afib_export_ext/` holds the copies used by the UVM flow (`Makefile`, `tb/afib_tb.f`); they must stay byte-identical.

```mermaid
flowchart TB
    subgraph ML["ml/af/target_hw/src"]
        AFDB[("PhysioNet AFDB<br/>23 records")] --> DSPP["dsp_pipeline.py<br/>HP 0.5 Hz, LP 28 Hz, resample to 60 Hz,<br/>z-score, 15 / 3 / 5 patient split"]
        DSPP --> TRAIN["train.py<br/>Friendly-SAM + AdamW, EMA,<br/>bounded KL loss, BN recalibration,<br/>threshold calibration"]
        MODEL["model.py<br/>AFib_ASIC, 921 parameters"] --> TRAIN
        TRAIN --> CKPT[("weights/TAG/<br/>afib_golden_model.pth")]
        CKPT --> EXP["export_weights.py<br/>BN folding, INT8 PTQ,<br/>tau folded into fc.bias"]
        EXP --> SVH["afib_params.svh<br/>(generated, SHA-256 + HASH32)"]
        EXP --> HDR["afib_params.h"]
        EXP --> VEC["tb_vectors/<br/>clinical windows + CP0..CP9"]
        GOLD["afib_golden.py<br/>NumPy bit-true model"] --- EXP
    end
    subgraph HW["hw/af/frontend"]
        RTL["rtl/*.sv<br/>afib_target_top"]
        TB["tb/ UVM testbench"]
        CREF["afib_export_ext/afib_ref_model.c<br/>(DPI-C)"]
        SELF["selftest_afib_golden.py<br/>cross-checks Python, C, schedule model"]
    end
    SVH -- "copy to rtl/" --> RTL
    HDR --> CREF
    VEC --> TB
    CREF --> TB
    RTL --> TB
```

### 2.2 Hardware: `afib_target_top`

One clock pin, two clock domains: the FSM, deserializer and output register run on the free-running `clk`; the line buffers, MAC, pool trackers and GAP run on `clk_dp`, which is gated off while the FSM is in `IDLE` (more than 99 % of the time at 60 Hz).

```mermaid
flowchart LR
    subgraph PINS_IN["Input pins"]
        CLK["clk (10 MHz)"]
        RST["rst_n"]
        EN["en"]
        VIN["valid_in"]
        DIN["data_in<br/>(serial, MSB first)"]
    end

    subgraph TOP["afib_target_top"]
        RS["Reset synchronizer<br/>(2 flops)"]
        FSM["fsm<br/>IDLE, SHIFT_IN, MAC_CALC,<br/>INTER_PROC, FLUSH, TX_OUT"]
        CG["afib_clock_gate<br/>(ICG)"]
        subgraph SR["shift_reg"]
            DES["Deserializer<br/>8 bits to INT8"]
            LB["Line buffers K = 5<br/>LB1: 1 x INT8<br/>LB2: 4 x UINT7<br/>LB3: 8 x UINT7"]
            DES --> LB
        end
        subgraph FMAC["folded_mac"]
            ROM["Weight / bias ROM<br/>(afib_params.svh)"]
            MUL["8 x 8 signed multiplier"]
            ACC["21-bit accumulator<br/>(bias preload)"]
            REQ["Requantizer<br/>shift 8/7/8, saturate, ReLU"]
            POOL["MaxPool(3,3) trackers"]
            GAP["GAP sums (16 ch)<br/>shifted right by 6 into FC"]
            ROM --> MUL --> ACC --> REQ --> POOL --> GAP
        end
        OUT["out_reg<br/>pred = ~logit[20]"]
    end

    subgraph PINS_OUT["Output pins"]
        VOUT["valid_out"]
        POUT["pred_out"]
        BUSY["busy"]
    end

    RST --> RS --> FSM
    CLK --> CG
    EN --> FSM
    VIN --> FSM
    DIN --> DES
    FSM -- "clk_gate_en" --> CG
    CG -- "clk_dp" --> LB
    CG -- "clk_dp" --> FMAC
    FSM -- "shift_en, push, flush, cnt_idx" --> SR
    FSM -- "acc_clr, mac_en, proc_en, pool_first/last" --> FMAC
    LB -- "act (INT8 operand)" --> MUL
    POOL -- "pool1_col / pool2_col" --> LB
    ACC -- "logit (FC)" --> OUT
    FSM -- "pred_en, busy_d, valid_d" --> OUT
    OUT --> VOUT
    OUT --> POUT
    OUT --> BUSY
```

Network computed per window (bit-exact with `afib_golden.py`):

```mermaid
flowchart LR
    X["Input<br/>1 x 1500 INT8"] --> C1["Conv1 1 to 4, k=5<br/>+ BN + ReLU"] --> P1["MaxPool 3<br/>4 x 500"]
    P1 --> C2["Conv2 4 to 8, k=5<br/>+ BN + ReLU"] --> P2["MaxPool 3<br/>8 x 166"]
    P2 --> C3["Conv3 8 to 16, k=5<br/>+ BN + ReLU"] --> P3["MaxPool 3<br/>16 x 55"]
    P3 --> G["GAP<br/>sum shifted right by 6"] --> FC["FC 16 to 1"] --> D{"logit ≥ 0"}
    D -- "yes" --> AFIB["pred_out = 1 (AF)"]
    D -- "no" --> NORM["pred_out = 0 (Normal)"]
```

### 2.3 Control FSM (`fsm.sv`)

```mermaid
stateDiagram-v2
    [*] --> IDLE
    IDLE --> SHIFT_IN: en and valid_in
    SHIFT_IN --> SHIFT_IN: byte incomplete or stalled
    SHIFT_IN --> IDLE: byte complete, LB1 warming up
    SHIFT_IN --> MAC_CALC: byte complete, LB1 warm
    MAC_CALC --> MAC_CALC: count below C_in x K
    MAC_CALC --> INTER_PROC: count = C_in x K
    INTER_PROC --> MAC_CALC: next channel, next layer or FC
    INTER_PROC --> IDLE: sample done, window not complete
    INTER_PROC --> FLUSH: window complete, flush pending
    INTER_PROC --> TX_OUT: FC done
    FLUSH --> MAC_CALC: zero column pushed
    TX_OUT --> IDLE: valid_out pulse (1 cycle)
```

### 2.4 Verification environment (`hw/af/frontend/tb/`, Synopsys VCS)

```mermaid
flowchart LR
    subgraph TEST["test/ (afib_tests.sv)"]
        VSEQ["seq/afib_vseq_lib.sv<br/>virtual sequences"]
    end
    subgraph ENV["env/ (afib_env)"]
        subgraph AGENT["agent/ (afib_agent)"]
            SQR["afib_sequencer"] --> DRV["afib_driver"]
            MON["afib_monitor"]
        end
        PMON["afib_probe_monitor<br/>(DV hooks, CP0..CP9)"]
        REF["afib_ref_model.sv"]
        SB["afib_scoreboard<br/>bit-true compare"]
        COV["afib_cov<br/>functional coverage"]
    end
    CMODEL["afib_ref_model.c<br/>(DPI-C)"]
    VECS[("tb_vectors<br/>synthetic + clinical")]
    DUT["DUT: afib_target_top<br/>+ afib_dv_bind (SVA)"]

    VSEQ --> SQR
    DRV -- "afib_if" --> DUT
    DUT -- "afib_if" --> MON
    DUT -- "afib_probe_if" --> PMON
    VECS --> DRV
    VECS --> REF
    CMODEL --> REF
    MON --> SB
    PMON --> SB
    REF --> SB
    MON --> COV
    PMON --> COV
```

### 2.5 Host firmware (*planned*)

The AF signal conditioning currently runs in Python (`dsp_pipeline.py`). The specification moves it to the NEORV32 host:

```mermaid
flowchart LR
    ADC["ADC samples"] --> HP["High-pass 0.5 Hz"] --> LP["Anti-alias LP 28 Hz"] --> RS["Resample to 60 Hz"] --> Z["z-score per window"] --> Q["INT8 quantization<br/>(clip range from afib_params.h)"]
    Q --> TX["Bit-bang 8 bits MSB first<br/>valid_in / data_in, wait busy = 0"]
    TX --> RX["Wait valid_out, read pred_out"]
    RX --> GATE["Stop clk while busy = 0"]
```

---

## 3. VF — Ventricular Fibrillation Accelerator

### 3.1 Software flow: training → pruning → export → HLS / RTL / SoC

```mermaid
flowchart TB
    subgraph ML["ml/vf"]
        DB[("PhysioNet<br/>mitdb, cudb, nstdb")]
        BASE["baseline/ and baseline_leakage/<br/>Phukan et al. replication"]
        DB --> BASE
        DB --> M["target_hw/src/model.py<br/>dataset, VentricularFibrillationCNN,<br/>focal-loss fine-tuning"]
        M --> PR["prune_cnn_vf.py<br/>L1 structured pruning<br/>16/32/48 to 6/12/19"]
        PR --> M
        M --> PT[("weights/*.pt")]
        PT --> EM["export_model.py<br/>TorchScript golden model"]
        PT --> EW["export_weights.py<br/>weights_pkg.sv (Q6.10)"]
        PT --> HLS["convert_hls4ml.py<br/>hls4ml to Vitis HLS"]
        DB --> STIM["export_mitbih_stimuli.py<br/>Q10 stimuli"]
    end
    subgraph HWV["hw/vf"]
        RTLV["frontend/rtl/cnn_top.sv"]
        UVM["frontend/uvm_tb/<br/>scoreboard via DPI-C"]
        DPI["ref_model/dpi_c_wrapper.cpp"]
        SYN["backend/synthesis/<br/>Cadence Genus, gsclib045"]
    end
    subgraph SWV["sw/vf"]
        GEN["data_test/soc_validation_script.py<br/>ecg_data.h"]
        FWV["neorv32/src/main.c"]
    end
    EW --> RTLV
    EM --> DPI --> UVM
    STIM --> UVM
    RTLV --> UVM
    RTLV --> SYN
    HLS --> IP["hls/ IP for xc7z020<br/>(AXI4-Stream)"]
    GEN --> FWV
```

### 3.2 Hardware: `cnn_top`

All blocks are connected by AXI4-Stream `tdata` / `tvalid` / `tready` with backpressure. Each convolution layer is followed by one `folded_batchnorm_relu` and one pooling instance per output channel (`generate` blocks).

```mermaid
flowchart LR
    IN["s_axis<br/>16-bit Q6.10 sample"] --> CV1["conv_layer u_conv1<br/>1 to 6, k=11"]
    CV1 --> BN1["folded_batchnorm_relu x6"] --> MP1["max_pooling_1d x6<br/>POOL_SIZE 5"]
    MP1 --> CV2["conv_layer u_conv2<br/>6 to 12, k=7"]
    CV2 --> BN2["folded_batchnorm_relu x12"] --> MP2["max_pooling_1d x12<br/>POOL_SIZE 5"]
    MP2 --> CV3["conv_layer u_conv3<br/>12 to 19, k=5"]
    CV3 --> BN3["folded_batchnorm_relu x19"] --> AP["average_pooling_1d x19<br/>POOL_SIZE 40"]
    AP -- "304-bit parallel" --> P2S["axis_parallel_to_serial u_p2s<br/>19 x 16 bit"]
    P2S -- "16-bit serial" --> FCL["fully_connected_layer u_fc<br/>19 to 3, 3 parallel MACs"]
    FCL --> OUTV["m_axis 48 bit<br/>logit i in bits 16i+15..16i<br/>0 Normal, 1 VF, 2 Noise"]
    W[("weights_pkg.sv<br/>W / B constants")] -.-> CV1
    W -.-> CV2
    W -.-> CV3
    W -.-> FCL
```

`conv1d_top.sv`, `conv1d_fsm.v`, `sliding_window_buffer.v` and `processing_element.v` are the earlier block-level convolution engine. They are not instantiated by `cnn_top`.

### 3.3 SoC integration (hardware-in-the-loop)

```mermaid
flowchart LR
    subgraph SOC["NEORV32 SoC (FPGA)"]
        CPU["RV32 CPU<br/>main.c"]
        SLINK["SLINK<br/>stream link TX / RX FIFOs"]
        UART["UART0 19200 baud"]
        GPIO["GPIO LEDs"]
        CPU --> SLINK
        CPU --> UART
        CPU --> GPIO
    end
    SLINK -- "TX: WINDOW_SIZE samples" --> ACC["cnn_top"]
    ACC -- "RX: word0 = VF, Normal<br/>word1 = Noise" --> SLINK
    UART --> PC["Terminal<br/>PASS / FAIL scoreboard"]
```

Firmware loop (`sw/vf/neorv32/src/main.c`):

```mermaid
sequenceDiagram
    participant FW as main.c (NEORV32)
    participant SL as SLINK
    participant ACC as cnn_top
    loop for each test window i
        FW->>SL: put ecg_test_data[i][0..WINDOW_SIZE-1]
        SL->>ACC: AXI4-Stream samples
        ACC-->>SL: 3 logits
        SL-->>FW: raw_logits[0], raw_logits[1]
        FW->>FW: argmax gives 0 Normal, 1 VF, 2 Noise
        FW->>FW: compare with ecg_test_labels[i], print PASS or FAIL
        FW->>FW: light LED number = class
    end
```
