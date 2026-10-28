# Detecção de Fibrilação Ventricular em ECG em Tempo Real com CNN 1D Podada em FPGA

![Status](https://img.shields.io/badge/Status-Em%20Desenvolvimento-yellow)
![PyTorch](https://img.shields.io/badge/PyTorch-2.x-EE4C2C?logo=pytorch&logoColor=white)
![Vitis HLS](https://img.shields.io/badge/Xilinx-Vitis%20HLS-004B87)
![Target](https://img.shields.io/badge/Target-Zynq--7000%20(xc7z020)-blue)
![SystemVerilog](https://img.shields.io/badge/Hardware-SystemVerilog-brightgreen)

Trabalho de conclusão de curso de bacharelado em engenharia eletrônica pela universidade de Brasília(UnB) focado no projeto, poda estrutural, quantização e síntese em hardware de uma rede neural convolucional unidimensional (1D CNN) sensível a ruído e dedicada à detecção de fibrilação ventricular (FV) a partir de sinais de eletrocardiograma (ECG).

---

## Visão Geral do Projeto

A Fibrilação Ventricular é uma emergência médica com alta taxa de mortalidade onde a rapidez e precisão no diagnóstico salvam vidas. Dispositivos implantáveis ou monitores de beira de leito exigem:
1. **Baixa Latência** e processamento determinístico em tempo real.
2. **Alta Eficiência Energética e de Área** (otimizada em relação ao consumo de potência e de recursos lógicos).
3. **Robustez a Ruídos Clínicos** (adequada para aplicações de cenários reais, devendo considerar a oscilação de linha de base e ruído de rede elétrica).

### Destaques da Solução:
- **Classificação Tripla :** Classe 0 (Normal), Classe 1 (Fibrilação Ventricular) e Classe 2 (Ruídos/Artefatos), evitando falsos disparos e consequentemente, evitando as sequelas que esses poderiam causar.
- **Modelo do Estado da Arte Replicado:** O presente projeto tentou replicar o modelo implementado no artigo do estado da arte a cerca do tema (Naba Phukan et al), que realizou a implementação da arquitetura variando a configuração dos hiperparâmetros, levantando as métricas de desempenho e apresentando a configuração de melhor desempenho (5 camadas convolucionais e filtros utilizados durante a convolução de dimensão 3x1), conforme a tabela II do artigo.
- **Modelo de Referência:** Na conclusão do artigo, o autor assume que as métricas atingidas pelo modelo ocorreram mediante ao vazamento de dados, que ocorre durante a mistura entre os dados de treinamento e os dados de teste, o que em um cenário de aplicação real poderia produzir resultados imprecisos. Em razão disso, o presente projeto propôs a implementação do mesmo modelo do estado da arte da arte replicado, com a diferença que os dados de treino foram separados dos dados de teste. Esse mesmo modelo foi utilizado como modelo de referência para a implementação da arquitetura de rede neural para a detecção de fibrilação ventricular desse presente projeto.
- **Modelo em Software:** Tomando como base o modelo de referência, o presente projeto visou implementar a versão exclusivamente software de variações arquiteturais para a rede neural de detecção de fibrilação ventricualr e sensível ao ruído. O objetivo principal desse modelo foi de conseguir obter métricas qualitativamente melhores em relação à solução disponível no estado da arte. A partir desse modelo, foi realizado o dimensionamento do poder computacional necessário para a implementação desse mesmo modelo.
- **Modelo em Hardware:** Visando obter uma solução possível de ser implementada no mundo real, o presente projeto visou realizar a implementação de um modelo otimizado e adaptado para a otimização de área ocupada, consumo de potência e recursos lógicos. A poda estruturada por magnitude foi aplicada nesse modelo visando reduzir o número de filtros das camadas convolucionais, o que consequentemente também reduziu o consumo de recursos lógicos por parte desses dispositivos durante o projeto do acelerador de hardware.
- **Co-projeto HW/SW do SoC(System on Chip) de Baixo Custo:** Com o intuito de tornar o custo do projeto acessível aos consumidores finais, em termos de viabilidade de solução, o presente projeto do acelerador de hardware desenvolvido foi integrado ao soft IP core neorv32, um processador RISC-V de código aberto. Essa integração ocorreu mediante o protocolo de barramento AXI4-stream, implementado parcialmente em conformidade com a especificação AMBA ARM AXI-Stream. O co-projeto foi realizado a partir do particionamento das tarefas, sendo elas, as de pré-processamento e estágios de processamento da rede neural. Enquanto as primeiras etapas foram desempenhadas pelo firmware desenvolvido em C bare-metal(sem sistema operacional), as demais foram destinadas exclusivamente ao acelerador de hardware.

---

## Topologia da Rede e Poda

| Camada | Configuração Original | Configuração Podada | Kernel / Stride | Ativação / Pooling |
| :--- | :---: | :---: | :---: | :---: |
| **Entrada** | 1 x 1000 | 1 x 1000 | - | - |
| **Conv1D_1 + BN** | 16 filtros | **6 filtros** | k=11, p=5 | ReLU + MaxPool(5) |
| **Conv1D_2 + BN** | 32 filtros | **12 filtros** | k=7, p=3 | ReLU + MaxPool(5) |
| **Conv1D_3 + BN** | 48 filtros | **19 filtros** | k=5, p=2 | ReLU + AvgPool(40) |
| **Classificador** | Linear(48, 3) | **Linear(19, 3)** | - | Softmax / Logits |

---

## Estrutura do Repositório

```text
.
.
├── modelo_proposto/                     # Modelo completo (Software + Hardware)
│   ├── codigo/
│   │   ├── exporta_mitbih.py            # Gera os estímulos para o hardware
│   │   ├── treinar_cnn_fv.py            # Baixa PhysioNet, fatia e treina
│   │   ├── podar_cnn_fv.py              # Poda L1
│   │   ├── export_model.py              # TorchScript / Golden Model DPI-C
│   │   └── conversao_hls4ml.py          # Conversão HLS
│   ├── rtl/
│   │   └── weights_pkg.sv               # Pacote SystemVerilog com os pesos
│   ├── dados_teste/
│   │   ├── ecg_mega_dataset.txt         # Estímulos de verificação (Q10)
│   │   └── ecg_real_data.txt            # Estímulos de teste real
│   ├── modelos/
│   │   ├── cnn_fv_pytorch_melhor_3classes.pt
│   │   ├── cnn_fv_podada_30.pt
│   │   ├── cnn_fv_pytorch_melhor_3classes_PODADA.pt
│   │   └── cnn_fv_golden.pt
│   └── resultados/
│       ├── acuracia_treinamento_validacao_3classes.png
│       └── metricas_desempenho_3classes.csv
│
├── modelo_referencia/                   # Modelo da Literatura (Apenas Software)
│   ├── codigo/
│   │   └── treinar_baseline.py          # Pipeline PyTorch do artigo
│   ├── modelos/
│   │   └── cnn_baseline.pt              # Pesos da replicação
│   └── resultados/
│       ├── metricas_baseline.csv
│       └── matriz_confusao_baseline.png
│
├── comparacao/                          # Scripts para consolidar os resultados do TCC
│   └── compara_modelos.py               # Lê os resultados de ambos e cospe tabelas/curvas
│
├── .gitignore
└── README.md
```

---

## Bases de Dados Utilizadas (PhysioNet)

1. **MIT-BIH Arrhythmia Database (`mitdb`):** Sinais de ritmo sinusal normal e arritmias de base.
2. **Creighton University Ventricular Tachyarrhythmia Database (`cudb`):** Episódios reais de taquicardia e fibrilação ventricular.
3. **MIT-BIH Noise Stress Test Database (`nstdb`):** Ruído de movimento de eletrodo (`em`), ruído muscular (`ma`) e oscilação de linha de base (`bw`).

---

## Fluxo de Execução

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

## Especificações de Hardware

- **Plataforma Alvo:** Xilinx Zynq-7000 SoC (`xc7z020clg400-1` / PYNQ-Z2)
- **Tamanho da Janela de Inferência:** 1000 amostras (4 segundos a 250 Hz)
- **Tipo de E/S:** Streaming (`io_stream` / AXI4-Stream)
- **Quantização dos Estímulos:** Inteiro de 16 bits com sinal (intervalo [-32768, 32767]) via escala de ponto fixo Q10 (fator de escala = 1024.0).
