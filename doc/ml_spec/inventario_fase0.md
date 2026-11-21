# Fase 0 — Inventário (somente leitura, 2026-11-21)

Caminhos relativos à raiz do repositório. Nenhum arquivo fora de `doc/ml_spec/` foi alterado.
Observação: `ml/af/target_hw/src/` está sendo modificado por outra sessão (git status `M`);
o estado lido é o do momento da leitura. O export v18 completo está em `ml/af/target_hw/staging/v18/`.

## 1. Tabela-resumo dos 4 modelos

| Item | VF_LEAK (`ml/vf/baseline_leakage`) | VF_BASE (`ml/vf/baseline`) | VF_HW (`ml/vf/target_hw`) | AF_HW (`ml/af/target_hw`), v18 |
|---|---|---|---|---|
| Script | `src/model_replicated.py --mode leakage` (Keras) | `src/train.py` (Keras) | `src/model.py` (PyTorch) + `prune_cnn_vf.py` + `convert_hls4ml.py` | `src/train.py`, `dsp_pipeline.py`, `model.py`, `export_weights.py` |
| Bases | mitdb (Normal: 100,101,105,106,108), cudb (VT/VF: cu01,02,05,06), nstdb (Ruído: bw, ma), via `pn_dir` (streaming) | idem | mitdb (15 reg.), cudb (12 reg.), nstdb (bw, em, ma) | MIT-BIH AFDB, 23 registros com `.dat` |
| Classes | 3: VT/VF=0, Normal=1, Ruído=2 | idem | 3: Normal=0, FV=1, Ruído=2 | 2: Normal=0, FA=1 |
| Rótulo | **por registro inteiro** (cudb→VT/VF, mitdb→Normal), sem ler anotações | idem | idem | por janela, a partir das anotações de ritmo `(AFIB`/`(N`; só janelas 100 % puras |
| Fs / reamostragem | filtro assume 250 Hz para todas; **sem reamostragem** (artigo: Alg. 1 passo 3 reamostra para 250 Hz) | idem | reamostragem linear para 250 Hz | 250 Hz → 60 Hz (`scipy.signal.resample`, FFT) |
| Filtragem | Butterworth PA ordem 4, 1 Hz, `filtfilt` (sinal inteiro) | idem | Butterworth PB ordem 4, 0,5–25 Hz, `filtfilt` | PA ordem 4 0,5 Hz + PB ordem 4 28 Hz, `filtfilt`, por janela |
| Normalização | por janela: −média, ÷ max\|x\| | idem | por janela: (x−mediana)/IQR, depois 5·tanh(x/5) | z-score por janela |
| Janela / passo | 1250 amostras; VT/VF passo 1000 (sobreposição 20 %), demais 1250 | treino VT/VF passo 1000; teste passo 1250 | 1250; treino passo 312, teste passo 625 | 25 s = 1500 amostras a 60 Hz, sem sobreposição; ≤800 jan./classe/paciente (teste ≤1000) |
| Rejeição | janela com max\|x\|<1e-6 ou NaN | idem | IQR<1e-4 ou NaN | NaN, std<1e-5, janelas com transição de ritmo |
| Augmentation | — | — | ganho, deslocamento circular ±30, ruído, deriva senoidal (p=0,3), espículas (p=0,2), tanh | 30 % âncoras limpas; costura C1 + time-warp ±6 % + RSA; fator de crista; equalizador FFT 3 bandas; respiração; EMG; deriva; ganho; inversão de polaridade (p=0,5); [v18] reamostragem de FC 0,75–1,4× (p=0,5) |
| Divisão | **aleatória por janela**, `train_test_split` 80/20 estratificado, seed 42 | por paciente (3/2 Normal, 2/2 VT/VF, bw/ma) | por paciente (11/4, 8/4, bw+em/ma) | por paciente: 15 treino / 3 validação (04015, 04043, 04126) / 5 teste (04048, 04746, 05121, 06995, 08219) |
| Validação separada | não (teste passado como `validation_data`; épocas fixas = 32, sem seleção) | não (idem, sem seleção) | **não: teste usado para early stopping, ReduceLROnPlateau e escolha do checkpoint** | sim (3 pacientes); teste só para relatório |
| Arquitetura | 5×[Conv1D k3 + LeakyReLU + MaxPool3] 8/16/32/64/128 → Dense 32/16/8 → Softmax 3 | idem | Conv(1→6,k11)+BN+ReLU+MaxPool5; Conv(6→12,k7)+BN+ReLU+MaxPool5; Conv(12→19,k5)+BN+ReLU+GAP; Dropout 0,4; Linear(19→3) | Conv(1→4,k5)+BN+ReLU+MaxPool3; (4→8); (8→16); GAP; Dropout 0,22; Linear(16→1); 921 parâmetros |
| Perda / otimizador | SCCE, Adam 1e-3, batch 32, pesos de classe balanceados | idem | Focal (γ=2), AdamW 1e-4 wd 1e-3, sampler ponderado inverso à classe | KL limitado + barreira de logit (\|z\|>4), label smoothing 0,05; Friendly-SAM ρ=0,035 + AdamW; EMA; recalibração exata de BN; amostragem por (paciente, classe) n^−0,5 |
| Parada / seleção | 32 épocas fixas | 32 épocas fixas | val_loss (do teste), paciência 10 | escore val = 0,7·G-Mean suave + 0,3·AUC, paciência 20, até 65 épocas; limiar τ calibrado na validação |
| Métricas salvas | `results/metrics_report_leakage.txt` (P/R/F1 por classe, 829 jan.) | `results/metrics_report_paper.txt` (1762 jan.) | `results/performance_metrics_3classes.csv` (5 números) | `metrics/<tag>/medical_metrics.txt`, `training_history.json` (só v18, v18b) |
| Hardware | — | — | hls4ml→Vitis HLS 2023.2, xc7z020clg400-1, só csynth+export | ASIC TSMC 65 nm (spec), INT8 PTQ, MAC 8×8→21 bits |
| Parâmetros / MACs | não registrados (comentário no código diz "~699k"; artigo diz 699 427 — alegações, não medidas) | idem | não registrados (calculáveis) | 921 parâmetros; 215 296 MAC por janela como executado no ASIC, 216 256 com tensores completos do PyTorch (af_spec.tex, Tab. workload) (rev. 1.3; 216 256 na rev. 1.4) |

## 2. Métricas encontradas (com origem)

### VF (teste)
| Métrica | VF_LEAK | VF_BASE | Fonte |
|---|---|---|---|
| Acurácia | 1.00 | 0.92 | metrics_report_*.txt |
| Recall VT/VF | 0.98 | 0.70 | idem |
| Precisão VT/VF | 0.99 | 0.88 | idem |
| F1 VT/VF | 0.99 | 0.78 | idem |
| Recall Normal | 1.00 | 0.92 | idem |
| Recall Ruído | 1.00 | 1.00 | idem |
| F1 macro | 0.99 | 0.88 | idem |
| Suporte (jan.) | 829 (101/520/208) | 1762 (202/1040/520) | idem |

Relatórios só com 2 casas decimais (sklearn); matrizes de confusão só em PNG.

VF_HW (`results/performance_metrics_3classes.csv`): acurácia 0,8765; sensibilidade FV 0,9864; precisão FV 0,8346;
"especificidade_Normal" 0,6892 (é o **recall da classe Normal**, não especificidade); F1 macro 0,8789.
Medido no conjunto que também selecionou o modelo.

HLS (`hls/myproject_prj/solution1/syn/report/myproject_csynth.rpt`): alvo 5,00 ns, **estimado 7,966 ns**
(não fecha timing na estimativa), latência 34 326–34 349 ciclos (0,273–0,274 ms), intervalo 19 192–34 342,
BRAM 170 (60 %), DSP 57 (25 %), FF 85 855 (80 %), LUT 42 073 (79 %). `ap_fixed<16,6>` global,
classificador `ap_fixed<18,8>`, Strategy Resource, io_stream, ReuseFactor 11/42/60/57.

### AF (teste = 6638 janelas a partir de v06; limiar calibrado na validação)
| Versão | G-Mean | Se | Sp | AUC | Acc | Fonte |
|---|---|---|---|---|---|---|
| v17b | 88.43 | 95.94 | 81.50 | 97.08 | 87.29 | metrics/v17b_TapeOutCandidate/medical_metrics.txt |
| v18b | 86.21 | 90.94 | 81.73 | 93.47 | 85.42 | metrics/v18b_DualLead_FlipBalance/medical_metrics.txt |
| v18 | 89.07 | 93.16 | 85.17 | 95.64 | 88.37 | metrics/v18_DualLead_ApplesToApples/medical_metrics.txt |

**Atenção — dois limiares no mesmo `medical_metrics.txt` (v18/v18b):** o cabeçalho (G-Mean, Se, Sp, Acc,
matriz) e as tabelas por paciente usam o limiar calibrado τ; o bloco "Golden epoch … Split" usa z≥0 no logit
bruto (ex.: acurácia de teste v18 = 88,37 no cabeçalho, 87,98 no bloco z≥0). Todo número no texto deve dizer
qual limiar usa.

Protocolo idêntico (EMA, eval, ECG1 limpo, z≥0), só v18/v18b têm em arquivo:
loss treino/val v18 0,1219/0,2836, v18b 0,1112/0,4738; AUC val 97,30 / 96,26; escore de seleção máx.
90,32 (v18, época 61) / 86,36 (v18b, época 65). Por paciente: 04043 Sp 66,00 (v18) vs 14,38 (v18b);
06995 Sp 34,58 vs 14,97.

v17b no mesmo protocolo (loss 0,059/1,739, AUC val 78,9 %, 04043 Sp 0,1 %): **só na docstring de
`train.py`** e na memória do projeto, sem arquivo de métricas/log. INT8 v18 (G-Mean 89,00): só na docstring.

v03–v16: só `medical_metrics.txt` (sem AUC até v15, sem G-Mean até v13); conjuntos de teste diferentes
(6464 em v03; 9064 em v04–v05; 6638 a partir de v06). Tabela consolidada já existe em
`doc/ml_docs/af_training_rca/README.md`.

## 3. Linha do tempo encontrada

| Marco | Evidência | Observação |
|---|---|---|
| v1 → v02_inter | AF-ML-RCA-001 | wd 1e-6→1e-3, dropout; sem métricas de v1/v02 em texto (v02 só PNG) |
| v02 → v03 | AF-ML-RCA-002 | filtros 8/16/32 → 4/8/16 (921 parâmetros), motivação: área |
| v03 → v04 | AF-ML-RCA-003 | pacientes faltando, desbalanceamento; v04 Se 100 / Sp 0 |
| v05 … v16 | só nomes das pastas + medical_metrics.txt | **código dessas versões não preservado**; o que mudou é inferido apenas pelo nome da tag |
| v17 / v17b | weights/v17_*, v17b_*; métricas só de v17b | README chama de "v17" o mesmo resultado de v17b; diferença v17×v17b não documentada |
| v18, v18b (2026-11-20) | train_v18.log, train_v18b.log, training_history.json, memória do projeto | v18 = taxa ON (p=0,5); v18b = taxa OFF (default atual do código). Mesma seed 42 |
| Varredura multi-seed (4 seeds) | apenas texto na docstring e na memória | **sem log/arquivo** |
| VF_LEAK / VF_BASE | git 829c73a, 53afa85 (2026-11-17) | um treino cada, sem log |
| VF_HW | csynth em 2026-08-29 | modelo não podado sem script de treino versionado e sem métricas |

Datas de arquivo em `metrics/v03…v16` (todas 2026-11-15, 01:49–05:25) não servem como datas de treino.

## 4. Achados de método (para o texto)

1. **VF_LEAK — fontes de vazamento no código** (`model_replicated.py`, ramo `else` de `main`):
   (a) `train_test_split` aleatório sobre janelas de todos os pacientes → mesmo paciente em treino e teste;
   (b) janelas VT/VF com passo 1000 e tamanho 1250 → 250 amostras idênticas entre janelas vizinhas, que podem
   cair uma no treino e outra no teste; (c) classe Ruído = 2 registros de ruído puro, divididos ao acaso.
   Artigo: Phukan et al. 2025, Seção III-A (p. 5 do PDF, artigo 4512311): "datasets (80:20 split)… 20% of the
   total dataset is kept separately… Test dataset 1 contains 191828 ECG segments" — divisão sobre segmentos
   já janelados (com sobreposição de 20 % para VT/VF, Seção II-B, p. 3), sem menção a separação por paciente.
   Escopo da crítica: o artigo também testa em NSRDB e AFDB ("untrained datasets", Seção III-B, p. 6), mas
   esses conjuntos só têm segmentos não-VT/VF e ruidosos (500 + 3000), ou seja, medem falso alarme e não
   sensibilidade VT/VF. O "test dataset 2" (p. 6) é "a subset of the untrained dataset" tirado das mesmas
   VFDB/CUVTDB/ADB, sem indicação de pacientes disjuntos. Afirmação defensável: **a sensibilidade VT/VF
   relatada vem de divisão por segmento**; não "o artigo inteiro tem vazamento".
2. **Desvios da replicação em relação ao artigo** (valem para LEAK e BASE): sem reamostragem de mitdb/nstdb
   (360 Hz segundo o próprio artigo) → janelas de 1250 amostras têm duração diferente por classe
   (atalho possível); classe Ruído do artigo é ECG + ruído somado, na replicação é ruído puro do nstdb;
   rótulo por registro inteiro.
3. **VF_BASE vs VF_LEAK não diferem só na divisão**: o passo das janelas VT/VF no teste também muda
   (1000 vs 1250) e os pacientes de teste são outros. A inflação medida é "divisão + sobreposição".
4. **VF_HW seleciona no teste** (early stopping, LR scheduler e checkpoint pela `val_loss` calculada no
   `test_loader`). Métricas relatadas são otimistas por construção.
5. **VF_HW janela 1250 no treino, 1000 no HLS/RTL** (README, Known Divergences); métricas não refletem a IP gerada.
   Não há csim/cosim, nem comparação ponto-flutuante × ponto-fixo salva; HLS sem Vivado synth/impl.
6. **Impacto da poda não isolado**: não há métricas do modelo 16/32/48 original. Nome `cnn_fv_podada_30.pt`
   com retenção de 40 %.
7. **AF seleção v18 × v18b**: conforme a instrução do autor, a regra fixada antes dos resultados indicava
   v18b (taxa OFF, default do código, decisão baseada em varredura de 4 seeds cujos números não estão em
   arquivo — só pode ser citada como decisão registrada, sem números); v18 foi escolhido depois, olhando
   curvas e teste → declarar como seleção informada pelo teste. Fato adicional rastreável
   (`training_history.json`): na seed 42, o escore de validação máximo é 90,32 (v18) vs 86,36 (v18b).
   Mencionar ou não: decisão do autor.
5b. **Procedência do HLS quebrada**: `hls4ml_config.yml` tem `OutputDir` de outro projeto
   (`ml_projects/cnn_fibrilacao_ventricular/...`) e existem dois `*_PODADA.pt` com o mesmo nome e conteúdos
   diferentes (README). Não é possível confirmar que a IP sintetizada vem do checkpoint que deu 0,8765.
8. **AF INT8**: `export_weights.py` imprime as métricas INT8 e a concordância FP32×INT8 mas não grava;
   só existe "INT8 89.00" na docstring. Parâmetros v18 exportados: `staging/v18/afib_params.svh`
   (hash 4EBF3FF6, τ=+0,1495, shifts 7/7/6/6, scale_x 0,05280653). `src/afib_params.svh` atual ainda é v17b.
9. **AF validação pequena e dominada por 04043**: 298 FA de 2698 janelas; 04015 tem 6 janelas FA.

## 5. Lacunas (resumo — versão detalhada em `lacunas.md` na Fase 2)
- Varredura de 4 seeds (v18/v18b): sem arquivo.
- v17b no protocolo apples-to-apples: sem arquivo (só docstring).
- Métricas INT8 e concordância FP32×INT8 (v17b e v18): sem arquivo.
- Código de v02–v17: não preservado; efeito de cada técnica v05–v16 não isolável (testes mudaram até v06; uma
  mudança por versão não é garantida).
- v02: só PNGs; v1: nada.
- VF: sem logs de treino; curvas `accuracy_curve.png`/`loss_curve.png`/`confusion_matrix.png` de VF_BASE não são
  geradas pelo script atual (procedência incerta); VF_LEAK sem curvas.
- VF_HW: sem métricas do modelo não podado, sem matriz de confusão salva, sem csim/cosim, sem relatório Vivado.
- Contagem de parâmetros/MACs dos modelos VF: não registrada (calculável a partir do código).
- HLS: procedência do checkpoint usado na síntese não confirmável (OutputDir de outro projeto; dois `*_PODADA.pt`).
- `af_spec.tex` ainda traz métricas de v17b ("Epoch 60").

## 6. Sumário proposto
1. Bases de dados e protocolo experimental (por que dividir por paciente; validação × teste em cada caso)
2. Pré-processamento de ECG (comum e específico; tabela comparativa dos 4 pipelines)
3. Estudo de caso FV
   3.1 Replicação do artigo com vazamento (VF_LEAK), incluindo desvios da replicação em relação ao artigo
   3.2 Correção (VF_BASE) e inflação métrica por métrica (divisão + sobreposição; não só divisão)
   3.3 Modelo para hardware (VF_HW): poda, hls4ml, recursos/latência estimados; sem validação separada
       (seleção no teste), janela 1250×1000, sem csim/cosim, procedência do IP
4. Estudo de caso FA (AF_HW)
   4.1 Arquitetura e restrições de hardware (921 parâmetros, partição host/ASIC)
   4.2 Processo iterativo
       4.2.1 v1→v04, documentado por RCAs
       4.2.2 v05–v16: só nome da tag e métricas de teste; sem afirmações causais
       4.2.3 v17b→v18/v18b: curvas comparáveis, 04043, atalho de FC, escolha do modelo
   4.3 Resultados finais: validação × teste, por paciente (v17b, v18b, v18 lado a lado)
   4.4 Quantização INT8 e equivalência bit-exata (métricas INT8 sem arquivo — pendente)
5. Comparação FA × FV (custo, métricas, adequação a hardware)
6. Limitações e ameaças à validade
