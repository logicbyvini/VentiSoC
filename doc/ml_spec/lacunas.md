# Lacunas (evidência ausente) — atualizado em 2026-11-21

## Transversais / TCC
- Números publicados no TCC (89,90 / 91,34 / 85,76; DSE RF 1 × 176): **nenhum arquivo** no repo (sem log, CSV ou relatório HLS).
- Figuras `acuracia_treinamento_validacao_*.png` e `loss_treinamento_valBASEidacao.png` do TCC: não são idênticas a nenhum PNG do repo e não têm script/log de origem. Há três versões do script de treino de FV (Apêndice A do TCC; `hw/vf/frontend/ref_model/train_cnn_vf.py`; `ml/vf/target_hw/src/model.py`) e nenhuma tem log.
- O TCC não contém o estudo de caso de FA.

## FA (ml/af/target_hw)
- ~~INT8 do v18~~ RESOLVIDO: `evidencias/export_v18.log`, copiado do scratchpad da sessão FPGA a244eb03 (sha256 eec8cdff…). **Atualização (2026-11-21, Cap. 6):** `sw/af_v18/reports/` agora tem cópia, `local_logs/phase1_export_weights_v18.log` (sha256 5a00b884…; igual salvo o prefixo de caminho). O `.gitignore` (`*.log`, l. 161) excluía `evidencias/export_v18.log` e os `export_v1*.log` de `analises/`; eles foram versionados com `git add -f` no commit do Cap. 6.
- ~~INT8 do v17b/v17: não registradas~~ **RESOLVIDO (2026-11-21):** medidas nos reexports, com τ de cada checkpoint em FP32 e z ≥ 0 com −τ em B_FC no INT8. v17b (942D22C3): FP32 88,43 / 95,94 / 81,50 / AUC 97,08; INT8 89,13 / 95,83 / 82,91 / 97,08 (`analises/v17b_reexport/export_v17b.log`; as mesmas linhas aparecem em `sw/af_v18/reports/local_logs/phase1_export_weights_default.log`, l. 49–51). v17/back-end (772D2AC1): FP32 69,43 / 56,26 / 85,67 / 82,85; INT8 69,37 / 56,53 / 85,12 / 82,78 (`analises/v17_reexport/export_v17.log`). Concordância 98,96 % nos dois. Cap. 6, Tab. `ml:tab:fa_int8_metricas`.
- Varredura de 4 sementes (reconstruída do transcript ae7c9a0b: `dados/af_seed_sweep.csv`; brutos em `evidencias/seed_sweep_*.txt`). O que restou:
  - Reamostragem de FC OFF (configuração v18b): escore de validação final das sementes 42, 7, 1 e 2.
  - Reamostragem ON (configuração v18): valor final só da semente 42 (harness 91,14; `train.py` 90,32). Sementes 7, 1 e 2: apenas leituras parciais (épocas 23–28).
  - Logs e checkpoints do harness ficavam no scratchpad da sessão e foram apagados.
  - A afirmação "a reamostragem não superou o OFF na média de 4 sementes" (docstring de `train.py`) é **não verificável (logs perdidos)**.
  - **As 4 sementes com reamostragem ON foram avaliadas no conjunto de teste às 2026-11-20T20:26:17Z (jsonl l. 889), antes do lançamento do treino do v18b (20:29:30Z, l. 925; término 20:41Z).** (Correção de 2026-11-21: antes constava só o horário de término.)
  - **Regra de decisão multi-semente sem registro escrito anterior ao teste.** O único registro escrito ("a regra de decisão rejeita a reamostragem de FC (89,0 de média contra 89,8 sem ela)") está no raciocínio da sessão às 20:29:30Z (l. 924), **depois** da avaliação no teste (l. 889). Antes do teste, o que está escrito é a escolha do ON pela validação da semente 42 do harness (l. 650, 19:33:50Z) e o lançamento do "treino final" com ON (l. 729, 19:43:22Z). Os pareceres do revisor (l. 699, 922) estão criptografados no transcript. **Decisão do autor (2026-11-21):** a narrativa da "regra fixada antes" foi substituída no Cap. 5 pelo critério real: o v18 foi escolhido por corrigir a divergência entre as curvas de treino e validação apontada pelo orientador no v17/v17b, com o teste já consultado. A regra multi-semente fica só como registro histórico. A média OFF 89,76 é reproduzível a partir de `dados/af_seed_sweep.csv`; o "89,0" do ON não é (sementes 7, 1 e 2 parciais).
  - Desvio-padrão do teste ON (88,03 ± 0,78) é populacional (ddof = 0); o amostral é 0,89.
- ~~v17b no protocolo apples-to-apples: só na docstring~~ **RESOLVIDO (2026-11-21):** medido por `scripts/af_avalia_checkpoints.py` → `dados/af_avalia_checkpoints.txt` (controle: v18 e v18b reproduzem exatamente seus `medical_metrics.txt`). v17b: loss treino/val 0,0585/1,7394, AUC val 78,93, 04043 Sp 0,12 %.
- **v17 × v17b × back-end — o checkpoint do back-end não é o modelo das métricas "v17" (2026-11-21).**
  - Relato do autor (2026-11-18): o checkpoint do v17 foi sobrescrito; o v17b foi retreinado, reproduziu as métricas do v17 e os pesos INT8 foram reexportados dele; o back-end (772D2AC1) usou os pesos do v17 exportados antes da sobrescrita.
  - Arquivos: `weights/v17_.../afib_golden_model.pth` atual (sha256 f000f513…) é o mesmo blob do commit 53afa85 (2026-11-17 16:59). Reexportado com o `export_weights.py` atual, gera `afib_params.svh` **byte-idêntico** ao do HEAD (772D2AC1, τ = +0,2405) → **foi este checkpoint que gerou os parâmetros do back-end.**
  - Esse checkpoint tem, no teste: FP32 G-Mean 69,43 / Se 56,26 / Sp 85,67 / AUC 82,85; INT8 69,37 / 56,53 / 85,12 (`analises/v17_reexport/export_v17.log`). Treino (protocolo v18): loss 0,4307, AUC 95,38.
  - As métricas "v17" (88,43 / 95,94 / 81,50 / 97,08; τ +0,2697; CM 2551/736/3243/108) já estavam registradas em 2026-11-17, antes do v17b: RCA README@829c73a l. 54; docstring de `train.py`@829c73a l. 23–25; `af_spec.tex`@53afa85 l. 213–237. O v17b (2026-11-18) as reproduz com matriz de confusão idêntica → **"v17b reproduziu as métricas do v17" se sustenta.**
  - O README raiz@829c73a l. 307 já registrava τ 0,2405 × 0,2697 e atribuía a diferença ao recálculo; o controle (reexport do v17b recalcula +0,2697 exatamente) mostra que o recálculo não explica a diferença.
  - **Conclusão:** a parte do relato "back-end feito com os pesos do v17 exportados antes da sobrescrita" é contrariada pelos arquivos: os parâmetros 772D2AC1 vêm de um checkpoint com G-Mean de teste ≈ 69 %. **Mecanismo da sobrescrita: não determinado** (os dados de métricas do v17 original não existem como arquivo próprio; datas de arquivo são de checkout).
  - **Atualização (2026-11-21, handoff_cap5.md §1.3):** o export do v17 **original** existe no git: `git show 53afa85:ml/af/target_hw/weights/quantized_weights/afib_params.svh` (sha256 5babbed2…, τ +0,2697), copiado para `evidencias/v17_original_afib_params_53afa85.svh`. Corpo de parâmetros **idêntico** ao do v17b (942D22C3) → o v17b reproduziu o v17 também nos pesos INT8. **Limite superior da sobrescrita:** `hw/af/frontend/rtl/afib_params.svh` era esse export às 2026-11-17T00:38Z (transcript 6ef2b3b3, l. 49/60) e já era 772D2AC1 às 04:04:10Z (transcript 972178a5, l. 49) → sobrescrita antes de 2026-11-17T04:04Z; 18/11 é a data da descoberta. Sem transcript entre 00:43Z e 04:04Z: **quem regenerou, com que comando e a origem de f000f513… não determinados.**
- **Commit do código: RESOLVIDO** (2026-11-21). Commit `e12525a3a5ea22558368f0539fc89a6354f81382`, tag anotada `af-v18`, branch `fpga-af-v18`. Versiona os scripts (`train.py` na configuração do v18, `dsp_pipeline.py`, `export_weights.py`, `export_ecg_vectors.py`), os checkpoints v17b/v18b/v18, `metrics/` e `images/` do v18 e do v18b, `train_v18*.log` e `staging/v18/`. O Cap. 3 foi atualizado e os SHA-256 foram conferidos contra o commit: todos iguais, menos o `train.py` (v18b → v18 em duas linhas; revertidas, o SHA-256 volta ao valor lido). Fica em aberto: o `train.py` versionado tem as edições de docstring posteriores ao treino, então não é necessariamente a cópia byte a byte executada.
- Reprodução do treino do v18 não demonstrada (sem reexecução comparada; 4 × 8 threads; harness × train.py com a mesma semente: 91,14 × 90,32). A cadeia checkpoint → INT8 → RTL é verificável (hash 4EBF3FF6; 6638/6638 logits bit-exatos, software × software; RTL em 77 janelas, Cap. 6).
- **Cap. 6 — INT8 e equivalência com o RTL (2026-11-21).** O que os arquivos sustentam e o que falta:
  - **Hash do v18 = 4EBF3FF6** (`evidencias/export_v18.log`, passo 4; `ml/af/target_hw/staging/v18/export_ecg_vectors.log`, l. 31).
  - **Regressão UVM 57/57 com 4EBF3FF6** (`sw/af_v18/reports/local_logs/phase2_uvm_regress_stdout.log`: l. 3 `hash32=4EBF3FF6 ok`; última linha `passed: 57 / 57`). Só 9 das 57 execuções (`afib_golden_ecg`, `afib_logit_boundary`, `afib_smoke_ecg_window` × 3 sementes) usam os vetores ECG de `staging/v18`. As outras 48 usam 19 janelas sintéticas geradas de `rtl/afib_params.svh`.
  - **Pior caso da FC não exercitado em simulação:** o gerador sintético não alcançou o extremo (`FC extreme: acc_fc=+50638, top-5% edge +99379 -> NOT reached, window skipped`, l. 2). O limite de 21 bits da FC está demonstrado só pelo `assert` analítico do export.
  - **Cobertura do RTL:** 48 janelas (manifest) + 32 do firmware, com 3 índices de teste em comum → 77 janelas distintas de 6638 (`dados/af_int8_v18_confere.txt`). A igualdade nas 6638 é só PyTorch bit-true × NumPy.
  - **"Bit-exato" = igualdade nas grandezas definidas pelo modelo de referência** (posições consumidas, pools, GAP, logit, decisão). As 1536 saídas extras (48 × 32; 1024 = 32 × 32 no firmware32) do flush 2/2/2 não são comparadas (D5).
  - **78/78 da spec** (`sched_model.py`): parâmetros aleatórios e flush 2/0/1 (rev. 1.3; o modelo agora tem `--flush`, padrão 2/2/2). A spec manda repetir com os parâmetros congelados antes do tape-out (l. 912). Não há registro dessa repetição com o v18.
  - **Spec × código** (só texto da spec; sem efeito no v18): busca de SHIFT em [c−2, c+3] ∩ [0,15] no código × "[0, 15]" na spec (l. 248, 434); laço de ampliação de `scale_w` (×1,15, margem 4096) ausente da spec; clamp de `gap >> 6` em [0,127] no código × "no clamp required" (l. 436), equivalentes porque o máximo é 109. **Resolvido em 2026-11-21:** `af_spec.tex` descreve a busca, o laço de `scale_w` e o clamp (que nunca atua, máx. 109); as linhas citadas são as do texto anterior.
  - **Esgotamento do laço de `scale_w` (10 tentativas):** o código não trata (`export_weights.py`, l. 276–284): não há `else`/`raise`. Segue com `w_int8` e `scale_acc` da 10ª tentativa, sem a margem de 4096; a última multiplicação por 1,15 é descartada. A proteção é só a busca de SHIFT (l. 302–311), que descarta candidatos com pior caso fora de ±2²⁰, e o `assert` da l. 324. A margem de 4096 não é garantida. No v18 o laço das convoluções parou na 1ª tentativa (max|W| = 127 nas 3 convoluções, `dados/af_int8_v18_confere.txt`). **A FC não tem laço:** `scale_w_fc = max|w|/127` é de uma passada (`export_weights.py` l. 533–534), então max|W| = 127 vale por construção e não prova nada. A garantia da FC é analítica (assert da l. 554): pior caso [−66 301, 108 099] = B_FC ± 109 · Σ pesos (positivos 1010, negativos −590), 18 bits, folga 9,7× até 2²⁰.
  - **Comparação janela a janela RTL × M2 (C/DPI-C):** os placares registram `file 48, dpi 0` e `file 32, dpi 0`. O M2 aparece só no check de hash (TP23, firmware32 l. 23) e em `m2_xcheck=1`. A comparação do RTL foi contra os vetores do NumPy (`afib_golden`).
  - **Fração de ativações saturadas** no clamp [0,127] (entrada e após cada shift): não medida.
- Comando exato do `export_ecg_vectors.py` (fase 4 da frente de FPGA): não registrado; só a saída (`sw/af_v18/reports/local_logs/phase4_export_ecg_vectors.log`).
- **Atalho de frequência cardíaca:** associação medida (`scripts/af_fc_por_paciente.py` → `dados/af_fc_por_paciente.csv`, QRS de referência `.qrs` da AFDB): treino Normal mediana ponderada 67 bpm (12 de 13 pacientes 58–84; 04908 = 101), FA 91 bpm; 04043 Normal 101 bpm; 06995 Normal 84 bpm (**não** taquicárdico; o rótulo "tachycardic sinus" da docstring/memória vinha de `find_peaks` no sinal processado, jsonl l. 468). Limitação: `.qrs` é de detector automático sem correção manual (página PhysioNet AFDB). **Não há medição de que o modelo use a FC** (sem ablação); só a associação nos dados.
- Convenção: números de linha do jsonl ae7c9a0b citados neste projeto são **0-based** (l. N = linha N+1 de `sed -n`).
- Código de v02–v17 não preservado; o efeito de cada técnica de v05–v16 não foi isolado (o conjunto de teste muda até v06).
- **Variante baseline (replicação do AFibri-Net): NÃO IMPLEMENTADA.**
- **Variante optim_sw: NÃO IMPLEMENTADA.**

## Teste da FA usado como validação na prática
- O conjunto de teste da FA (04048, 04746, 05121, 06995, 08219, fixo desde a v09) foi consultado a cada iteração v1–v18. Antes disso, mudou de composição até a v06 (6464 → 9064 → 6638 janelas). A escolha final do v18 também usou o teste (forma 5 de vazamento, Cap. 1).
- **As métricas de teste da FA são otimistas e funcionam, na prática, como uma segunda validação.** Não existe estimativa não enviesada do v18 em pacientes novos. Ela virá do teste externo abaixo.

### Teste externo do v18 congelado (decisão do autor, 2026-11-21; NÃO executado — será feito em outra sessão)

**Bases RESERVADAS: LTAFDB (principal) e NSRDB (especificidade).** Nenhuma das duas pode ser usada em nenhum treino, validação, calibração ou seleção futura da FA. Isso inclui a NSRDB já presente em `ml/af/target_hw/data/nsrdb-1.0.0`. CinC 2017 e MITDB ficam de fora deste teste.

- **Modelo congelado:** `ml/af/target_hw/weights/v18_DualLead_ApplesToApples/afib_golden_model.pth` (sha256 3e9f58c3…) e INT8 `ml/af/target_hw/staging/v18/afib_params.svh` (hash 4EBF3FF6). Limiar τ = +0,1495 fixo, já incorporado ao B_FC no INT8. Não há recalibração nem ajuste de nenhum parâmetro.
- **Bases** (fatos das páginas PhysioNet, 2026-11-21):
  - LTAFDB: 84 registros, tipicamente 24–25 h, 2 sinais a 128 Hz (o cabeçalho rotula os dois como "ECG"), anotações de ritmo. Precisa de download.
  - NSRDB: 18 registros sem arritmias significativas, 2 sinais (ECG1/ECG2) a 128 Hz. Já está local.
- **Reamostragem 128 → 60 Hz:** a mesma função de `dsp_pipeline.py`:
  - PA Butterworth de ordem 4 em 0,5 Hz;
  - PB de ordem 4 em 28 Hz, aplicado porque `orig_fs` (128) > `target_fs` (60), ambos com `filtfilt`;
  - `scipy.signal.resample` de 3200 amostras (25 s a 128 Hz) para 1500;
  - z-score por janela.
  - Antes de executar, verificar que a contagem de saída é exatamente 1500 (`int(3200*60/128)` = 1500).
- **Derivação (fixada antes da execução):**
  - primária = canal 0 nas duas bases, o mesmo índice da ECG1 da AFDB usada no treino;
  - secundária = canal 1, relatada separadamente, só descritiva, sem escolha entre canais a partir do resultado.
  - Incerteza declarada: o cabeçalho da AFDB não informa a derivação da ECG1, e o da LTAFDB não distingue os canais. Nenhuma base garante a mesma derivação do treino.
- **Rotulagem e janelas:**
  - LTAFDB: mesmo parser de `extract_windows_from_records`: `(AFIB` = 1, `(N` = 0, demais ritmos excluídos, apenas janelas 100 % puras, sem sobreposição;
  - NSRDB: só a classe 0; o pré-registro deve fixar se as janelas vêm de anotação de ritmo `(N` ou do registro inteiro;
  - limite de janelas por paciente e por classe fixado no pré-registro (sugestão: 1000, como no teste atual).
- **Métricas:**
  - LTAFDB: Se, Sp, G-Mean e AUC por janela e por paciente;
  - NSRDB: só Sp (taxa de falso alarme);
  - FP32 e INT8 bit-true (`simulate_asic_bit_true`) na mesma execução.
- **Regras:** avaliação única; pré-registro datado (bases, canais, limites, métricas) antes de executar; nenhuma decisão posterior baseada no resultado; resultado relatado mesmo que pior que o teste interno.

## Documentos de hardware (consistência)
- `doc/hw_docs/spec_af/af_spec.tex` traz os números do **v17b** (métricas, τ = +0,2697, "Epoch 60") sob a tag do v17. O ml_spec cita o spec **apenas** para arquitetura, partição host/ASIC e quantização.
- **Estado dos parâmetros por artefato (2026-11-21, fatos apurados depois do handoff_cap6; Cap. 6, Tab. `ml:tab:fa_int8_artefatos`):**
  - `ml/af/target_hw/staging/v18/` e `hw/af_soc_v18/rtl/afib_params.svh` (sha256 798fb318…): **4EBF3FF6 (v18)**.
  - `ml/af/target_hw/src/` (`afib_params.svh/.h`, `tb_vectors/`), na árvore de trabalho: **942D22C3 (v17b)**, sem commit. Vêm da exportação default do pipeline (`sw/af_v18/reports/local_logs/phase1_export_weights_default.log`: l. 1 carrega `weights/v17b_TapeOutCandidate`; l. 45 `AFIB_PARAM_HASH32 = 942D22C3`), gerada pela sessão a244eb03 por volta de 04:18Z de 21/11 (mtime de `src/afib_params.svh` 2026-11-21 01:18:32 −03). **A exportação default ainda aponta para o v17b** (`VERSION_TAG` de `export_weights.py`).
  - RTL de tape-out `hw/af/frontend/rtl/afib_params.svh`, na árvore: **942D22C3**, sem commit, desde 2026-11-18 07:54 −03 (mtime; sha256 113a2ec7… = `src/afib_params.svh` = `analises/v17b_reexport/afib_params.svh`). No HEAD: **772D2AC1**.
  - Back-end: 772D2AC1 (ver abaixo).
  - Linha do tempo do RTL de tape-out: 5babbed2… (export do v17 original, 2026-11-17T00:38Z) → 772D2AC1 (≤ 2026-11-17T04:04Z; commit 53afa85) → 942D22C3 (árvore, 2026-11-18 07:54 −03). Quem gravou o 942D22C3 em `hw/af/frontend/rtl/`: não determinado.
  - **Alvo de FPGA e de tape-out: v18.** A convergência é tarefa de outra sessão; o ml_spec só documenta.
- O back-end (`doc/hw_docs/backend_af`) foi fechado com o hash `772D2AC1` (pesos do **v17**, τ = +0,2405), não do v17b (`942D22C3`) nem do v18 (`4EBF3FF6`). Confirmado pelo autor: não há outra fonte. **Achado de 2026-11-21:** o checkpoint que gera 772D2AC1 (f000f513…) tem G-Mean de teste 69,43 (FP32) / 69,37 (INT8), não 88,43; ver a seção v17 × v17b acima. A tabela de custo do capítulo 7 deve anotar "pesos v17, hash 772D2AC1, G-Mean de teste 69,43 FP32 / 69,37 INT8".
- **Decisão do projeto (2026-11-21):** convergir todos os artefatos de FA (spec, RTL de tape-out, verificação e back-end) para o **v18**. Os números de back-end atuais são da iteração **v17 (hash 772D2AC1)** e serão substituídos. A tabela de custo do capítulo 7 os cita como "pesos v17, hash 772D2AC1".
- **ciclos por janela — RESOLVIDO (2026-11-21): spec → 2/2/2 (rev. 1.4)** — o spec rev. 1.3 dava 239 925 × GLS do back-end 240 922 (+997); a rev. 1.4 dá 240 920 (núcleo) e o GLS tem +2 de convenção de contagem. Decisão do autor, opção B: RTL inalterado, spec e `sched_model.py` alinhados (commits `c54bdd7` e `c4aa79d`); o 2/0/1 (−995 ciclos, 0,41 %) fica como **otimização futura**.
  - **Causa** (`sw/af_v18/reports/divergencia_latencia.md`, sha256 85811bb8…, medida com contadores de simulação nos pinos do núcleo): o RTL faz flush **2/2/2** (`FLUSH_CYCLES = PAD` = 2 para as três camadas, `afib_pkg.sv` l. 85, idêntico em `hw/af/frontend/rtl/` e `sw/af_v18/rtl/afib/`, sha256 0e63a023…), enquanto o spec rev. 1.3 pedia **2/0/1** (§6.4 "Processing Schedule and Trailing Flush", l. 625; F9, l. 732; "minimal trailing flush (2/0/1)", l. 104).
  - Custo medido dos pushes extras: 3 estados FLUSH + Conv2 posições 498–499 (2 × 168 = 336) + Conv3 posição 165 (656) = **995 ciclos**; núcleo 240 920 = 239 925 + 995. Os 2 ciclos restantes até 240 922 são compatíveis com a convenção de contagem do GLS (não verificado aqui).
  - **Sem impacto funcional:** as posições extras caem nas fases 0/1 do MaxPool(3,3) e não completam grupo; os vetores continuam bit-exatos (57/57 UVM; 48/48 e 32/32 janelas, segundo o relatório).
  - A hipótese anterior deste documento (posições finais descartadas, 992 ciclos) estava na direção certa, mas o valor medido é 995.
  - A SVA F17 do RTL usa `MAX_EOW_CYC`, que já inclui o flush 2/2/2; por isso não acusa a diferença contra os 1549 ciclos do spec. A nota do spec §11.3, que atribui os +997 ao *polling* do host de GLS, não se sustenta segundo a medida.
  - **Decisão (2026-11-21): (b) spec → 2/2/2.** Aplicada: Cycle Budget 240 920; fim de janela 2544; F9, F17, SPEC-18, FSM (`fl_step` 0–6, 3 bits; FF ≈ 957), Tab. workload (216 256 MAC), nota do §11.3 (causa = flush, não polling). Entrada na tabela de revisões, rev. 1.4.
  - **Resíduo de 31 ciclos no fim de janela (2544 spec × 2575 núcleo) — explicado:** 2575 = 31 + 2544. Os 31 são o processamento da amostra 1500 (7 SHIFT_IN + 24 da posição Conv1; `busy_ultima_amostra` = 31 em `scripts/cycles_reconcile.py`), que a definição do spec (após a última amostra processada) não conta; o burst medido no núcleo começa no último byte. O GLS (2567) = 2575 − 8, porque `t_last` do `tb_gls.sv` é tomado depois do envio do último byte (8 ciclos). Os +2 de 240 922 × 240 920 seguem como convenção de contagem do GLS (não verificado em detalhe).
  - **Execução incidental (não conta para o item 6):** ao conferir 240 920 / 2544, `sched_model.py` foi executado com parâmetros **aleatórios** (semente 2026): 78/78 com `--flush 2,2,2` e com `--flush 2,0,1`. Isso não é a repetição com os parâmetros congelados do v18.
  - **Efeito colateral no spec:** MACs por janela passam a 216 256 (= tensores; antes 215 296 executados). O capítulo 4 (Tab. de arquitetura) e o capítulo 7 foram ajustados.
  - No protótipo FPGA há ainda +1499 ciclos do wrapper AXIS (total 242 419), fora do núcleo.
- **Pendências de hardware para a convergência ao v18** (decisão do projeto, 2026-11-21):
  1. **Rebaselinar o vPlan** (`af_vplan.tex` Rev. 2.0) contra o spec Rev. 1.4: *busy* de pior caso 828 + overhead (vPlan l. 179) × 855 (spec). O orçamento de 216 256 MAC do vPlan (l. 178) agora coincide com o spec. Ver D11 em `divergencias_tcc.md`.
  2. **Criar no vPlan um item de latência por janela contra o spec**: total de ciclos por janela (**240 920**) e latência de fim de janela (**2544**, definição do spec: após a última amostra processada; 2575 se medida desde o último byte), com ponto de medição definido. Ver D5 em `divergencias_tcc.md`.
  3. ~~Explicar os ~987 ciclos~~ **resolvido: spec → 2/2/2** (flush 2/2/2 × 2/0/1 = 995 ciclos; decisão de 2026-11-21).
  4. Refazer spec (tabela de métricas), ~~RTL de tape-out, regressão~~ e back-end com os pesos do v18 (hash 4EBF3FF6). **RTL de tape-out e regressão: feitos em 2026-11-21 (item 3)**; **back-end: feito em 2026-11-21 (item 4)**; spec segue pendente.
- **Item 3 (RTL de tape-out e regressão em v18) — CONCLUÍDO em 2026-11-21.** `afib_params.svh` (tape-out, `ml/.../src`, `weights/quantized_weights`), `afib_params.h` e `src/tb_vectors/` byte-idênticos a `staging/v18` (4EBF3FF6; `tb_vectors` 580 arquivos). Commits `6a873be` (sched_model), `211f08f` (convergência), `17030b5` (`CLIN_VEC_DIR` do `af_soc_v18/Makefile`), `6a1de59` (Makefile limpa o cache do VCS), `063dba4` (logs). Evidência: `evidencias/regress_v18/`.
  - **Regressão `hw/af/frontend`: 57/57 PASS** (19 testes × 3 sementes; 9 ECG sobre `src/tb_vectors` v18).
  - **Cobertura v18: 95,25 % bruto, sem número com waivers.** W1/W2 (conv2 ACC_TOP5, borda +43 672; ACC_LOW5, borda −71 500) foram **refutados no v18**: 9 testemunhas bit-true, até +43 816 e −71 740 (`evidencias/prove_acc/v18_4EBF3FF6_witness.json`). W3–W5 nunca foram provados.
  - ~~Investigar `tb/scripts/prove_acc_reach.py` no v18~~ **feito em 2026-11-21 (pendência 3 do handoff_cap7 §8, §10):** conv2 TOP5/LOW5 atingíveis no v18 (testemunhas acima).
  - ~~`make prove-acc` sai com código 0 com bins não provados~~ **corrigido (`b03715d`):** exit ≠ 0 se um waiver PROVEN não estiver provado para o svh. Guarda de hash do `.el` em `make cov` (`438cfbf`).
  - **Corrigido:** o Makefile não recompilava o modelo DPI quando `afib_params` mudava (primeira tentativa: 0/57, hash 942D22C3 × 4EBF3FF6; segunda: 57 INFRA, `simv.daidir` reaproveitado). Agora a regra de `afib_params.h` apaga `build/csrc`, `build/simv.daidir` e `build/simv` (nos dois Makefiles).
  - **Verificado em 2026-11-21 (pendência 1 do handoff_cap7 §8): os números não mudam.** As duas regressões 57/57 citadas (`evidencias/regress_v18/`, 13:36–13:52, e `phase2_uvm_regress_stdout.log`, compilada à 01:22) e a cobertura 95,25 % são **anteriores** ao `6a1de59` (14:36:47). Todas foram **reproduzidas em build limpo no HEAD `e3f5754`**: 57/57 nas duas árvores, os mesmos 57 pares, os mesmos contadores UVM e placares, e as linhas Total de urg idênticas (o relatório waived também se reproduz, mas aplica waivers refutados no v18; `dados/cache_vcs_compara.txt`; evidências em `evidencias/cache_vcs/`).
  - **O bug falha alto:** DPI ≠ RTL produz `uvm_fatal` TP23 no tempo 0 em todos os testes (`afib_scoreboard.sv:86-90`).
    - n1 (RTL v18 + header v17b): 0/57 por TP23.
    - n0 (Makefile pré-fix, troca v17b → v18): 0/57, e o `afib_ref_model.c` não é recompilado.
    - n0c (controle, Makefile do HEAD): 57/57.
  - **Limite da guarda TP23:** compara só o `#define AFIB_PARAM_HASH32`, não o conteúdo do header. O hash cobre todos os parâmetros do svh (`afib_golden.py:158-166`), mas não `AFIB_ACC_MIN/MAX` (`afib_ref_model.c:30-31`), a *tag* de versão nem as constantes estruturais do RTL. Um campo alterado sem mudar o hash só é pego pela comparação de valores: n2 (`AFIB_B_FC` −1991 → −1990) dá 12 PASS (testes sem janela) e 45 FAIL, todos no CP8 com delta exato +1 e nenhum erro em CP1–CP7.
  - As 48 execuções sintéticas acompanham qualquer svh coerente (os vetores são regenerados dele); o que amarra a rodada ao v18 são os 9 runs com ECG e os hashes (ver pendência 2 do handoff §8).
  - **Corrigido:** `hw/af_soc_v18/Makefile` apontava `CLIN_VEC_DIR` para fora do repositório (`../../../ml`).
  - `doc/ml_spec/.gitignore` abre exceção de `*.log` restrita a `evidencias/regress_v18/` (sem `add -f`).
- **Lacuna de cobertura do vPlan** (`doc/hw_docs/vplan_af/af_vplan.tex`, Rev. 2.0):
  - nenhum item verifica o total de ciclos por janela (240 920) nem a latência de fim de janela (2544) contra o spec;
  - F17 só exige latência "bounded"; TP16 (`afib_latency_budget`) "measure[s] busy duration"; `SVA_SAMPLE_LAT` limita o *busy* por amostra a `MAX_SAMPLE_CYC` (≈ 1000), com "a separate bound for end-of-window" sem valor definido (l. 406, 443, 497);
  - o orçamento do vPlan usa 216 256 MAC (tensores completos, l. 178) e *busy* de pior caso de "828 cycles plus overhead" (l. 179), contra 216 256 MAC (spec rev. 1.4, igual ao vPlan) e 855 de *busy* de pior caso no spec;
  - por isso uma diferença como a de 995 ciclos (flush) não seria detectada por nenhum teste do vPlan (e a SVA F17 do RTL usa `MAX_EOW_CYC`, que já embute o flush 2/2/2).

## FV
- **Rótulo de FV inválido** em baseline, baseline_leakage, target_hw e no resultado do TCC (auditoria). A revalidação de baseline e baseline_leakage com rótulos corrigidos está pendente.
- target_hw: seleção no teste; janela 1250 (treino) × 1000 (HLS/RTL); procedência do IP; sem csim/cosim; sem métricas pré-poda.
- target_hw_v2: em 2026-11-21 só há artefatos da Fase 0 (auditoria, `split_v1.json` proposto, PROTOCOLO.md em rascunho). Nenhum treino.
- Figura de conferência visual da auditoria (a ser gerada em `ml/vf/target_hw_v2/results/audit/`): ainda não existe.
- Contagem de parâmetros/MACs de baseline/baseline_leakage: não registrada (calculável por script próprio).
- **Variante optim_sw: NÃO IMPLEMENTADA.**

- **Backend em v18 (pendência, risco de timing):** o backend fechado (RTL-to-GDSII, Nangate45) foi executado sobre o v17 (hash 772D2AC1), modelo descartado (decisão de 2026-11-21: o oficial é o v18). Evidência: logs de 18/11 (síntese 03:43, P&R 04:33, GLS 05:08) anteriores à troca do `afib_params.svh` (07:54); `pred_out` das 48 janelas do GLS igual ao `expected_outputs.hex` do HEAD (772D2AC1) e diferente do atual (942D22C3). Versionado como histórico do fluxo (`hw/af/backend`, `doc/hw_docs/backend_af`, spec rev. 1.3). **RESOLVIDO em 2026-11-21 (item 4): reexecutado em v18 em `hw/af/backend_v18`** (ver bloco "Item 4" abaixo). O v17 fica como histórico.

- **Item 4 (back-end em v18) — CONCLUÍDO em 2026-11-21.** Fluxo em `hw/af/backend_v18/` (cópia byte a byte do v17 + alvo `gls_zd`; `DIFF_v17.md`, `INPUTS_SHA256.txt`, `TECH_SHA256.txt`). Evidência: `evidencias/backend_v18/` (v17: `evidencias/backend_v17/`). Tabela v17 × v18 no cap. 7 (`ml:tab:mat_backend`).
  - Formality RTL × síntese e × pós-rota: SUCCEEDED, 945/945. STA (`typ`): setup +39,339 ns, *hold* +0,000383 ns, TNS 0 — *hold* **fechado sem margem**, como no v17; sem ECO.
  - GLS: zero-delay 48/48, SDF `max` 48/48, SDF `min` 4/4; 240 922 ciclos por janela.
  - Controle negativo (netlist v17 × vetores v18, zero-delay): 35/48 PASS, 13 FAIL → **discriminação parcial**: o GLS separa as netlists só nas janelas em que a decisão difere.
  - **Limitação do aceite:** `tb_gls.sv` compara só `pred_out` (l. 92), não logits; bit a bit fica com Formality e com a regressão 57/57.
  - **Limitação: corner único `typ`** (o Nangate45 do kit só tem `typical`); o SDF `max`/`min` não é corner de PVT.
  - **Ciclos 240 922 × 240 920 — explicado:** o host do `tb_gls.sv` espera ≥ 1 borda de descida depois de cada byte (l. 57); nas amostras 1 e 2 (sem convolução, `fsm.sv:38`) isso deixa 1 ciclo IDLE cada. A sonda `scripts/gls_probe_ciclos.sv` mede 2 lacunas (ciclos rel. 8 e 17) e 240 922 (`evidencias/backend_v18/gls_probe_ciclos_sim.log:5,6,14`). O flush 2/2/2 não mudou nada no RTL (item 1 só alterou a spec; `afib_pkg.sv:85`). **Corrigido em 2026-11-21 (rev. v18 da documentação):** spec rev. 1.6 §11 e `af_backend.tex` rev. 2.0 dizem 240 920 = intrínseco do RTL com host ideal e 240 922 = medido no `tb_gls` (+2 IDLE nas amostras 1–2); a nota do *polling* (+997) saiu do `af_backend.tex` (ficou só na cópia congelada `af_backend_v17.tex`).
  - **DRC de rota (melhoria opcional, sem prioridade):** v18 tem 0 *hard* e 1 *soft* (*Diff net var rule spacing*, regra não-default do clock `clk_ndr`; `hw/af/backend_v18/reports/finish/check_routes.rpt:62,65-66`); o v17 tinha 0/0 (`hw/af/backend/reports/finish/check_routes.rpt:60,63`). Não corrigida (decisão do autor): rerotear o clock arriscaria o *hold* (+0,4 ps) e a biblioteca não é de foundry; a variação 0→1 é tratada como variação do fluxo (não bit-reprodutível). Corrigir seria um `route_eco` + refazer `fm_pnr`, STA, GLS e potência.
  - **Documentação de back-end em v18 (2026-11-21):** `af_backend.tex` rev. 2.0 e spec rev. 1.6 §11 descrevem o v18; o v17 ficou congelado em `doc/hw_docs/backend_af/af_backend_v17.tex` (+ `results_v17.tex`, `img_v17/`) e `doc/hw_docs/spec_af/af_spec_s11_v17.tex`. Área pós-rota pelo PrimeTime (`sta/qor.rpt:65`) nas três tabelas (Tab. 7.3, `af_backend`, §11); a utilização é a razão do FC (área FC 8580,894).
  - **Potência:** a "sem vetores" (150,0 µW no v17) e a da janela SAIF (197,9 µW) não são comparáveis: atividade só nas entradas × SAIF, e vazamento dependente de estado na lib (`when`). Número principal: janela SAIF.

## Cap. 7 — prioridades dos trabalhos pendentes (decisão do autor, 2026-11-21)
Escopo do TCC2: FA e FV; `optim_sw` (FA e FV) é trabalho futuro. Numeração da Seção 7.2 (Tabs. `ml:tab:mat_pend_fa` e `ml:tab:mat_pend_fv`).
- **Bloqueia o TCC:** 1 (decidir o flush: **resolvido, spec → 2/2/2**), 2 (spec com métricas v18), 3 (RTL de tape-out e regressão em v18), 4 (back-end em v18: **resolvido em 2026-11-21**), 5 (teste externo; avaliação única, só com o v18 congelado, depois de 1–3), 14, 15, 16, 18 e 17a (csim do HLS).
- **Desejável antes da defesa:** 6, 7, 8, 9, 17b (cosim), 19, 20.
- **Trabalho futuro:** 10, 11, 12, 13, 21.
- **Ordem de execução:** FA 1 → 2 → 3 → 4; FV 16 → 15 → 14 → 18 → 17a; por último 5.
- **Lacunas novas registradas no Cap. 7:** parâmetros e MACs da FV não registrados (item 18); nenhum script de FV calcula AUC nem especificidade da FV.
