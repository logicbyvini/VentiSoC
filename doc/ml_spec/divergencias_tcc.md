# Divergências entre o texto do TCC e o que os dados sustentam

- **Arquivo auditado (somente leitura):** `TCC_DIR/lopes_sistema_fpga_analise_ecg_desfibrilacao.tex`, 1704 linhas, sha256 prefixo `09a1670b3f132158db42` (completo em `rastreabilidade.md`). Data de modificação: 2026-10-04; o PDF ao lado é de 2026-07-14, portanto anterior ao `.tex`.
- **Escopo:** trechos que citam métricas, protocolos ou conclusões contrariados ou não sustentados pela auditoria.
- **O que este documento faz:** aponta, não propõe texto novo para o TCC.
- **Legenda:**
  - **C** = contrariado por evidência;
  - **NR** = não rastreável (nenhum arquivo do repositório contém o valor);
  - **I** = inconsistência interna do TCC;
  - **R** = citação do artigo de referência diferente do PDF.

## 0. Contexto necessário para ler a tabela

**O resultado publicado no TCC vem do script do Apêndice A (linhas 1187–1590), não do código atual do repositório.**

| Item | Apêndice A do TCC | `ml/vf/target_hw/src/model.py` (repo) |
|---|---|---|
| `--num-samples` | 150 000 | 35 000 |
| Registros MITDB de treino | 100,101,103,105,109,111,112,113,117,118,119,121 | 100,101,105,111,112,113,117,121,122,123,230 |
| Filtro | passa-faixa 1–40 Hz, ordem 4, `filtfilt` | passa-faixa 0,5–25 Hz, ordem 4, `filtfilt` |
| Reamostragem | `resample_poly` | interpolação linear |
| Normalização | z-score | (x−mediana)/IQR + 5·tanh |
| Perda | CE ponderada + label smoothing 0,05 | Focal (γ=2) |
| Dropout | 0,10 | 0,40 |
| Paciência do early stopping | 3 | 10 |
| Métricas publicadas | Acc 89,90 / Se FV 91,34 (TCC) | Acc 0,8765 / Se FV 0,9864 (`results/performance_metrics_3classes.csv`) |

Existe uma terceira versão no repositório: `hw/vf/frontend/ref_model/train_cnn_vf.py`, que era `treinar_cnn_fv.py` antes do commit 829c73a. Ela é próxima do Apêndice A (filtro 1–40 Hz, CE + label smoothing, paciência 3), mas usa `--num-samples` 35 000, dropout 0,25 e MITDB de treino 100,101,105,111,112. Com 35 000 amostras, o teste teria 4 × 55 = 220 janelas FV, e não as 808 da matriz do TCC. **Esse script não gerou o resultado publicado.**

As figuras de curvas do TCC (`TCC_DIR/figuras/acuracia_treinamento_validacao_*.png`, `loss_treinamento_valBASEidacao.png`) **não são idênticas** (sha256 diferente) a nenhum PNG de `ml/vf/target_hw/results/`.

Nenhum arquivo do repositório contém os números do TCC. Mesmo assim, a configuração do Apêndice A foi reconstruída a partir das anotações PhysioNet (`scripts/audit_tcc_labels.py` → `dados/tcc_label_audit.csv`), e **as contagens de janelas batem exatamente com a matriz de confusão do TCC**:
- FV: 4 registros × 202 = 808;
- Normal: 4 × 165 = 660;
- Ruído: 165.

O resultado da auditoria de rótulos nessa reconstrução:
- **Janelas "FV" do teste:** só **213 de 808 (26,4 %)** estão inteiramente dentro de FV anotada (`[`…`]` no CUDB). 18 são parciais e **577 (71,4 %) estão fora da FV**.
- **Janelas "FV" do treino:** 977 de 3232 (30,2 %) dentro de FV anotada.
- **Janelas "Normal" do teste (MITDB):** 649 de 660 (98,3 %) dentro de ritmo `(N`, 11 parciais, 0 fora.

O rótulo é atribuído ao registro CUDB inteiro (Apêndice A, `load_multiple_patients(..., "cudb", ..., 1, ...)`). Segundo a documentação PhysioNet do CUDB, a FV começa em média 5:47 ± 2:01 após o início do registro, e as anotações "are in no sense definitive".

## 1. Tabela de divergências

| # | Linha(s) | Tipo | O que o TCC diz hoje | O que os dados sustentam | Evidência |
|---|---|---|---|---|---|
| 1 | 167 (Resumo) | C, NR | "acurácia global de 89,90 %, sensibilidade de 91,34 % na detecção de FV e especificidade de 85,76 %" | (a) Em 71,4 % das janelas "FV" do teste não há FV anotada, então 91,34 % não mede sensibilidade de FV. (b) O teste também foi usado para early stopping, LR e escolha da época (linha 1534). (c) O valor 85,76 é o recall da classe Normal (566/660), não especificidade. (d) Os números não existem em nenhum arquivo do repo. | `dados/tcc_label_audit.csv`; TCC l. 1534, 1561 |
| 2 | 167 (Resumo) | NR | HLS: "fator de reúso igual a 176", "DSP48E … 51 %", "latência … 2,836 ms", "BRAM … 168 %" | O único relatório HLS do repo (`ml/vf/target_hw/hls/myproject_prj/solution1/syn/report/myproject_csynth.rpt`) tem outra configuração: RF 11/42/60/57, BRAM 170 (60 %), DSP 57 (25 %), FF 85 855 (80 %), LUT 42 073 (79 %), latência 0,274 ms, **timing estimado de 7,966 ns para meta de 5 ns** e entrada de 1000 amostras. Não há relatório para RF = 1 nem RF = 176. | `.rpt` citado |
| 3 | 227 | R (menor) | Phukan et al.: "sensibilidade de 100 % e acurácia de 99,98 %", "latência de 1,94 ms", "corrente de pico de 78,26 mA" | Se 100 % e Acc 99,98 % **conferem** com a Seção III-H (p. 10). O resumo e a conclusão trazem outro conjunto (Sp 99,98 %, Acc 99,99 %). **1,94 ms** não aparece no texto extraído; o artigo relata média de 1,93 ms, com faixa de 1,90–1,98 ms (Seção III-C, p. 6). **78,26 mA** é a "input current at stress" no NSRDB, incluindo a corrente ociosa de 63,1 mA; não é corrente de pico (Seção III-C, p. 6). | `ref/ml_models/vf/*.pdf` |
| 4 | 242 | C | Objetivo: "alcançar métricas de acurácia próximas às reportadas por Phukan et al." | As métricas VT/VF do artigo vêm de uma divisão 80:20 por segmento (Seção III-A, p. 5), com 20 % de sobreposição nas janelas VT/VF (Seção II-B, p. 3). Os próprios autores escrevem, nas limitações (Seção IV, p. 10): "Although patient-level isolation was not strictly enforced during testing, it was not followed during training". Os testes em NSRDB/AFDB (p. 6) têm só segmentos não-VT/VF e ruidosos. Comparar com esses números mistura protocolos. Na replicação local, a divisão aleatória dá Acc 1,00 e a divisão por paciente 0,92, ambas com rótulos defeituosos (item 1). Revalidado com rótulo corrigido (item 16 do cap. 7): acurácia 0,906 no strict e 0,993 no leakage. A inflação do recall VT/VF passa de +0,24 para +0,07, com IC 95 % de −0,11 a +0,22: não se distingue de zero (n = 25–42). | `ml/vf/baseline_leakage/results/metrics_report_leakage.txt`; `ml/vf/baseline/results/metrics_report_paper.txt` |
| 5 | 771, 773 | C | "presença de anotações clínicas precisas correspondentes aos episódios de FV"; "realizou-se o mapeamento das anotações em três classes" | O código (Apêndice A e repo) **não lê anotações**: o rótulo é a base de origem do registro. A PhysioNet descreve as anotações do CUDB como "in no sense definitive", com início da FV "approximate". | Apêndice A, `load_multiple_patients`; doc. PhysioNet/CUDB |
| 6 | 771 | C | Bases "em alinhamento à metodologia de Phukan et al." (mitdb, nstdb, cudb) | O artigo usa VFDB, CUVTDB e ADB, e cria a classe ruidosa **somando** ruído (gaussiano e `ma`) a segmentos não-VT/VF (Seção II-B, p. 3). O TCC usa registros de ruído puro do NSTDB (`bw`, `em`, `ma`) como classe ruído e não usa a VFDB. | PDF p. 3; Apêndice A, l. 1445–1462 |
| 7 | 783, 785 vs. 1214–1238 | I | Texto: passa-alta Butterworth de **2ª ordem, 1 Hz**, fase zero; normalização por **subtração da média e divisão pelo pico** | Apêndice A: **passa-faixa de ordem 4, 1–40 Hz**, `filtfilt`; normalização **z-score**. No repo atual: 0,5–25 Hz e mediana/IQR + tanh. | TCC l. 1214–1238 |
| 8 | 783, 1258, 1658 | C (em relação ao HW do repo) | Janelas de 5 s = **1250 amostras**; HLS do Apêndice B com `input_shape = (1, 1, 1250)` | O fluxo do próprio TCC é coerente em 1250 (treino e Apêndice B). A divergência é com o hardware que existe no repo: o IP HLS (`input_t` 1000), o TorchScript (`export_model.py`, 1000) e o RTL (`cnn_top.sv`, `AvgPool(40)` = 1000/5/5) usam **1000 amostras**. O modelo descrito no TCC não é o que o RTL/IP do repo processa. | `ml/vf/target_hw/hls/firmware/defines.h`; `hw/vf/frontend/rtl/cnn_top.sv` |
| 9 | 833, 855, 1308, 1634 | I | Texto e Listagem 1: `AvgPool1d(kernel_size=50)` | O script de treino do Apêndice A usa `AdaptiveAvgPool1d(1)` (l. 1308). O de HLS usa `AvgPool1d(50)` (l. 1634). O RTL usa 40. | TCC l. 1308, 1634 |
| 10 | 872, 927, 975 | C | Early stopping e ReduceLROnPlateau sobre a "perda de validação"; "filtrada a melhor época"; "maximizar o desempenho em dados não vistos" | O conjunto de "validação" é o **teste**: `evaluate(model, test_loader, …)` na linha 1534, e o relatório final usa o mesmo `test_loader` (l. 1561). O script imprime "Validacao: len(x_test)" (l. 1504). A época foi escolhida olhando o teste, então as métricas da Tabela de desempenho são otimistas por construção. | TCC l. 1504, 1534, 1561 |
| 11 | 917–918 | NR | Poda estruturada "da primeira e última camadas"; "redução real do consumo"; "sem comprometer a acurácia" | Não há no repo métricas do modelo antes da poda, nem relatório HLS antes/depois. O script do repo (`prune_cnn_vf.py`) poda as **três** camadas convolucionais (retém 40 %: 16/32/48 → 6/12/19). Nada no repo sustenta "sem comprometer a acurácia". | `ml/vf/target_hw/src/prune_cnn_vf.py` |
| 12 | 931 | C | Legenda: "Os resultados refletem a capacidade de predição do modelo sobre o conjunto de testes" | O teste não é independente da seleção (item 10), e 71,4 % das janelas positivas não são FV (item 1). | — |
| 13 | 940 | C | "Especificidade -- Ritmo Normal: 85,76" | 566/660 = 0,8576 é o **recall da classe Normal**. Com a própria matriz do TCC (l. 956–958), a especificidade da FV, (janelas não-FV não preditas FV)/(janelas não-FV), é 1 − (70 + 0)/(660 + 165) = 755/825 = **91,5 %**. | matriz do TCC, l. 956–958 |
| 14 | 945–962 | C | Matriz de confusão: "FV (Fibrilação)" com 808 janelas reais | Dessas 808 janelas, 213 estão dentro de FV anotada (item 1). | `dados/tcc_label_audit.csv` |
| 15 | 968, 975, 982 | C, NR | Curvas de "validação": overfitting a partir da época 4; "Early Stopping visando dados não vistos" | As curvas de "validação" são do teste (item 10). Os PNG do TCC não são idênticos (sha256) aos de `ml/vf/target_hw/results/`, e nenhum log do repo os gera. | sha256 em `rastreabilidade.md` |
| 16 | 987–1017 | NR, C | Tabela DSE: RF = 1 vs. RF = 176, ciclos 30 249 / 250 749, BRAM 472 (168 %) | Sem relatório no repo (item 2). RF = 176 é justificado como "número de amostras do vetor de entrada", o que não corresponde a 1250 nem a 1000. | — |
| 17 | 1024 | C | Conclusão repete 89,90 / 91,34 / 85,76 | Itens 1, 10 e 13. | — |
| 18 | 1024 | C (causalidade) | "Label Smoothing e AdamW mostraram-se essenciais … para mitigar o overfitting" | Não há ablação nem execução sem essas técnicas no repo. O impacto não foi isolado. | — |
| 19 | 1026 | NR | Conclusão: RF = 1 → 0,210 ms e 1392 % DSP; RF = 176 → 51 % DSP e 2,836 ms | Item 2. | — |
| 20 | 1099 (`\bibitem`, bibliografia em 1072–1182) e `referencias.bib` l. 50–55 | R | `phukan2025noise`: "Naba Phukan et al.", "…Arrhythmia Monitoring", *IEEE Transactions on Biomedical Engineering*, 2025 | PDF: Nabasmita Phukan, M. Sabarimalai Manikandan, Ram Bilas Pachori, "…Arrhythmia Monitoring **Devices**", *IEEE Transactions on Instrumentation and Measurement*, v. 74, art. 4512311, 2025, DOI 10.1109/TIM.2025.3585206. | `pdfinfo` do PDF |
| 21 | todo o texto | Omissão de escopo | O TCC trata só de FV. O estudo de caso de **FA** (AFDB, modelo de 921 parâmetros, INT8/ASIC, v18) e o artigo AFibri-Net (Phukan et al., 2023) não aparecem. | A proposta (comparar artigos × implementações para FA e FV) não está refletida no TCC atual. | `ml/af/target_hw/` |
| 22 | 1597–1704 (Apêndice B) | C | Conversão HLS do modelo de entrada 1250, RF = 176 global, `build(csim=False, synth=True, export=True)` | O repo tem outra versão (`convert_hls4ml.py`: entrada 1000, RF por camada 11/42/60/57). Sem csim nas duas, não há medida de concordância ponto-fixo × PyTorch. | `ml/vf/target_hw/src/convert_hls4ml.py` |

## 2. Itens sem divergência encontrada
- Arquitetura convolucional 16/32/48 com kernels 11/7/5, MaxPool(5), sem bias, BN e ReLU (l. 827–857): confere com o código.
- Precisões `ap_fixed<16,6>` e `ap_fixed<18,8>`, `io_stream`, Strategy Resource, parte xc7z020clg400-1 (l. 913): conferem com `convert_hls4ml.py` e `hls4ml_config.yml`.

## 3. Ressalvas desta auditoria
- A reconstrução do Apêndice A assume que o texto do apêndice é o script que gerou os números publicados. A coincidência exata das contagens (808/660/165) é forte evidência, mas não prova: não há log da execução.
- A conversão dos índices MITDB para 250 Hz arredonda para baixo. Isso pode deslocar uma janela de fronteira, mas não altera as contagens totais.

## 4. Impacto na hipótese e nos objetivos (TCC_MAIN l. 242, 246–257) — diagnóstico

| Trecho | Status | Por quê |
|---|---|---|
| l. 242: "alcançar métricas de acurácia próximas às reportadas por Phukan et al." | **Precisa ser reformulado** | O número de referência (Acc ≈ 99,98–99,99 %) vem de divisão por segmento, que os próprios autores reconhecem (Seção IV, p. 10). Ele não é alcançável nem comparável sob divisão por paciente. A replicação local mede exatamente essa inflação (baseline_leakage × baseline). Com rótulos de FV inválidos (§0) ela não estava medida com rigor. Foi medida de novo com rótulo corrigido (item 16): na acurácia não muda (+0,086 → +0,087); no recall VT/VF, o teste é pequeno demais para distingui-la de zero. |
| l. 248 (objetivo geral): desenvolver, validar e avaliar CNNs ultraleves para sinais fisiológicos, estudo de caso FV, com altos índices de acurácia e estimativas de área, potência e latência | **Válido no escopo; incompleto no conteúdo** | O enunciado é genérico ("sinais fisiológicos") e comporta FA e FV. Mas o texto só tem FV, e o resultado de FV publicado não se sustenta (itens 1, 10). "Altos índices de acurácia" não tem critério nem protocolo definido. |
| l. 253 (específico 1): CNN ultraleve com mínima complexidade "sem o comprometimento da capacidade preditiva" | **Válido; não verificado** | A redução de complexidade existe (FV: poda 16/32/48 → 6/12/19; FA: 921 parâmetros). A segunda parte não foi medida: não há métricas antes e depois da poda (item 11), e as métricas de FV usam rótulo inválido. |
| l. 254 (específico 2): métricas de acurácia, sensibilidade e especificidade em bases PhysioNet antes do hardware | **Válido; resultados atuais não atendem** | O objetivo continua correto, mas os números de FV disponíveis vêm de rótulo inválido (26,4 % de FV real no teste) e de seleção no teste. Atender exige um resultado como o do target_hw_v2 (protocolo pré-registrado). Para FA, há resultado válido (v18, teste independente, ver capítulos de FA). |
| l. 255 (específico 3): síntese com relatórios de timing, potência e área "garantindo o alinhamento" com wearables | **Válido; parcialmente atendido** | FV: só existe estimativa do csynth (sem potência; timing estimado de 7,966 ns contra meta de 5 ns; entrada de 1000 amostras, diferente do modelo do TCC). Não há Vitis/Vivado na máquina atual. FA: há fluxo RTL-to-GDSII completo (área, potência, STA) em `doc/hw_docs/backend_af`, mas com os pesos do v17 (hash `772D2AC1`), não do v18 (§5). |
| Introdução (l. 222–244) e capa: acelerador para FV na PYNQ-Z2 | **Reformular o escopo, se a FA entrar** | A proposta atual (comparar artigos × implementações para FA e FV, até o modelo de hardware) inclui um segundo caso (FA, alvo ASIC INT8) que não aparece nos objetivos. |

## 5. Divergências entre documentos (ml_spec × doc/hw_docs)

Documentos de referência (somente leitura):
- `doc/hw_docs/spec_af/af_spec.tex` (Rev. 1.3, 2026-11-18);
- `doc/hw_docs/backend_af/af_backend.tex` + `results.tex` (gerado em 2026-11-18);
- `doc/hw_docs/vplan_af/af_vplan.tex` (Rev. 2.0, 2026-11-16).

### 5.1 Versão de pesos assumida por cada artefato

| Artefato | Tag | Hash `AFIB_PARAM_HASH32` | τ | Origem |
|---|---|---|---|---|
| `af_spec.tex`: macro `\versiontag` | v17_TapeOutCandidate_SAM_CleanDSP_60HzASIC | — | — | l. 29 |
| `af_spec.tex`: tabela de métricas e texto | (números do **v17b**) | — | +0,2697 | l. 216–233 |
| `af_backend.tex` / `results.tex` | v17_TapeOutCandidate_SAM_CleanDSP_60HzASIC | **772D2AC1** | (+0,2405 segundo o README raiz) | `results.tex` l. 2; `af_backend.tex` l. 167 |
| `hw/af/frontend/rtl/afib_params.svh` em HEAD (commit 829c73a) | v17_TapeOutCandidate_SAM_CleanDSP_60HzASIC | 772D2AC1 | +0,2405 | `git show HEAD:…` |
| `hw/af/frontend/rtl/afib_params.svh` na árvore de trabalho (alterado por outra sessão) | v17b_TapeOutCandidate | 942D22C3 | +0,2697 | arquivo atual |
| `ml/af/target_hw/src/afib_params.svh` (atual) | v17b_TapeOutCandidate | 942D22C3 | +0,2697 | arquivo atual |
| `ml/af/target_hw/staging/v18/afib_params.svh` | v18_DualLead_ApplesToApples | **4EBF3FF6** | +0,1495 | arquivo + `evidencias/export_v18.log` |
| `af_vplan.tex` | não fixa versão (hash "TBD", l. 120) | — | — | l. 120, 450 |
| ml_spec (este documento) | **v18** como modelo final de FA | 4EBF3FF6 | +0,1495 | decisão do autor |

- **Os checkpoints v17 e v17b são arquivos diferentes** (sha256 `f000f513…` × `198b0efc…`).
- Não existe `metrics/` para o v17. As métricas citadas como "v17" no README e no spec (G-Mean 88,43 etc.) estão em `metrics/v17b_TapeOutCandidate/medical_metrics.txt`.
- O τ do RTL em HEAD (+0,2405) difere do τ dessas métricas (+0,2697), como o README já registra.
- **Achado de 2026-11-21 (reexport em `doc/ml_spec/analises/v17_reexport/`):** o checkpoint `weights/v17_.../afib_golden_model.pth` (f000f513…, mesmo blob do commit 53afa85) regenera o `afib_params.svh` do HEAD **byte a byte** (772D2AC1, τ +0,2405). Esse checkpoint tem G-Mean de teste **69,43 % FP32 / 69,37 % INT8** (Se 56,26 / Sp 85,67 / AUC 82,85 FP32), e não os 88,43 % registrados como "v17" em 2026-11-17 (RCA README, docstring de `train.py`, `af_spec.tex`), que o v17b reproduz com matriz de confusão idêntica. **Os parâmetros do back-end (772D2AC1) são de um modelo com G-Mean ≈ 69 %, não do modelo das métricas citadas no spec.** O relato do autor ("back-end feito com os pesos do v17 exportados antes da sobrescrita") é contrariado pelos arquivos. Os pesos do v17 exportados antes da sobrescrita existem no git (`53afa85:ml/af/target_hw/weights/quantized_weights/afib_params.svh`, sha256 5babbed2…, τ +0,2697), têm corpo idêntico ao v17b (942D22C3) e estavam no RTL às 2026-11-17T00:38Z; às 04:04Z o RTL já tinha 772D2AC1. A sobrescrita ocorreu, portanto, antes de 2026-11-17T04:04Z; quem regenerou os parâmetros e a origem de f000f513… não foram determinados.
- **Não foi possível confirmar que o back-end usou os pesos do v17b, como suposto. O que está registrado é o hash `772D2AC1` (v17), diferente do v17b (`942D22C3`).** Confirmado pelo autor (2026-11-21): não há outra fonte. A tabela de custo do capítulo 7 anota "pesos v17, hash 772D2AC1". **Decisão do projeto: convergir spec, RTL de tape-out, verificação e back-end para o v18; os números de back-end atuais são da iteração v17 e serão substituídos.**

### 5.2 Números e termos

| # | Item | ml_spec / código ML | hw_docs | Observação |
|---|---|---|---|---|
| D1 | Métricas FP32 de referência | v18: G-Mean 89,07, Se 93,16, Sp 85,17, AUC 95,64 (τ = +0,1495) | spec: v17b, 88,43 / 95,94 / 81,50 / 97,08 (τ = +0,2697) | O spec precisa de nova tabela se o v18 for o modelo final. |
| D2 | Métricas INT8 bit-true | v18: G-Mean 89,00, Se 93,08, Sp 85,10, AUC 95,66, concordância 99,53 % (`evidencias/export_v18.log`) | spec: coluna INT8 vazia ("To be filled") | — |
| D3 | Shifts por camada | v18: 7 / 7 / 6, GAP 6 | v17b (`src/afib_params.svh`): 8 / 7 / 5, GAP 6 | Os shifts são parâmetros: o RTL que os recebe é o mesmo. |
| D4 | Época dourada | v18: 61 | spec, legenda da Fig. de curvas: "Epoch 60 selected" (v17/v17b) | — |
| D5 | Ciclos por janela (**RESOLVIDO em 2026-11-21: spec → 2/2/2**) | spec rev. 1.3, Tab. Cycle Budget: 239 925 (`sched_model.py`, `valid_in` contínuo); fim de janela 1549. **Spec rev. 1.4: 240 920 / 2544** | backend `\resWinCycles`: 240 922; fim de janela no GLS 2567 | **Causa (`sw/af_v18/reports/divergencia_latencia.md`):** o RTL faz flush **2/2/2** (`FLUSH_CYCLES = PAD`, `afib_pkg.sv` l. 85) e o spec rev. 1.3 pedia **2/0/1** (§6.4, F9); os pushes extras custam 995 ciclos (240 920 = 239 925 + 995). **Decisão do autor (opção B, 2026-11-21):** spec → 2/2/2 (rev. 1.4, commit `c54bdd7`; `sched_model.py` parametrizado, `c4aa79d`); RTL inalterado; 2/0/1 (−995 ciclos, 0,41 %) vira otimização futura. **Resíduos explicados:** (i) GLS 240 922 = 240 920 + 2, convenção de contagem do GLS (`tb_gls.sv`: `t0` no negedge; não verificado em detalhe); (ii) fim de janela: o burst medido no núcleo (2575) = 31 (processamento da amostra 1500: 7 SHIFT_IN + 24 da posição Conv1) + 2544 (definição do spec: após a última amostra), e o GLS (2567) = 2575 − 8 (`t_last` é tomado depois do envio do último byte, 8 ciclos); reproduzido por `scripts/cycles_reconcile.py` (spec_total 240 920, eow 2544, busy da última amostra 31). A nota do spec §11.3 (polling do host) foi corrigida. **Lacuna de cobertura do vPlan permanece:** nenhum item compara ciclos por janela com o spec; a SVA F17 usa `MAX_EOW_CYC` (5517, limite de pior caso que inclui o *busy* da amostra e o flush 2/2/2), mais frouxo que 2544. |
| D6 | Tecnologia-alvo | docstrings de `train.py`/`model.py`/`export_weights.py`: "TSMC 65nm LP" | backend: Nangate45 genérico, 10 MHz ("indicative of a 45 nm generic process") | Os capítulos de ML dirão "alvo TSMC 65 nm LP (spec); fluxo físico fechado em Nangate45 (backend)". |
| D7 | Contagem de MAC | 921 parâmetros; MACs = 216 256 por janela (spec rev. 1.4, Tab. workload: executado pelo RTL com flush 2/2/2 = tensores PyTorch); o schedule mínimo 2/0/1 executaria 215 296 (otimização futura) | spec Tab. workload | Até a rev. 1.3 o spec dava 215 296 (executado) e 216 256 (tensores); a rev. 1.4 unifica em 216 256. |
| D8 | Nome do modelo/módulo | `AFib_ASIC` (PyTorch) | `afib_target_top` (RTL) | Usar os dois, cada um no seu contexto. |
| D9 | Sinais da interface | — | `data_in`, `valid_in`, `busy`, `pred_out`, `valid_out`, `clk`, `rst_n` | ml_spec usa esses nomes (em `\texttt{}`; a macro `\sig` do spec não existe no preâmbulo do TCC). |
| D10 | Notação de quantização | `export_weights.py`: `scale_x`, `w_fold`, `b_fold`, `SHIFT`, `b_fc` | spec: $\mathit{scale}_x$, $W_{fold}$, $b_{fold}$, $B_l$, $\mathit{SHIFT}_l$, $B_{FC}$, $W_{FC}$, $g[c]$, $z$, $\tau$ | ml_spec adota a notação do spec. |
| D11 | Orçamento de ciclos no vPlan | — | vPlan l. 178–179: 216 256 MAC (tensores completos) e *busy* de pior caso de 828 + overhead; spec rev. 1.3: 215 296 MAC executados e 855; **spec rev. 1.4: 216 256 MAC (igual ao vPlan) e 855** | O vPlan (Rev. 2.0, 2026-11-16) é anterior ao spec (rev. 1.3 em 2026-11-18, rev. 1.4 em 2026-11-21). Com a rev. 1.4 a diferença de MAC desaparece; resta o *busy* de pior caso (828 + overhead × 855). |

**Pendências de hardware para a convergência ao v18 (2026-11-21):** (i) rebaselinar o vPlan contra o spec Rev. 1.4 (D11); (ii) acrescentar ao vPlan um item de latência por janela contra o spec: **240 920 ciclos por janela e fim de janela 2544** (D5), com o ponto de medição definido; (iii) ~~decidir a correção do flush~~ **resolvido (2026-11-21): spec → 2/2/2** (D5); (iv) refazer spec, RTL de tape-out, regressão e back-end com o v18 (§5.1). Detalhes em `lacunas.md`.
