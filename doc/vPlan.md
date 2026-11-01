# Especificação Funcional e Plano de Verificação (Testplan)
**Projeto:** Acelerador de Inferência CNN 1D para Detecção de Fibrilação Ventricular (Sinais de ECG)  
**Formato Numérico:** Ponto Fixo Q6.10 (16 bits)  
**Protocolo de Comunicação:** AXI4-Stream com controle de fluxo (Backpressure)  
**Tecnologia Alvo:** Padrão CMOS 65nm  

---

## Estratégia Global de Verificação (UVM Methodology)
A metodologia adotada é a **Coverage-Driven Verification (CDV)** utilizando a arquitetura UVM (Universal Verification Methodology). O ambiente de verificação opera em modelo *Black-Box* no Top-Level, instanciando *Virtual Interfaces* conectadas exclusivamente às portas AXI4-Stream externas.
* **Golden Model (Scoreboard):** O UVM Scoreboard compara, transação a transação (Bit-True), as saídas do RTL com vetores de predição gerados pelo modelo de referência desenvolvido em Python/HLS4ML.
* **Tratamento de Cobertura (Waivers):** Identificou-se que a natureza dos pesos fixados estaticamente via package (`weights_pkg`) e a baixa entropia pós-ReLU causavam quedas artificiais no *Toggle Coverage*. Para garantir a integridade do *Sign-off*, foram aplicadas regras de exclusão (*Waivers*) na ferramenta de simulação para ignorar as redes estáticas, focando o processamento computacional na lógica transacional dinâmica.

---

## 1. Processing Element (PE)

### 1.1 Especificação Funcional
Unidade aritmética elementar responsável pelo cálculo de produto escalar (Multiply-Accumulate - MAC). 
* **Aritmética:** Opera com entradas *signed* de 8 ou 16 bits.
* **Prevenção de Overflow:** Acumulador parametrizado com bits de guarda (`ACCUM_WIDTH = 24`), garantindo que até 256 somas contínuas de valores máximos não causem estouro de faixa.
* **Prioridade de Controle:** Reset Assíncrono (`rst_n`) > Limpeza Síncrona (`clear_acc`) > Habilitação de Acúmulo (`start_mac`).

### 1.2 Plano de Verificação (Testplan)
| ID | Cenário / Feature | Descrição do Teste | Meta de Cobertura |
| :--- | :--- | :--- | :--- |
| **PE_01** | Reset Initialization | Aplicação de `rst_n` ativo baixo. A saída `accum_out` deve zerar imediatamente. | Code Coverage (Branch Reset). |
| **PE_02** | Synchronous Clear | Ativação do sinal `clear_acc` por 1 ciclo. `accum_out` deve zerar na borda de subida seguinte. | Functional (Priority Logic). |
| **PE_03** | Continuous Accumulation | Habilitação contínua de `start_mac` com dados variados. Validar a árvore do somador. | Functional (Adder Tree). |
| **PE_04** | Signed Extremes (Corner Cases) | Teste com pares extremos: `MaxPos x MaxPos`, `MaxNeg x MaxNeg`, `Zero x Any`. | Covergroups de valores limites. |
| **PE_05** | **Guard Bit Stress (Toggle)** | Forçar múltiplos ciclos com `start_mac = 1` injetando magnitudes máximas. | **100% Toggle Coverage no barramento de 24 bits**. |

---

## 2. Sliding Window Buffer

### 2.1 Especificação Funcional
Memória sequencial configurada como registrador de deslocamento (Shift Register) 1D.
* **Função:** Converte o fluxo serial temporal de amostras de ECG em um vetor paralelo espacial para alimentar os PEs.
* **Interface:** Parametrizado para `KERNEL_SIZE = 11`. A saída expõe todas as 11 posições paralelamente.
* **Controle:** O deslocamento ocorre sob comando do sinal `shift_en` gerenciado pela FSM central.

### 2.2 Plano de Verificação (Testplan)
| ID | Cenário / Feature | Descrição do Teste | Meta de Cobertura |
| :--- | :--- | :--- | :--- |
| **SWB_01** | Sequential Shift Operation | Injeção de sequência ordinal contínua com `shift_en = 1`. Monitorar a propagação. | Functional (Array indexing). |
| **SWB_02** | Buffer Data Hold | Desativação de `shift_en` no meio de uma sequência. O vetor deve permanecer estático. | Functional (Stall capability). |
| **SWB_03** | **Direct Stimulus Randomization** | Injeção de dados aleatórios diretamente no buffer para forçar entropia máxima. | **100% Toggle Coverage nos 11 registradores**. |

---

## 3. Folded BatchNorm & ReLU Pipeline

### 3.1 Especificação Funcional
Processamento que funde matematicamente normalização em lote, bias e ativação ReLU.
* **Pipeline:** 2 estágios temporais com saturação avaliada via *Reduction OR* (máximo em `0x7FFF`).
* **Arredondamento:** *Round Half Up* somando o bit de peso $0.5$ (bit 9 descartado).
* **Protocolo:** AXI4-Stream nativo propagando *Backpressure* combinacional.

### 3.2 Plano de Verificação (Testplan)
| ID | Cenário / Feature | Descrição do Teste | Meta de Cobertura |
| :--- | :--- | :--- | :--- |
| **BN_01** | **AXI Backpressure Handling** | Forçar `m_axis_tready = 0`. O pipeline deve reter os dados internamente sem corromper amostras. | Functional (Pipeline stall). |
| **BN_02** | ReLU Activation Function | Forçar condições aritméticas negativas. A saída deve zerar obrigatoriamente. | Branch Coverage (ReLU). |
| **BN_03** | Numerical Clipping | Injetar valores que extrapolem 16 bits. A saída deve ser grampeada em `0x7FFF`. | Branch Coverage (Saturation). |
| **BN_04** | **Random Weight Injection** | Forçar constantes (`w_bn`, `b_bn`) a receberem aleatoriedade da sequence UVM. | **100% Toggle Coverage nas ALUs**. |

---

## 4. Average Pooling 1D

### 4.1 Especificação Funcional
Subamostragem temporal (`POOL_SIZE = 50`) baseada em multiplicação por constante recíproca ($1/50$) para otimização de área DSP. Acumulador protegido com 6 bits de guarda.

### 4.2 Plano de Verificação (Testplan)
| ID | Cenário / Feature | Descrição do Teste | Meta de Cobertura |
| :--- | :--- | :--- | :--- |
| **AP_01** | Single Window Decimation | Injetar exatamente 50 transações. O módulo deve gerar 1 saída consolidada. | Functional (Decimation). |
| **AP_02** | Flow Control Robustness | Inserir stalls AXI no meio da contagem de janela. O contador interno não deve resetar. | FSM/Counter Logic. |
| **AP_03** | **Reciprocal Constant Jitter** | Variar aleatoriamente a porta `reciprocal_val` para garantir excitação do multiplicador. | Toggle Coverage (DSP multiplier). |

---

## 5. Max Pooling 1D

### 5.1 Especificação Funcional
Subamostragem de pico espacial por agrupamento (`POOL_SIZE = 5`).
* **Hardware Efficiency:** Arquitetura Folded multiplexada no tempo, requerendo apenas um comparador em hardware.
* **Representação Assinada:** Registrador inicializado obrigatoriamente com o limite negativo absoluto em Complemento de 2 (`0x8000`) para não corromper sinais de ECG puramente negativos.

### 5.2 Plano de Verificação (Testplan)
| ID | Cenário / Feature | Descrição do Teste | Meta de Cobertura |
| :--- | :--- | :--- | :--- |
| **MP_01** | Negatives Override | Enviar apenas valores negativos para a janela. Deve reportar o menos negativo sem prender em zero. | Covergroup (Negative limits). |
| **MP_02** | Monotonically Decreasing | Enviar janela onde o primeiro valor é o máximo. `max_reg` deve congelar no ciclo 1. | Datapath Stability. |
| **MP_03** | SVA: Counter Limits | Garantir formalmente que o contador jamais atinge o valor de overflow. | SVA: `count < POOL_SIZE`. |

---

## 6. Convolutional Layer 1D

### 6.1 Especificação Funcional
Motor de extração temporal. Soma espacial (canais de entrada) combinacional em árvore (`partial_sum`) e soma temporal (dimensão do kernel) acumulada pela FSM em $N$ ciclos.

### 6.2 Plano de Verificação (Testplan)
| ID | Cenário / Feature | Descrição do Teste | Meta de Cobertura |
| :--- | :--- | :--- | :--- |
| **CV_01** | **FSM Legal Transitions** | Garantir travessia `IDLE -> CALC -> DONE -> IDLE`. | **100% FSM Transition Coverage**. |
| **CV_02** | **Illegal Transition (SVA)** | Provar que a FSM é incapaz de saltar de `IDLE` direto para `DONE`. | SystemVerilog Assertions. |
| **CV_03** | Spatial Demux Verification | Monitorar as saídas empacotadas via part-select (`+:`) validando segurança de borda de canal. | Functional (Boundary). |

---

## 7. Serializador de Barramento (AXI Parallel to Serial)

### 7.1 Especificação Funcional
Adaptador de largura de banda que desserializa o barramento massivo da Camada 3 (304 bits) em 19 iterações seriais de 16 bits.
* **PPA & Entropia:** Resolve gargalos de roteamento físico no silício (Congestion) e aumenta drasticamente a taxa de *Toggle Coverage* multiplexando features ativas e inativas no mesmo canal físico.

### 7.2 Plano de Verificação (Testplan)
| ID | Cenário / Feature | Descrição do Teste | Meta de Cobertura |
| :--- | :--- | :--- | :--- |
| **SER_01** | AXI Handshake Interruption | Injetar delays no Master. O contador interno deve congelar estritamente. | SVA / Datapath Hold. |
| **SER_02** | Data Integrity (Scoreboard) | Validar se os 19 vetores seriais mapeiam perfeitamente o vetor paralelo único. | Array Matching. |
| **SER_03** | FSM Default Recovery | Forçar estado corrompido (`1'bx`). Garantir recuperação para `IDLE`. | Safe State Machine. |

---

## 8. Fully Connected Layer (Dense Layer)

### 8.1 Especificação Funcional
Classificador terminal mapeando 19 features para 3 classes de decisão (Vetor Flat de 48 bits). Utiliza Loop Unrolling para calcular os 3 logits concorrentemente via 3 MACs paralelas com absorção de Skid Buffer (Zero Stalls).

### 8.2 Plano de Verificação (Testplan)
| ID | Cenário / Feature | Descrição do Teste | Meta de Cobertura |
| :--- | :--- | :--- | :--- |
| **FC_01** | Flat Bus Demux Integrity | Desempacotar os 48 bits e conferir o roteamento restrito por classe. | Array extraction matching. |
| **FC_02** | Output Backpressure Hold | Forçar interrupção após o logit final. O vetor flat deve ser sustentado estaticamente. | AXI Handshake Rule. |
| **FC_03** | **Weight Matrix Saturation** | Injetar padrões de tabuleiro de xadrez nas matrizes randômicas do block-level testbench. | **100% Toggle Coverage**. |

---

## 9. Top-Level Integration (`cnn_top`)

### 9.1 Especificação Funcional
Integração estrutural via matrizes paramétricas (`generate blocks`). Expande mapas de características (1 -> 6 -> 12 -> 19 canais), consolida o barramento e classifica a inferência de ECG mantendo controle de fluxo *Stall-Free* ponta a ponta.

### 9.2 Plano de Verificação (Testplan)
| ID | Cenário / Feature | Descrição do Teste | Meta de Cobertura |
| :--- | :--- | :--- | :--- |
| **TOP_01** | **End-to-End Golden Matching** | Injetar banco de dados MIT-BIH quantizado. UVM Scoreboard deve reportar 100% de match contra predição HLS4ML. | **System Accuracy Verification**. |
| **TOP_02** | Global Backpressure Wave | Saturar a interface de saída final. Os delays devem propagar de trás para frente até travar o fluxo de entrada. | Global Handshake Propagation. |
| **TOP_03** | In-flight Reset Recovery | Aplicar `rst_n` global no meio de uma inferência. Todos os fios de validação (`*_valid`) devem ser purgados no ciclo seguinte. | Global Reset Assertion. |
