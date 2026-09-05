# Detecção de Fibrilação Ventricular em ECG em Tempo Real com CNN 1D Podada em FPGA

![Status](https://img.shields.io/badge/Status-Em%20Desenvolvimento-yellow)
![PyTorch](https://img.shields.io/badge/PyTorch-2.x-EE4C2C?logo=pytorch&logoColor=white)
![Vitis HLS](https://img.shields.io/badge/Xilinx-Vitis%20HLS-004B87)
![Target](https://img.shields.io/badge/Target-Zynq--7000%20(xc7z020)-blue)
![SystemVerilog](https://img.shields.io/badge/Hardware-SystemVerilog-brightgreen)

Trabalho de Conclusão de Curso (TCC) focado no projeto, poda estrutural, quantização e síntese em hardware de uma Rede Neural Convolucional Unidimensional (1D CNN) *Noise-Aware* dedicada à detecção precoce de Fibrilação Ventricular (FV) a partir de sinais de eletrocardiograma (ECG).

---

## 🎯 Visão Geral do Projeto

A Fibrilação Ventricular é uma emergência médica com alta taxa de mortalidade onde a rapidez e precisão no diagnóstico salvam vidas. Dispositivos implantáveis ou monitores de beira de leito exigem:
1. **Baixa Latência** e processamento determinístico em tempo real.
2. **Alta Eficiência Energética e de Área** (baixo uso de DSPs e LUTs na FPGA).
3. **Robustez a Ruídos Clínicos** (artefatos musculares, oscilação de linha de base e ruído de rede elétrica).

### Destaques da Solução:
- **Classificação Tripla (*Noise-Aware*):** Classe 0 (Normal), Classe 1 (Fibrilação Ventricular) e Classe 2 (Ruídos/Artefatos), evitando falsos disparos causados por movimentação do paciente.
- **Poda Estruturada por Magnitude (Norma L1):** Redução substancial de canais das camadas convolucionais (16-32-48 para 6-12-19), viabilizando a implementação em FPGAs compactas.
- **Função de Perda Focal (Focal Loss):** Mitigação do desbalanceamento severo de dados cardiológicos.
- **Co-simulação HW/SW:** Golden Model gerado via TorchScript integrado a ambiente de verificação com SystemVerilog/DPI-C.

---

## 🏗️ Topologia da Rede e Poda

| Camada | Configuração Original | Configuração Podada | Kernel / Stride | Ativação / Pooling |
| :--- | :---: | :---: | :---: | :---: |
| **Entrada** | 1 x 1000 | 1 x 1000 | - | - |
| **Conv1D_1 + BN** | 16 filtros | **6 filtros** | k=11, p=5 | ReLU + MaxPool(5) |
| **Conv1D_2 + BN** | 32 filtros | **12 filtros** | k=7, p=3 | ReLU + MaxPool(5) |
| **Conv1D_3 + BN** | 48 filtros | **19 filtros** | k=5, p=2 | ReLU + AvgPool(40) |
| **Classificador** | Linear(48, 3) | **Linear(19, 3)** | - | Softmax / Logits |

---

## 📂 Estrutura do Repositório

```text
.
├── cnn_fibrilacao_ventricular/
│   ├── codigo/                  # Pipeline de Machine Learning e Síntese
│   │   ├── exporta_mitbih.py    # Geração de vetores quantizados (3 classes + corners)
│   │   ├── treinar_cnn_fv.py    # Treinamento e Fine-Tuning com Focal Loss
│   │   ├── podar_cnn_fv.py      # Poda estruturada por magnitude L1
│   │   ├── export_model.py      # Exportação para TorchScript (Golden Model DPI-C)
│   │   └── conversao_hls4ml.py  # Conversão PyTorch -> C++ HLS para síntese no Vitis
│   ├── rtl/                     # Código de Hardware / SystemVerilog
│   │   └── weights_pkg.sv       # Package contendo os pesos quantizados da rede
│   ├── dados_teste/             # Vetores de estímulo para simulação
│   │   ├── ecg_mega_dataset.txt # Estímulos quantizados em 16 bits (Q10)
│   │   └── ecg_real_data.txt    # Sinais reais de teste
│   ├── modelos/                 # Checkpoints e artefatos de inferência (.pt)
│   │   ├── cnn_fv_pytorch_melhor_3classes.pt        # Modelo base pré-poda
│   │   ├── cnn_fv_podada_30.pt                     # Modelo recém-podado (base do fine-tuning)
│   │   ├── cnn_fv_pytorch_melhor_3classes_PODADA.pt # Modelo podado definitivo
│   │   └── cnn_fv_golden.pt                        # TorchScript para o Scoreboard SV
│   └── resultados/              # Métricas, matrizes de confusão e gráficos clínicos
│       ├── acuracia_treinamento_validacao_3classes.png
│       └── metricas_desempenho_3classes.csv
├── .gitignore                   # Regras estritas ignorando saídas de compilação LLVM/HLS
└── README.md
```

---

## 🔬 Bases de Dados Utilizadas (PhysioNet)

1. **MIT-BIH Arrhythmia Database (`mitdb`):** Sinais de ritmo sinusal normal e arritmias de base.
2. **Creighton University Ventricular Tachyarrhythmia Database (`cudb`):** Episódios reais de taquicardia e fibrilação ventricular.
3. **MIT-BIH Noise Stress Test Database (`nstdb`):** Ruído de movimento de eletrodo (`em`), ruído muscular (`ma`) e oscilação de linha de base (`bw`).

---

## ⚙️ Fluxo de Execução

### 1. Pré-requisitos
Certifique-se de ter instalado o ambiente Python:
```bash
pip install torch torchvision numpy scipy matplotlib scikit-learn wfdb hls4ml
```

### 2. Treinamento Base e Poda
Navegue até a pasta de código:
```bash
cd cnn_fibrilacao_ventricular/codigo
```

1. Poda estruturada de filtros da rede base:
```bash
python podar_cnn_fv.py
```

2. Fine-tuning com Focal Loss e Data Augmentation para recuperação da acurácia:
```bash
python treinar_cnn_fv.py --epochs 45 --lr 1e-4
```

### 3. Geração do Golden Model e Vetores de Hardware
1. Exportar o modelo TorchScript para verificação em SystemVerilog (DPI-C):
```bash
python export_model.py
```

2. Gerar os vetores de teste quantizados (Ponto Fixo Q10 em inteiros de 16 bits):
```bash
python exporta_mitbih.py
```

### 4. Síntese de Alto Nível (HLS4ML / Vitis HLS)
Gera o IP Core em C++ e sintetiza para a FPGA target (`xc7z020clg400-1`):
```bash
python conversao_hls4ml.py
```

Configuração de precisão no HLS:
- **Global:** `ap_fixed<16,6>`
- **Classificador Linear:** `ap_fixed<18,8>` com `ReuseFactor = 57`
- **Camadas Convolucionais:** Reúso ajustado (`Conv1: 11`, `Conv2: 42`, `Conv3: 60`) para balanceamento de DSPs e LUTs.

---

## 📊 Especificações de Hardware

- **Plataforma Alvo:** Xilinx Zynq-7000 SoC (`xc7z020clg400-1` / PYNQ-Z2)
- **Tamanho da Janela de Inferência:** 1000 amostras (4 segundos a 250 Hz)
- **Tipo de E/S:** Streaming (`io_stream` / AXI4-Stream)
- **Quantização dos Estímulos:** Inteiro de 16 bits com sinal (intervalo [-32768, 32767]) via escala de ponto fixo Q10 (fator de escala = 1024.0).
