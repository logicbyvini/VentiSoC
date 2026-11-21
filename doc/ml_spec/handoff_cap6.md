> **Documento histórico.** Flush resolvido em 2/2/2 (spec rev. 1.4); números de ciclos e MAC aqui refletem a rev. 1.3.

# Handoff — capítulo 6 (INT8), preparado em 2026-11-21 (sessão f7b9e944)

## 1. Estado

**Capítulos 1–5 concluídos.** O capítulo 5 inclui a revisão do autor de 2026-11-21. O `main_ml.tex` inclui os capítulos 01–05 e compila com `latexmk -pdf` sem *overfull*. As únicas referências indefinidas são `ml:chap:fa_int8` (cap. 6) e `ml:chap:fv_auditoria` (cap. 8), ainda não escritos.

O que mudou nesta sessão (todas as escritas foram conferidas com grep):

**`lacunas.md`**
- Latência: item "CAUSA IDENTIFICADA" (flush 2/2/2 × 2/0/1, +995 ciclos).
- Varredura de sementes:
  - horário de lançamento do v18b (20:29:30Z, l. 925);
  - item "regra multi-semente sem registro escrito anterior ao teste", com a decisão do autor (o critério é a divergência entre as curvas; a regra fica só como histórico);
  - desvio padrão populacional 0,78 × amostral 0,89.
- "v17b apples-to-apples" marcado RESOLVIDO.
- Seção "v17 × v17b × back-end", com a atualização do handoff_cap5 §1.3: export original `5babbed2…` e limite superior da sobrescrita (≤ 2026-11-17T04:04Z).
- Atalho de FC (associação, `.qrs` automático); convenção 0-based; nota do back-end (69,43/69,37).
- A sessão do FPGA marcou o item do commit como RESOLVIDO (`e12525a3…`). Está consistente com o resto e não foi duplicado.

**`divergencias_tcc.md`**
- §5.2 D5: causa do flush e decisão RTL × spec pendente; item (iii) do parágrafo de pendências.
- §5.1: achado do reexport do v17 (772D2AC1 vem de `f000f513…`, G-Mean ≈ 69 %), mais o export original `5babbed2…` e o limite da sobrescrita.

**`rastreabilidade.md`**
- Convenção 0-based no cabeçalho.
- MANIFEST com 11 entradas novas: reexports, scripts, dados e `evidencias/v17_original_afib_params_53afa85.svh`.
- Novas seções:
  - "Capítulo 5";
  - "Pendência de hardware — latência";
  - "Capítulo 5 — revisão de 2026-11-21 (acréscimos)";
  - "Capítulo 1 — nota sobre linhas de transcript (2026-11-21)". Esse título foi renomeado na l. 272 para não colidir com o "Capítulo 1 — revisão de 2026-11-21 (acréscimos)" da l. 135.
- A linha da "regra fixada antes" foi substituída pelo critério do autor.
- A sessão do FPGA acrescentou as l. 166–167 (commit `e12525a`, SHA-256 do `train.py` no commit). Estão consistentes.

**`sumario.md`:** item 5.4 reescrito com o critério da divergência entre curvas, o teste já consultado e a regra só como histórico.

**Outros:**
- `capitulos/01_protocolo.tex`: nota das linhas de transcript contadas a partir de zero (§ Convenções de rastreabilidade).
- `capitulos/05_fa_iteracoes.tex`: novo.
- `main_ml.tex`: inclui o cap. 5.
- `evidencias/v17_original_afib_params_53afa85.svh`: cópia de `git show 53afa85:ml/af/target_hw/weights/quantized_weights/afib_params.svh`.
- `handoff_cap5.md`.
- Novos `scripts/`, `dados/` e `analises/` (ver MANIFEST).

**Pendentes, a registrar ao escrever o cap. 6:**
- **INT8 do v17b/v17:** a lacuna "não registradas" agora tem medida. v17b dá INT8 89,13 / 95,83 / 82,91 / 97,08; v17 (back-end) dá 69,37 / 56,53 / 85,12 / 82,78, ambos com concordância de 98,96 % (`analises/v17b_reexport/export_v17b.log`, `analises/v17_reexport/export_v17.log`). Atualizar `lacunas.md`.
- **Item 6.3 do `sumario.md`** ("pendente até existir export_v18.log"): o log existe. Atualizar.
- **`sw/af_v18/reports/README_reports.md`:** o sha256 hoje é `0b35f5cda787…`, e a rastreabilidade (Cap. 3, ajustes) registra `af4f52b6…`. O arquivo foi reescrito pela sessão do FPGA. Reconferir as linhas citadas.

## 2. Levantamento já feito para o cap. 6 (fatos conferidos)

| Fonte | Caminho | O que contém |
|---|---|---|
| Export v18 | `doc/ml_spec/evidencias/export_v18.log` (= `sw/af_v18/reports/local_logs/phase1_export_weights_v18.log`, salvo o prefixo de caminho) | τ +0,1495 (prob. 0,5373); clip ±6,7064 (P99,95 de \|X_train\|); scale_x 0,052807; SHIFT 7/7/6 (GAP 6); acumulador observado / pior caso: CONV1 [−21982, 25915] / [−37585, 37640] (17/21 bits), CONV2 [−48901, 21022] / [−77898, 50070] (18), CONV3 [−7634, 6399] / [−65409, 67871] (18), FC pior caso [−66301, 108099]; B_FC −1991; hash 4EBF3FF6; 6638 logits PyTorch × NumPy idênticos; FP32 89,07/93,16/85,17/86,52/95,64; INT8 89,00/93,08/85,10/86,43/95,66; concordância 99,53 % |
| Código do export | `ml/af/target_hw/src/export_weights.py` | `fold_conv_bn` (l. 186); `compute_adversarial_acc_bounds` (217); `quantize_conv_layer_bit_true` (244): escala de pesos com até 10 tentativas ×1,15 e margem de 4096; busca de SHIFT em [centro−2, centro+3], e não em [0,15] como diz o spec; escolha por MSE pós-ReLU; half-LSB no bias; `simulate_asic_bit_true` (344); P99,95 e 2048 janelas de calibração com semente 42 (l. 502–507); correção de bias por média (Nagel) e −τ em B_FC (l. 528–550); assert do pior caso da FC. FP32 é avaliado em `best_th` e INT8 em z ≥ 0 (l. 591–592) |
| Spec | `doc/hw_docs/spec_af/af_spec.tex` | §Quantization Scheme l. 244–257; Numeric Formats l. 422–439; Bias Preload / 21-bit l. 461–471 (prova; sem lógica de saturação); Requantization l. 473–479; MaxPool / descarte l. 481–485 (Pool2 descarta 2, Pool3 descarta 1); GAP+FC l. 487–493; Parameter Package l. 495–520 (836 pesos, 29 biases, 7297 bits); Equivalence Evidence l. 895–912 (`sched_model.py`, flush 2/0/1, 78/78 janelas, parâmetros **aleatórios**, máx. \|acc\| 537 826); Golden Vector Requirements l. 914+ |
| Staging v18 | `ml/af/target_hw/staging/v18/tb_vectors/manifest.json` (sha256 `0e21c328…`), `staging/v18/afib_params.svh` (`798fb318…`) | 48 janelas (32 balanceadas + 16 de fronteira; nas de fronteira: 6 VN, 4 VP, 4 FP, 2 FN); shifts [7, 7, 6, 6]; `consumed_conv_positions` [1500, 498, 165]; `pool_lengths` [500, 166, 55]; arquivos CP: `in.hex` (CP0), `cp1_conv1` … `cp6_pool3`, `cp7_gap_sum` (UINT13), `cp7_gap_int8` (>>6), `cp8_logit` (INT21), `cp9_pred` |
| Placar UVM | `sw/af_v18/reports/local_logs/phase2_uvm_afib_golden_ecg_seed1.log` (sha256 `bb5eefcb…`), l. 35–53 | 48/48 janelas; CP0 72 000; CP1 288 000; CP2 96 000; CP3 191 232; CP4 63 744; CP5 126 720; CP6 42 240; CP7 768; CP8 48; CP9 48, todos com 0 erros; **"discarded conv outs: 1536 (SPEC-18, not compared)"**; busy máx. por amostra 855 (limite 855); fim de janela 2575 (limite 5535) |
| Regressão | `…/phase2_uvm_regress_stdout.log` (`34522004…`) | 57/57 PASS (19 testes × 3 sementes) na cópia `hw/af_soc_v18` com pesos v18 |
| Janelas do firmware | `…/phase5b_uvm_afib_golden_ecg_firmware32.log` (`a9ef9a6c…`; hash RTL = M2 = 4ebf3ff6, l. 23; 32/32, l. 108–119); `…/phase5b_axis_tb_firmware32_seed11.log` (TB AXIS PASS) | |
| Resumo FPGA | `sw/af_v18/reports/README_reports.md` (`0b35f5cd…`) | Tabela "Validado localmente"; RTL_TAPEOUT intacto (1542 arquivos) |

**Fatos derivados (conferidos):**
- **Os vetores comparam só as posições consumidas**, [1500, 498, 165], o que é compatível com o flush 2/0/1 do spec.
- **O RTL (flush 2/2/2) produz saídas extras que não são comparadas:** 1536 = 48 × (8 × 2 + 16 × 1), ou seja, Conv2 nas posições 498–499 e Conv3 na 165. Isso liga o cap. 6 ao D5.
- **Conferência das contagens:** CP1 = 48 × 4 × 1500 = 288 000; CP3 = 48 × 8 × 498 = 191 232; CP5 = 48 × 16 × 165; CP6 = 48 × 16 × 55.
- **Os 6638/6638 são equivalência software × software** (PyTorch bit-true × NumPy). A equivalência com o RTL cobre 48 + 32 janelas, não as 6638.
- **O RTL testado com v18 é a cópia `hw/af_soc_v18`.** O RTL de tape-out (`hw/af/frontend`) e o back-end continuam com 772D2AC1, que vem do checkpoint do v17 com G-Mean INT8 de 69,37.

**Remissões:**
- **Cap. 2** (`ml:sec:afibri_vs_target`, `ml:tab:afibri_metricas`, `ml:tab:fa_prevalencia`) já cobre protocolo, prevalência e G-Mean contra o artigo, e promete a comparação "artigo relata × obtido" no cap. 6. O cap. 6 só remete ao cap. 2 e acrescenta a coluna INT8 e o tamanho do modelo: 836 pesos INT8 + 29 biases INT21 = 7297 bits, contra 0,74–3,14 MB do artigo. LTAF fica como "pendente (teste externo)".
- **Cap. 3** descreve a cadeia de modelos de referência:
  - l. 42: `afib_golden.py`, NumPy bit-exato, CP0–CP9;
  - l. 46: `selftest_afib_golden.py`, 4 implementações;
  - l. 80: o export aborta se PyTorch × NumPy divergirem;
  - l. 173: a cadeia checkpoint → INT8 → RTL "verificável e bit-exata", que remete ao cap. 6.
- `afib_ref_model.c` é o modelo C M2 (DPI-C), citado em `ml/af/target_hw/src/afib_export_ext/README_export_ext.md` l. 9.

## 3. Convenções do diretório

- Linhas de transcript (`.jsonl`) são contadas a partir de zero: l. N = linha N+1 de `sed -n`. Está declarado no cap. 1 e no cabeçalho da rastreabilidade.
- `rastreabilidade.md`: uma seção `## Capítulo N — capitulos/NN_nome.tex` com a tabela `| Valor/afirmação | Origem |`. Revisões posteriores vão em `## Capítulo N — revisão de AAAA-MM-DD (acréscimos)`, ou num título descritivo se já houver uma revisão com essa data. Artefatos novos entram no bloco `## MANIFEST` (sha256 completo e caminho relativo a `doc/ml_spec`).
- Números do texto sempre informam o limiar (τ ou z ≥ 0). "Relato do autor" sempre vem seguido do que os arquivos mostram. Nada de causalidade sem ablação.
- LaTeX: rótulos `ml:`; tabelas largas em `\resizebox{\textwidth}{!}{…}`; caminhos em `\nolinkurl{}`; notação do spec ($\mathit{scale}_x$, $W_{fold}$, $B_l$, $\mathit{SHIFT}_l$, $B_{FC}$, $z$, $\tau$).
- Somente leitura fora de `doc/ml_spec`. Use `PYTHONDONTWRITEBYTECODE=1` ao importar de `ml/af/target_hw/src` (um `.pyc` criado ali foi removido). Python: `/home/physicsofsemiconductors/.conda/envs/spyder-env/bin/python`.
- Depois de cada escrita em lacunas, divergencias, rastreabilidade ou sumario: conferir com grep antes de afirmar.

## 4. Plano do cap. 6 (`capitulos/06_fa_int8.tex`, `\label{ml:chap:fa_int8}`)

1. **Esquema de quantização:** fold de BN; INT8 simétrico ±127; INT21; SHIFT por MSE (registrar a faixa real da busca × o que diz o spec); half-LSB; clamp único; GAP ≫ 6 e 64/55; correção de bias e −τ em B_FC; P99,95 e 2048 janelas. Tabela com os valores do v18.
2. **Ausência de overflow:** prova do spec; pior caso e valores observados do v18 em bits; nenhuma saturação.
3. **Modelos de referência e vetores:** cadeia FP32 → bit-true PyTorch → NumPy → C (M2) → RTL, remetendo ao cap. 3; tabela CP0–CP9 com as contagens do placar.
4. **Métricas INT8 e concordância:** v18 FP32 × INT8 (limiares diferentes: τ em FP32, z ≥ 0 com −τ em B_FC no INT8); concordância 99,53 %; v17b e v17 (back-end) medidos.
5. **Equivalência com o RTL:** 57/57; 48/48 e 32/32; o RTL testado é a cópia `hw/af_soc_v18`. **Explicitar que "bit-exato" significa igualdade apenas nas posições consumidas.** As 1536 saídas extras do flush 2/2/2 não são comparadas, o que liga ao D5. Os 78/78 do spec usam parâmetros aleatórios e o modelo 2/0/1.
6. **Comparação com o artigo:** remeter ao cap. 2; tabela curta relatado × FP32/INT8 do v18 × tamanho; LTAF pendente.
7. **Limitações:** teste interno consultado; RTL com 80 janelas, não 6638; tape-out e back-end ainda em 772D2AC1; teste externo pendente.

## 5. Leitura para a próxima sessão

**Ler:** este arquivo; `sumario.md`; `lacunas.md` (seções FA e Documentos de hardware); `rastreabilidade.md` (MANIFEST e as seções dos caps. 3 e 5); `capitulos/02_fa_referencia.tex` l. 65–161; `capitulos/03_fa_scripts.tex` l. 30–82 e 165–176; `capitulos/05_fa_iteracoes.tex`, a partir da §"Resultados" (para não repetir); as fontes da §2 acima.

**Não precisa reler:** `inventario_fase0.md` (instantâneo da fase 0); `handoff_cap5.md` (já incorporado: lacunas, divergencias, rastreabilidade e §5.4 do cap. 5); `capitulos/01_protocolo.tex` e `04_fa_modelo.tex` (já aprovados; só os rótulos citados acima); `divergencias_tcc.md` §0–4 (FV/TCC); os transcripts `ae7c9a0b`, `828dc969` e os de frontend/back-end (fatos já extraídos para os documentos); `dados/af_seed_sweep.csv`, `af_fc_por_paciente.csv` e `af_iteracoes.csv` (cap. 5).
