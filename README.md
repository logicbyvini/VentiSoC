# VentiSoC — Detecção de Arritmias em ECG com CNNs 1D Otimizadas para Hardware

![Status](https://img.shields.io/badge/Status-Em%20Desenvolvimento-yellow)
![PyTorch](https://img.shields.io/badge/PyTorch-2.x-EE4C2C?logo=pytorch&logoColor=white)
![TensorFlow](https://img.shields.io/badge/TensorFlow-Keras-FF6F00?logo=tensorflow&logoColor=white)
![Vitis HLS](https://img.shields.io/badge/Xilinx-Vitis%20HLS-004B87)
![SystemVerilog](https://img.shields.io/badge/Hardware-SystemVerilog%20%2F%20UVM-brightgreen)
![ASIC](https://img.shields.io/badge/ASIC-TSMC%2065nm%20LP-blue)

Trabalho de conclusão de curso de bacharelado em Engenharia Eletrônica pela Universidade de Brasília (UnB). O projeto cobre o treinamento, a poda, a quantização e a implementação em hardware de redes neurais convolucionais unidimensionais (CNN 1D) para a detecção de arritmias cardíacas a partir de sinais de eletrocardiograma (ECG). O hardware é integrado a um SoC de baixo custo baseado no processador RISC-V NEORV32.

O repositório contém duas aplicações independentes:

| Aplicação | Sigla | Tarefa | Implementada em hardware? |
| :--- | :---: | :--- | :---: |
| **Fibrilação Ventricular** | `vf` | 3 classes: Normal / FV / Ruído | Sim: RTL + UVM + síntese, e IP HLS para FPGA |
| **Fibrilação Atrial** | `af` | Binária: Normal / FA | Sim: RTL + UVM, com alvo de tape-out em TSMC 65nm LP |

---

## Visão Geral

A fibrilação ventricular é uma emergência médica com alta mortalidade, e a fibrilação atrial é a arritmia sustentada mais comum. Nos dois casos, o diagnóstico rápido e confiável é decisivo. Dispositivos implantáveis e monitores vestíveis ou de beira de leito exigem:

1. **Baixa latência** e processamento determinístico em tempo real.
2. **Alta eficiência energética e de área**, com o mínimo de potência e de recursos lógicos.
3. **Robustez a ruídos clínicos**, como oscilação de linha de base, ruído muscular, ruído de eletrodo e interferência da rede elétrica.

### Metodologia comum (estágios de modelo)

Os modelos de cada aplicação seguem a mesma progressão, refletida na estrutura de `ml/<app>/`:

| Estágio | Diretório | Descrição |
| :--- | :--- | :--- |
| **Baseline** | `baseline/` | Replicação do modelo do estado da arte (Phukan et al., 2025): 5 camadas convolucionais com kernel 3×1 (Tabela II do artigo). É a referência de métricas. |
| **Baseline com vazamento** | `baseline_leakage/` *(somente VF)* | A mesma replicação, com divisão aleatória dos dados (`--mode leakage`) para reproduzir o vazamento de dados que o próprio artigo reconhece. Serve apenas para evidenciar a diferença em relação ao split por paciente. |
| **Software otimizado** | `optim_sw/` | Variações arquiteturais exclusivamente em software, buscando métricas superiores às do estado da arte e dimensionando o custo computacional. |
| **Alvo de hardware** | `target_hw/` | Modelo compacto e *hardware-aware* (poda, BN folding, quantização em ponto fixo), que é a fonte dos parâmetros do RTL/HLS e dos vetores de verificação. |

Somente os modelos de `target_hw/` são implementados em hardware. Por isso, `hw/` e `sw/` contêm apenas as aplicações que possuem um `target_hw`.

---

## Modelos

### FV — Fibrilação Ventricular (`ml/vf/`)

| Característica | `baseline_leakage/` | `baseline/` | `target_hw/` |
| :--- | :--- | :--- | :--- |
| **Status** | Concluído | Concluído | Concluído: IP HLS gerado; RTL com 20 execuções UVM sem `UVM_ERROR`/`UVM_FATAL` (`hw/vf/frontend/logs/`) |
| **Framework** | TensorFlow / Keras | TensorFlow / Keras | PyTorch → hls4ml / RTL manual |
| **Classes (rótulo)** | 0 = VT/VF, 1 = Normal, 2 = Ruído | 0 = VT/VF, 1 = Normal, 2 = Ruído | 0 = Normal, 1 = FV, 2 = Ruído |
| **Bases (PhysioNet)** | `mitdb`, `cudb`, `nstdb` | `mitdb`, `cudb`, `nstdb` (`download_data.py` também baixa `vfdb`) | `mitdb`, `cudb`, `nstdb` |
| **Amostragem / janela** | 250 Hz / 1250 amostras (5 s) | 250 Hz / 1250 amostras (5 s) | 250 Hz / 1250 amostras no treino; 1000 amostras no HLS/RTL (ver [divergências](#divergências-conhecidas)) |
| **Pré-processamento** | Passa-altas Butterworth (ordem 4, 1 Hz) + normalização por janela | Passa-altas Butterworth (ordem 4, 1 Hz) + normalização por janela | Reamostragem linear + passa-faixa Butterworth de fase zero (0,5–25 Hz, ordem 4) |
| **Arquitetura** | 5× [Conv1D(k=3) + LeakyReLU + MaxPool(3)], com 8/16/32/64/128 filtros → Dense 32/16/8 → Softmax(3) | Idêntica ao `baseline_leakage` | 3 blocos Conv1D + BN + ReLU (ver tabela de topologia abaixo) |
| **Divisão dos dados** | Aleatória (com vazamento) | Por paciente (sem vazamento) | Por paciente |
| **Treinamento** | Adam, class weights | Adam, class weights | Focal Loss + data augmentation, fine-tuning após poda L1 |
| **Quantização** | — | — | Ponto fixo Q6.10 (16 bits); estímulos com escala Q10 (×1024) |
| **Métricas (teste)** | Acurácia 100 % (829 janelas), F1 macro 0,99 | Acurácia 92 % (1762 janelas), F1 macro 0,88; recall VT/VF 0,70 | Acurácia 87,65 %, sensibilidade FV 98,64 %, precisão FV 83,46 %, especificidade Normal 68,92 %, F1 macro 87,89 % |

> Não há um estágio `optim_sw/` para a FV no repositório. O modelo original não podado (16/32/48 filtros, `cnn_fv_pytorch_melhor_3classes.pt`) fica em `target_hw/weights/` e não tem script de treino versionado.

#### Topologia e poda do modelo `target_hw` (FV)

A poda estruturada por magnitude (L1, `podar_cnn_fv.py`) retém 40 % dos filtros de cada camada convolucional.

| Camada | Original | Podada | Kernel / Padding | Ativação / Pooling |
| :--- | :---: | :---: | :---: | :---: |
| **Entrada** | 1 × 1250 | 1 × 1250 (1 × 1000 no HLS/RTL) | — | — |
| **Conv1D_1 + BN** | 16 filtros | **6 filtros** | k=11, p=5 | ReLU + MaxPool(5) |
| **Conv1D_2 + BN** | 32 filtros | **12 filtros** | k=7, p=3 | ReLU + MaxPool(5) |
| **Conv1D_3 + BN** | 48 filtros | **19 filtros** | k=5, p=2 | ReLU + AdaptiveAvgPool(1)¹ |
| **Classificador** | Linear(48, 3) | **Linear(19, 3)** | — | Dropout(0,4) + logits |

¹ No RTL, o pooling global é um `average_pooling_1d` com `POOL_SIZE = 40` em `cnn_top.sv`, que corresponde a uma janela de 1000 amostras (1000 / 5 / 5 = 40). Com 1250 amostras, o valor seria 50.

#### Implementações em hardware (FV)

| Fluxo | Local | Detalhes |
| :--- | :--- | :--- |
| **HLS (FPGA)** | `ml/vf/target_hw/hls/` | hls4ml → Vitis HLS, alvo Zynq-7000 `xc7z020clg400-1` (PYNQ-Z2), `io_stream` (AXI4-Stream). Precisão global `ap_fixed<16,6>`; classificador `ap_fixed<18,8>` com `ReuseFactor = 57`; convoluções com reúso `11 / 42 / 60`. |
| **RTL manual (ASIC)** | `hw/vf/frontend/rtl/` | `cnn_top.sv` com interface AXI4-Stream (backpressure), Q6.10, acumuladores de 37 bits, pesos em `weights_pkg.sv`. |
| **Verificação** | `hw/vf/frontend/uvm_tb/` | UVM com scoreboard bit-true contra o golden model (TorchScript/DPI-C, `hw/vf/frontend/ref_model/`), cobertura no Cadence Xcelium/IMC (`run_imc.sh`). |
| **Síntese lógica** | `hw/vf/backend/synthesis/` | Cadence Genus (`fv_detection.tcl`, `run_first.tcl`, `run_seeds.tcl`) com a biblioteca `gsclib045` (Cadence GPDK 45 nm). |
| **Firmware (SoC)** | `sw/vf/neorv32/` | Firmware C bare-metal para o NEORV32: envia as janelas de ECG ao acelerador via AXI4-Stream e faz o argmax dos 3 logits. `sw/vf/data_test/` gera o `ecg_data.h` de validação. |

---

### FA — Fibrilação Atrial (`ml/af/`)

| Característica | `baseline/` | `optim_sw/` | `target_hw/` |
| :--- | :--- | :--- | :--- |
| **Status** | Planejado | Planejado | Candidato a tape-out (`v17_TapeOutCandidate_SAM_CleanDSP_60HzASIC`) |
| **Framework** | — | — | PyTorch |
| **Classes (rótulo)** | — | — | 0 = Normal, 1 = FA (`pred_out = 1` ⇔ logit ≥ 0) |
| **Base (PhysioNet)** | — | — | MIT-BIH AFDB v1.0.0 (`afdb`) |
| **Divisão dos dados** | — | — | Inter-paciente: 15 de treino, 3 de validação, 5 de teste |
| **Amostragem / janela** | — | — | 60 Hz / 1500 amostras (25 s, sem sobreposição) |
| **Pré-processamento (DSP no host)** | — | — | Passa-altas Butterworth (0,5 Hz, ordem 4), passa-baixas anti-aliasing (28 Hz, ordem 4), reamostragem para 60 Hz, z-score por janela, quantização INT8 da entrada |
| **Arquitetura** | — | — | `AFib_ASIC`: 3 blocos [Conv1d(k=5, p=2) + BN + ReLU + MaxPool(3,3)], com 4/8/16 canais → GAP → Linear(16, 1); **921 parâmetros** |
| **Treinamento** | — | — | Friendly-SAM + AdamW, EMA, *bounded KL loss* (logits em ±4), recalibração exata de BN e limiar calibrado na validação (0,567) |
| **Quantização** | — | — | INT8 simétrico (PTQ) com BN folding, acumulador INT21, shifts de requantização 8/7/8 e GAP `>> 6` |
| **Métricas (teste, FP32)** | — | — | Acurácia 87,29 %, ROC-AUC 97,08 %, G-Mean 88,43 %, sensibilidade 95,94 %, especificidade 81,50 %, F1 (FA) 85,81 % (6638 janelas; VP 2551 / FP 736 / VN 3243 / FN 108) |
| **Métricas (INT8 bit-true)** | — | — | A definir (linha `[ASIC INT8]` de `export_weights.py`) |

#### Topologia do modelo `target_hw` (FA)

| Bloco | Camadas | Saída | Parâmetros | Mapeamento em hardware |
| :--- | :--- | :---: | :---: | :--- |
| **Entrada** | — | 1 × 1500 | — | Amostras INT8 seriais |
| **Bloco 1** | Conv1d(1,4,5,p=2), BN(4), ReLU, MaxPool(3,3) | 4 × 500 | 24 + 8 | LB1, MAC dobrado, clamp, pool tracker 1 |
| **Bloco 2** | Conv1d(4,8,5,p=2), BN(8), ReLU, MaxPool(3,3) | 8 × 166 | 168 + 16 | LB2, MAC dobrado, clamp, pool tracker 2 |
| **Bloco 3** | Conv1d(8,16,5,p=2), BN(16), ReLU, MaxPool(3,3) | 16 × 55 | 656 + 32 | LB3, MAC dobrado, clamp, pool tracker 3 |
| **Cabeça** | AdaptiveAvgPool1d(1), Dropout, Linear(16,1) | 1 | 17 | Registradores GAP, `>> 6`, MAC dobrado, sinal |
| **Total** | | | **921** | 836 pesos INT8, 29 biases INT21, 3 shifts |

#### Implementação em hardware (FA)

| Item | Especificação |
| :--- | :--- |
| **Tecnologia alvo** | TSMC 65nm LP (MPW), com até 8 pinos de sinal |
| **Interface** | 8 pinos: `clk`, `rst_n`, `en`, `valid_in`, `data_in` (serial, MSB primeiro), `valid_out`, `pred_out`, `busy` |
| **Clock** | 10 MHz nominal, domínio único; o host pode parar o clock com `busy = 0` |
| **Datapath** | 1 MAC dobrado 8×8 → 21 bits, multiplexado no tempo; parâmetros fixos em `afib_params.svh` (gerado, com hash de consistência) |
| **Desempenho** | 215 296 MACs por janela; latência de fim de janela de 1549 ciclos (154,9 µs); cerca de 24 ms por janela a 10 MHz; ciclo de trabalho de 0,096 % |
| **Área estimada** | ≈ 956 flip-flops |
| **RTL** | `hw/af/frontend/rtl/` (`afib_target_top.sv`, `fsm.sv`, `folded_mac.sv`, `shift_reg.sv`, `out_reg.sv`, `afib_clock_gate.sv`) |
| **Verificação** | UVM em Synopsys VCS/Verdi (`hw/af/frontend/Makefile`), com modelo de referência C via DPI-C e vetores bit-true por checkpoint (CP0–CP9). Última regressão: 19 testes × 3 seeds, 57/57 PASS. |
| **Backend** | `hw/af/backend/` (a fazer) |
| **Firmware (host DSP)** | Ainda não implementado. O pré-processamento será executado no NEORV32, conforme a especificação. |

---

## Estrutura do Repositório

```text
.
├── doc/
│   ├── dv_docs/                       # FV: vPlan e análises de causa raiz (RCA-001..005)
│   ├── hw_docs/
│   │   ├── spec_af/af_spec.tex        # FA: especificação de microarquitetura (Rev. 1.2)
│   │   ├── vplan_af/af_vplan.tex      # FA: plano de verificação (Rev. 2.0)
│   │   └── spec_vf/TESTPLAN_AND_SPECS.md  # FV: especificação funcional e testplan
│   ├── ml_docs/af_hw_rca/             # FA: RCAs da co-otimização ML ↔ HW
│   └── sw_docs/
│
├── ml/
│   ├── af/
│   │   ├── baseline/                  # (planejado)
│   │   ├── optim_sw/                  # (planejado)
│   │   └── target_hw/
│   │       ├── src/
│   │       │   ├── dsp_pipeline.py    # Download AFDB, DSP 60 Hz e split inter-paciente
│   │       │   ├── model.py           # Topologia AFib_ASIC (921 parâmetros)
│   │       │   ├── train.py           # Treino SAM/EMA/KL e calibração do limiar
│   │       │   ├── export_weights.py  # BN folding, PTQ INT8, afib_params.svh/.h, tb_vectors
│   │       │   ├── afib_golden.py     # Modelo bit-true em NumPy (checkpoints CP0..CP9)
│   │       │   ├── afib_export_ext/   # Modelo C (DPI-C), sched_model.py e selftest
│   │       │   └── tb_vectors/        # Vetores clínicos gerados para o UVM
│   │       ├── weights/               # Checkpoints por versão (v02..v17)
│   │       ├── metrics/  images/      # Métricas e curvas por versão (ignorados pelo git)
│   │       └── data/                  # afdb-1.0.0, nsrdb-1.0.0 (ignorados pelo git)
│   │
│   └── vf/
│       ├── baseline/                  # Phukan et al. replicado, split por paciente
│       │   ├── src/ (download_data.py, train.py)
│       │   ├── models/  results/  data/
│       ├── baseline_leakage/          # Phukan et al. replicado, modos strict/leakage
│       │   ├── src/ (data_download.py, model_replicated.py)
│       │   ├── models/  results/  data/
│       └── target_hw/                 # CNN podada 6/12/19
│           ├── src/
│           │   ├── model.py           # Dataset, modelo e fine-tuning com Focal Loss
│           │   ├── podar_cnn_fv.py    # Poda L1 estruturada (16/32/48 → 6/12/19)
│           │   ├── export_model.py    # Golden model TorchScript (DPI-C)
│           │   ├── export_weights.py  # Gera rtl/weights_pkg.sv (Q6.10)
│           │   ├── exporta_mitbih.py  # Estímulos de verificação (Q10)
│           │   └── conversao_hls4ml.py# Conversão hls4ml / Vitis HLS
│           ├── hls/                   # Projeto hls4ml/Vitis HLS (firmware/, tb_data/)
│           ├── rtl/weights_pkg.sv
│           ├── weights/  results/  data/  # *.pt e data/ ignorados pelo git
│
├── hw/
│   ├── af/
│   │   ├── frontend/
│   │   │   ├── rtl/                   # RTL SystemVerilog do acelerador FA
│   │   │   ├── tb/                    # UVM: agent, env, seq, test, cov, scripts
│   │   │   ├── afib_export_ext/       # Modelo de referência C/DPI-C usado pelo TB
│   │   │   └── Makefile               # Fluxo VCS: vectors, comp, sim, regress, cov
│   │   └── backend/                   # (a fazer)
│   └── vf/
│       ├── frontend/
│       │   ├── rtl/                   # cnn_top.sv e camadas (AXI4-Stream, Q6.10)
│       │   ├── uvm_tb/                # Testbench UVM
│       │   ├── ref_model/             # Golden model e wrapper DPI-C
│       │   └── run_imc.sh  clean.sh  debug_waves.tcl
│       └── backend/synthesis/         # Genus: constraints/, scripts/, work/, reports/
│
├── sw/
│   └── vf/
│       ├── neorv32/                   # Firmware bare-metal do SoC (src/, out_files/)
│       └── data_test/                 # Gerador do ecg_data.h de validação
│
├── ref/hw_optimized/                  # Artigos de referência (PDFs ignorados pelo git)
├── .gitignore
└── README.md
```

---

## Bases de Dados Utilizadas (PhysioNet)

| Base | Uso |
| :--- | :--- |
| **MIT-BIH Arrhythmia Database (`mitdb`)** | FV: ritmo normal e arritmias de base |
| **Creighton University Ventricular Tachyarrhythmia Database (`cudb`)** | FV: episódios de taquicardia e fibrilação ventricular |
| **MIT-BIH Noise Stress Test Database (`nstdb`)** | FV: ruído de eletrodo (`em`), muscular (`ma`) e de linha de base (`bw`) |
| **MIT-BIH Malignant Ventricular Ectopy Database (`vfdb`)** | FV: baixada por `ml/vf/baseline/src/download_data.py` |
| **MIT-BIH Atrial Fibrillation Database (`afdb`)** | FA: treino, validação e teste inter-paciente |
| **MIT-BIH Normal Sinus Rhythm Database (`nsrdb`)** | FA: baixada em `ml/af/target_hw/data/`, mas ainda não usada no pipeline |

---

## Fluxo de Execução

### Pré-requisitos

```bash
pip install torch numpy scipy matplotlib seaborn scikit-learn wfdb hls4ml tensorflow
```

Ferramentas de EDA: Xilinx Vitis HLS (FV/FPGA), Cadence Xcelium/IMC/Genus (FV/ASIC) e Synopsys VCS/Verdi (FA).

### FV — Baselines

```bash
cd ml/vf/baseline/src
python download_data.py
python train.py --epochs 32 --batch_size 32

cd ../../baseline_leakage/src
python model_replicated.py --mode strict    # split por paciente
python model_replicated.py --mode leakage   # split aleatório (reproduz o artigo)
```

### FV — Modelo de hardware

```bash
cd ml/vf/target_hw/src
python podar_cnn_fv.py                          # 16/32/48 → 6/12/19 (requer weights/cnn_fv_pytorch_melhor_3classes.pt)
python model.py --epochs 45 --lr 1e-4           # fine-tuning (Focal Loss + augmentation)
python export_model.py                          # golden model TorchScript para DPI-C
python export_weights.py                        # rtl/weights_pkg.sv
python exporta_mitbih.py                        # estímulos Q10
python conversao_hls4ml.py                      # IP HLS para xc7z020clg400-1
```

### FA — Modelo de hardware e verificação

```bash
cd ml/af/target_hw/src
python train.py                                         # treino e calibração
python export_weights.py --num-vectors 32 --num-boundary 16   # afib_params.svh/.h + tb_vectors

cd ../../../../hw/af/frontend
python3 afib_export_ext/selftest_afib_golden.py         # cross-check das 4 implementações
make vectors && make comp
make regress SEEDS="1 2 3"                              # V1/V2/V3, resumo em build/regress.log
make cov                                                # relatórios URG com waivers
```

> Antes de compilar, copie para `hw/af/frontend/rtl/` o `afib_params.svh` gerado em `ml/af/target_hw/src/`. Nunca edite esse arquivo à mão.

---

## Divergências Conhecidas

- **Janela da FV:** o treino (`model.py`), as baselines e `sw/vf/data_test` usam 1250 amostras (5 s a 250 Hz). Já o golden model (`export_model.py`, `WINDOW_SIZE = 1000`), o HLS (`input_t` de 1000, `input_shape = (1, 1, 1000)`) e o RTL (`AvgPool(40)` em `cnn_top.sv`) foram gerados para 1000 amostras.
- **Rótulos da FV no firmware:** `sw/vf/neorv32/src/main.c` define `1 = Ruído` e `2 = Fibrilação`, mas o treino Python usa `1 = FV` e `2 = Ruído`.
- **Clock de síntese da FV:** `fv_detection.tcl` define `period_clk 0.8`, mas o comentário da mesma linha diz "10 MHz = 100 ns".
- **Tecnologia da FV:** o testplan histórico cita CMOS 65 nm, mas os scripts de síntese configuram `gsclib045` (45 nm).
