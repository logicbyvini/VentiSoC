# Rastreabilidade — valor no texto → arquivo de origem → linha/chave

Caminhos relativos à raiz do repositório VentiSoC, salvo indicação. `TCC_MAIN` = `documentos_latex/.../lopes_sistema_fpga_analise_ecg_desfibrilacao.tex`.
Cada capítulo acrescenta suas linhas aqui antes do checkpoint.
**Convenção:** números de linha do transcript ae7c9a0b (`~/.claude/projects/-home-physicsofsemiconductors-Projetos-VentiSoC-ml-af-target-hw/ae7c9a0b-…jsonl`) são **0-based** (`enumerate` sem `start`); l. N = linha N+1 de `sed -n`. Vale para todas as citações deste projeto.

## Artefatos de base (sha256)
| Artefato | sha256 |
|---|---|
| TCC_MAIN (lido em 2026-11-21) | 09a1670b3f132158db42502e4bb3551e374e2e98972135673a00a3f8f5d4a673 |
| doc/ml_spec/preambulo_tcc.tex (cópia literal de TCC_MAIN l. 1–156 + 2 linhas de comentário) | 8a459867177b2715b2d188822bb541b0ab3c849ef85d97d3ab5dbcce7b6df9ed |
| doc/ml_spec/fcte.cls (idêntico ao do TCC) | e913042576512ec6d5bcec6ada28384ee3833cbbcbfa969970d4a7b9121ef98a |
| doc/ml_spec/unsrt.bst (cópia do TCC) | ac43c9482d7b321c654bd49e521853a1852c935c6dabc5863d5edecd5d08960b |
| doc/ml_spec/scripts/audit_tcc_labels.py | 28a90affdb75bf9ab30dff17a5e87fc1052cff30a235becacde225c7bea8cd3c |
| doc/ml_spec/dados/tcc_label_audit.csv | 6d66a1fd2870c391dd40834bd406550448c79045785d54c6c18fed4ebc9f6e09 |

## Valores usados em divergencias_tcc.md
| Valor | Origem | Linha/chave |
|---|---|---|
| 213/808 (26,4 %) janelas "FV" de teste dentro de FV anotada; 577 fora; 18 parciais | doc/ml_spec/dados/tcc_label_audit.csv | linha `teste,cudb,TOTAL` |
| 977/3232 (30,2 %) no treino | idem | `treino,cudb,TOTAL` |
| 649/660 Normal dentro de `(N` | idem | `teste,mitdb,TOTAL` |
| 0/872 e 0/220 (VF_HW antigo); 28,6 % e 20,8 % (VF_BASE) | ml/vf/target_hw_v2/results/audit/old_label_audit.csv | linhas TOTAL |
| 89,90 / 91,34 / 85,76 / 87,50; matriz 566/70/24, 12/738/58, 1/0/164 | TCC_MAIN | l. 937–941, 945–962 |
| RF 176, DSP 114 (51 %), BRAM 472 (168 %), 2,836 ms | TCC_MAIN | l. 167, 989, 1005–1013 |
| HLS do repo: BRAM 170 (60 %), DSP 57 (25 %), FF 85 855 (80 %), LUT 42 073 (79 %), 7,966 ns, 34 326–34 349 ciclos | ml/vf/target_hw/hls/myproject_prj/solution1/syn/report/myproject_csynth.rpt | seções Timing, Latency, Utilization |
| Acc 0,8765; Se FV 0,9864; PPV FV 0,8346; "esp." Normal 0,6892; F1 macro 0,8789 | ml/vf/target_hw/results/performance_metrics_3classes.csv | linhas 2–6 |
| Acc 1.00 / 0.92; recall VT/VF 0.98 / 0.70 | ml/vf/baseline_leakage/results/metrics_report_leakage.txt; ml/vf/baseline/results/metrics_report_paper.txt | linhas `accuracy`, `VT/VF (0)` |
| Phukan 2025: Se 100 %, Sp 99,98 %, Acc 99,99 %, F1 100 %, 1,93 ms | ref/ml_models/vf/*.pdf | resumo, p. 1 |
| 75,14 / 76,22 / 78,26 mA | idem | Seção III-C, p. 6 |
| divisão 80:20 por segmento, test dataset 1 = 191 828 segmentos | idem | Seção III-A, p. 5 |
| sobreposição de 20 % (VT/VF) | idem | Seção II-B, p. 3; Alg. 1 passo 4 |
| CUDB: início da FV 5:47 ± 2:01; anotações "in no sense definitive" | https://physionet.org/content/cudb/1.0.0/ (lido em 2026-11-21) | seção de descrição |

## Figuras de curvas: TCC × repo (sha256; nenhuma coincide)
```
84f89e8dc7082eb01f6ad1e1d14f0f8f75393c92a0cfa7b4e04d0530fc618423  TCC_DIR/figuras/acuracia_treinamento_validacao_3classes.png
f95d6c700b6d591441d3a3b720a43ff5c80a6397d12c1c5e9d326223c2739b45  TCC_DIR/figuras/acuracia_treinamento_validacao_melhor_epoca.png
54c8847231104e28d245ecf5610f3dc53bc20d093864454b9aaa6e4fa1f1128c  TCC_DIR/figuras/loss_treinamento_valBASEidacao.png
0b1ef5e63074eabdf8e268419fbfd8065b9faf9c8d225e86d156edf9d215351b  ml/vf/target_hw/results/train_val_accuracy_3classes.png
a672f6c3061ef3d1abd9454180f8f153c546b2a248fa4ad8a09ffa846b509e2b  ml/vf/target_hw/results/train_val_accuracy_best_epoch.png
1a2deb1f32785c7d428bb5f5e1fcf2700cda5a9a69855f5fa5d00422756fbf6d  ml/vf/target_hw/results/train_val_loss.png
```

## Evidências copiadas para doc/ml_spec/evidencias/
| Arquivo | Origem | sha256 |
|---|---|---|
| export_v18.log | /tmp/claude-1000/-home-physicsofsemiconductors-Projetos-VentiSoC-ml-af-target-hw/a244eb03-4b47-4ffd-82f6-0bbea6bd10f7/scratchpad/export_v18.log (2026-11-21 01:19) | eec8cdffe31a2a4442191a1b9a9d3cd424e16bd85eaaee22a362b2f8b6444414 |
| seed_sweep_raw.txt, seed_sweep_tables.txt | extraídos por scripts/extract_seed_sweep*.py de ~/.claude/projects/-home-physicsofsemiconductors-Projetos-VentiSoC-ml-af-target-hw/ae7c9a0b-8c90-43c6-8750-8019cd159626.jsonl | ver MANIFEST abaixo |

## FA — valores INT8 v18
| Valor | Origem | Chave |
|---|---|---|
| INT8: G-Mean 89,00 / Se 93,08 / Sp 85,10 / F1 86,43 / AUC 95,66 | evidencias/export_v18.log | linha `[ASIC INT8   ]` |
| FP32 (mesma execução): 89,07 / 93,16 / 85,17 / 86,52 / 95,64 | idem | linha `[PyTorch FP32]` |
| Concordância de decisão FP32×INT8: 99,53 % | idem | linha `[Concordância de decisão]` |
| 6638 logits idênticos PyTorch×NumPy bit-true | idem | `[Golden Cross-Check]` |
| SHIFT 7/7/6, Scale_X 0,052807, clip ±6,7064, B_FC −1991, hash 4EBF3FF6 | idem | passos 2–4 |
| τ = +0,1495, prob. 0,5373 | idem | `[Threshold Clínico]` |
| Spec af_spec.tex rev. 1.5, Tab. Classification Metrics: FP32 88,37 / 95,64 / 89,07 / 86,52 / 93,16 / 85,17 e 2477/590/3389/182; faixa de logit [−8,02; +8,88], P01 −6,99, P99 +4,63; sem offset 88,88 (94,4/83,7); limiar prob. 0,537, τ +0,1495; época 61 | ml/af/target_hw/metrics/v18_DualLead_ApplesToApples/medical_metrics.txt; training_history.json `best_epoch` | l. 4–12; chave |
| Idem, coluna INT8: G-Mean 89,00, Se 93,08, Sp 85,10, F1 86,43, AUC 95,66; concordância 99,53 % | evidencias/export_v18.log | linhas `[ASIC INT8   ]`, `[Concordância de decisão]` |
| Idem, INT8: acurácia 88,29 e TP/FP/TN/FN 2475/593/3386/184 (**calculados**: o export não os imprime e não grava os logits) | dados/af_int8_v18_metricas.txt ← scripts/af_int8_v18_metricas.py (bit_true_forward com staging/v18/afib_params.svh, scale_x recalculado 0,05280653 = svh; reproduz G/Se/Sp/F1 do log) | linhas `INT8 acc=…`, `INT8 TP=…` |
| Tag `v18_DualLead_ApplesToApples` | hw/af_soc_v18/rtl/afib_params.svh l. 17; staging/v18/tb_vectors/manifest.json l. 3 | — |
| Figura learning_curves.png do spec = a do v18 (sha256 401e46cbeaef5c81f9fab0bdc200f8d503e05874e5262fbc15cab4677488985b; cópia byte a byte) | ml/af/target_hw/metrics/v18_DualLead_ApplesToApples/learning_curves.png → doc/hw_docs/spec_af/learning_curves.png | sha256 conferido nos dois |

## FA — varredura de sementes
| Valor | Origem | Chave |
|---|---|---|
| Escores de validação por semente (OFF: 87,41 / 95,67 / 83,28 / 92,69; ON s42: 91,14) | dados/af_seed_sweep.csv ← jsonl l. 791 | colunas escore_val |
| ON s7/s1/s2 PARCIAIS: 95,92 (ép. 23) / 73,68 (ép. 28) / 92,24 (ép. 28) | jsonl l. 694, 791 | idem |
| Teste ON por semente: G 89,42 (s42, harness) / 86,91 (s7) / 88,24 (s1) / 87,88 (s2); média ± dp (s42 train.py, 7, 1, 2) 88,03 ± 0,78 | jsonl l. 889 | linhas seedNN |
| Escore de validação v18 = 90,32 (ép. 61), v18b = 86,36 (ép. 65) | metrics/v18*/training_history.json | `val_score`, `best_epoch` |

## MANIFEST (doc/ml_spec, 2026-11-21)
```
eec8cdffe31a2a4442191a1b9a9d3cd424e16bd85eaaee22a362b2f8b6444414  evidencias/export_v18.log
cc017f8468a90c35e8e9a3d9d421ec54ac6e2cda0deeb106bd421d669de6dd06  evidencias/seed_sweep_raw.txt
902f0ef0992632bc967738578ab54b50803e6abf9031eb01f8d8d8b1d1e5f8af  evidencias/seed_sweep_tables.txt
70b2d8ac47ccbb8a2682fbfb93efd5870d27ca6d3e84b89ee7197865eae9d136  dados/af_seed_sweep.csv  (atualizado 2026-11-21: comentário do cabeçalho corrigido de --rmode indep para --rmode sym, conforme jsonl l. 730)
6d66a1fd2870c391dd40834bd406550448c79045785d54c6c18fed4ebc9f6e09  dados/tcc_label_audit.csv
28a90affdb75bf9ab30dff17a5e87fc1052cff30a235becacde225c7bea8cd3c  scripts/audit_tcc_labels.py
45b9952d7f4c42ab4bd3e2bd25b809ae07e00da9d01f2bb6adf894a8c03cfe1c  scripts/extract_seed_sweep.py
f0b4f47c1a5eeeecc1585adfe0bd1f39ba3ea0ab4f6eb9b293c5169f28d69632  scripts/extract_seed_sweep_tables.py
2c84e32f874e8128c22315a0ce399275fccd971d5a5b713c0b9a809fd4fa2bbd  tcc_bib_migracao.bib
59af62f7701e1184bf25e9f07890484196584afc76ee5db8f39c3162298cf89b  analises/v17_reexport/export_v17.log
899c673fdf8759b56a71134c8a583fb04351ce2433879318acf6d1dc934e6e90  analises/v17_reexport/afib_params.svh  (= git show 829c73a:hw/af/frontend/rtl/afib_params.svh)
09cd8d63bb8731197325ce4ad801e81f6deb70c8f3caf425f8c78d8e887b154b  analises/v17b_reexport/export_v17b.log
113a2ec7d620d75129356957bec2e88422147429ca706ea03a74b7caf03e5562  analises/v17b_reexport/afib_params.svh  (= ml/af/target_hw/src/afib_params.svh)
6360b630fc45f6a827475deba6a16796e4c0aee70cefa14a75436686693860b6  scripts/af_iteracoes_metricas.py
8f332e57cc8e80e82fae35a3b0509ee395ccfd5ed84ad20a743d789c9025d237  dados/af_iteracoes.csv
c5a0bd898b6fb8c0eb20181ea7cc371bdf87b04292b71279d40b3f0060ab92be  scripts/af_fc_por_paciente.py
f3e2241285491e1f33e1b7f8ef677decff30b9d6bde0b8b65000226f147efccb  dados/af_fc_por_paciente.csv
819beb5dff0c1f20e189fcf3c6e315f3f26ce9d2aaf6b30f7769dcb98bf10f41  scripts/af_avalia_checkpoints.py
aadfd9252b40e92a183e7b82e8e12629122f61730feb1401edafe287936823c6  dados/af_avalia_checkpoints.txt
5babbed26bcfe77ae047c0e40796164e07f1cfead8a89ea86838435716039f6a  evidencias/v17_original_afib_params_53afa85.svh  (= git show 53afa85:ml/af/target_hw/weights/quantized_weights/afib_params.svh)
bd5f961b231fb6dd4f66089606abf53ac73694bd02569f184046330aba19b428  scripts/af_int8_v18_confere.py  (Cap. 6; só lê arquivos)
d23c5031556bf30e81dff1ca565a373ce97bbae1068a5bb027e691835d26ff62  dados/af_int8_v18_confere.txt  (= python3 -I scripts/af_int8_v18_confere.py, da raiz)
638fd1aa64a04453e4148f58cc1ff04af3632cf1395e628802de8b1f4c2827ce  scripts/af_int8_v18_metricas.py  (item 2: acurácia e TP/FP/TN/FN do INT8; usa ml/af/target_hw/src via o ambiente conda spyder-env, que tem wfdb; `python -B`, da raiz)
3c3218b4e7b62ed0824c5d62fc67c082dfab3067206df4b7d0df1bd7861ab234  dados/af_int8_v18_metricas.txt  (= saída do script acima; sanidade OK: 89,00/93,08/85,10/86,43)
7eb6b9cd44b10579f4b9e7ca45639dc18274f701ab1abb0d0d2440dd34e635bc  scripts/cache_vcs_rodadas.sh  (pendência 1 do §8: comandos das rodadas; S e R no topo)
a605ef941104b2f99056e290b1d5cfad1a038fb8a43858773d51fd8cbbef8243  scripts/cache_vcs_compara.py  (só lê arquivos)
ae052b4d76cef09e9d9efb5c236210434b2a9ac90c55f778170bc912e76435f0  dados/cache_vcs_compara.txt  (= python3 -I -B scripts/cache_vcs_compara.py, da raiz; todas as conferências OK)
d8e3d00fb7d43ac7e99f4eaf0ece81554d20413a6ba4ffd686d914129ec32cbe  evidencias/cache_vcs/SHA256SUMS  (368 arquivos de fe_rerun, soc_rerun, n1, n2, n0, n0c)
```

## Capítulo 1 — capitulos/01_protocolo.tex
| Valor/afirmação no texto | Origem | Linha/chave |
|---|---|---|
| FA: 921 parâmetros | ml/af/target_hw/src/train.py | `assert total_params == 921` em `main()` |
| FA: separação 15/3/5 por paciente | ml/af/target_hw/src/dsp_pipeline.py | `TEST_RECORDS`, `VAL_RECORDS`, `TRAIN_RECORDS` |
| FA: seleção na validação | ml/af/target_hw/src/train.py | `EarlyStopping(val_clinical_score, ...)`, `find_optimal_threshold_on_val` |
| FV baseline_leakage: aleatória por janela, 80/20 | ml/vf/baseline_leakage/src/model_replicated.py | `train_test_split(..., test_size=0.2, ...)` no ramo `else` de `main()` |
| FV baseline/baseline_leakage: 32 épocas fixas, teste como `validation_data` | ml/vf/baseline/src/train.py; model_replicated.py | `--epochs` default 32; `model.fit(..., validation_data=(X_test, y_test))` |
| FV target_hw: seleção no teste | ml/vf/target_hw/src/model.py | `evaluate(model, test_loader, ...)` no laço; `scheduler.step(val_loss)`; `torch.save` quando `val_loss` melhora |
| FV target_hw_v2: pré-registro, validação cruzada agrupada | ml/vf/target_hw_v2/PROTOCOLO.md | §5, §7 (estado "rascunho" em 2026-11-21) |
| MITDB 201 e 202 = mesmo paciente | https://physionet.org/content/mitdb/1.0.0/ (lido 2026-11-21) | "Records 201 and 202 originate from the same subject" |
| AFDB/VFDB/CUDB: "recordings of (human) subjects" | páginas PhysioNet afdb, vfdb, cudb 1.0.0 (lidas 2026-11-21) | descrição |
| τ incorporado como −τ em B_FC; decisão z ≥ 0 | doc/hw_docs/spec_af/af_spec.tex | Seção "Quantization Scheme" (l. 244–257) |
| "especificidade_Normal" = recall da classe normal | ml/vf/target_hw/src/model.py | `"especificidade_Normal": report_dict['Normal']['recall']` |

## Capítulo 2 — capitulos/02_fa_referencia.tex
Fonte de todos os números do artigo: ref/ml_models/af/AFibri-Net_A_Lightweight_Convolution_Neural_Network_Based_Atrial_Fibrillation_Detector.pdf. Página do periódico = 4961 + página do PDF (texto extraído com `pdftotext -layout`).
| Valor no texto | Local no artigo |
|---|---|
| 54 modelos; CL 3/4/5; filtros 8–128; ReLU/LReLU/ELU; kernel 3×1/4×1; 5/10/30 s | Contribuições, p. 4964; resumo, p. 4962 |
| Reamostragem a 300 amostras/s; janelas sem sobreposição | Seç. II, p. 4965 |
| Normalização mínimo-máximo, Eq. (2) | p. 4966 |
| MaxPool 3; densas 32/16/8 (Fig. 1); sigmoide; dropout 0,3; BCE; Adam 0,001, decaimento 1e-6; lote 32 | p. 4965; Alg. 1, p. 4966 |
| "5 DLs and 6 DLs are used" em alguns modelos | Seç. IV-A, p. 4967 |
| Bases de treino ADB, AFDB, SAD, NSRDB, CPSC 2018, INCART | Seç. III, p. 4966 |
| "tested by using 20% of the ECG segments ..." | Seç. IV-A, p. 4967 |
| 3 CL ELU 4×1 5 s: Acc 99,44 %, 0,74 MB | Seç. IV-A, p. 4967 |
| 5 CL ELU 4×1 5 s: Acc 99,84 %, 3,14 MB | Seç. IV-A, p. 4968; conclusão, p. 4972 |
| AFDB 5 s, 5 CL LReLU 3×1: Se 99,26, Sp 95,30 | Seç. IV-B, p. 4969 |
| INCART 5 s: Acc 99,97, Se 99,95, Sp 99,98 | resumo, p. 4962; Seç. IV-D, p. 4970 |
| LTAF 5 s ELU 4×1: Sp 99,90, Se 89,96, Acc 93,88 | Seç. IV-C, p. 4969 |
| PCC 2017 5 s: Sp 99,99, Se 93,49, Acc 95,80 | Seç. IV-C, p. 4969 |
| Segmentos LTAF/PCC "manually visualized to include only the clean ECG segments" | Seç. IV-C, p. 4969 |
| ADB por registro (201, 202, 203, 210, 217, 219, 221, 222): Acc 88,03 / 87,92 / 81,92 (30/10/5 s); não-FA 98,32 / 97,51 / 91,21 | Seç. IV-C, pp. 4969–4970 |

| Valor do lado target_hw | Origem |
|---|---|
| AFDB, ECG1; ECG2 do treino | ml/af/target_hw/src/dsp_pipeline.py (`channel`), train.py (`Protocol.USE_AUX_LEAD`) |
| 60 Hz, 25 s, 1500 amostras, z-score | dsp_pipeline.py `preprocess_ecg_segment`; train.py `Config.TARGET_FS`, `WINDOW_SEC` |
| 3 conv 4/8/16, kernel 5, GAP, Linear(16,1), 921 parâmetros | ml/af/target_hw/src/model.py |
| 836 pesos INT8 | doc/hw_docs/spec_af/af_spec.tex, Tab. Topology (linha "Total") |

## Capítulo 1 — revisão de 2026-11-21 (acréscimos)
| Valor/afirmação | Origem | Linha/chave |
|---|---|---|
| Tabela de bases: AFDB 23 registros, 15/3/5; ECG2 dos 15 de treino | ml/af/target_hw/src/dsp_pipeline.py | `VALID_AFDB_RECORDS`, `TRAIN/VAL/TEST_RECORDS`, `fetch_auxiliary_lead_train_data` |
| NSRDB 18 registros locais, sem uso | ml/af/target_hw/data/nsrdb-1.0.0 (18 `.dat`); `grep nsrdb ml/af/target_hw/src/*.py` vazio | — |
| FV baseline_leakage: MITDB 100,101,105,106,108; CUDB cu01,02,05,06; NSTDB bw, ma | ml/vf/baseline_leakage/src/model_replicated.py | `norm_patients`, `vf_patients`, `noise_patients` |
| FV baseline: 3/2 MITDB, 2/2 CUDB, bw/ma | ml/vf/baseline/src/train.py | `train_n, train_v, train_nz`, `test_n, test_v, test_nz` |
| FV target_hw: MITDB 11/4, CUDB 8/4, NSTDB bw+em/ma | ml/vf/target_hw/src/model.py | `train_*_records`, `test_*_records` |
| TCC Apêndice A: MITDB 12/4, CUDB 8/4, NSTDB bw+em/ma | TCC_MAIN | l. 1443–1449 |
| target_hw_v2 (proposta): VFDB 22, CUDB 35, MITDB 48 (47 pacientes), NSTDB bw/em/ma como ruído somado | ml/vf/target_hw_v2/PROTOCOLO.md | §2, §3, §4.3 |
| VFDB baixada em ml/vf/baseline/data/vfdb, não lida pelos scripts de treino | ml/vf/baseline/src/download_data.py (baixa); train.py lê via `pn_dir` (streaming) de mitdb/cudb/nstdb | — |
| baseline/baseline_leakage sem iterações | `git log --follow`: primeiro commit ce0c0aa (2026-10-02); diff ce0c0aa→HEAD só muda nomes/comentários; `metrics_report_paper.txt` idêntico ao `relatorio_metricas_artigo.txt` de ce0c0aa (`cmp`) | — |
| FV target_hw: três versões do script, mesmos registros de teste, todas com seleção no teste | TCC_MAIN Apêndice A (l. 1449, 1534); hw/vf/frontend/ref_model/train_cnn_vf.py (l. 259–261); ml/vf/target_hw/src/model.py | listas `test_*_records`; `evaluate(model, test_loader, ...)` |
| 32 épocas / lote 32 = padrão dos argumentos; artigo não informa | ml/vf/baseline/src/train.py, model_replicated.py (`--epochs` 32, `--batch_size` 32); busca por "epoch"/"batch" no texto do PDF de FV sem ocorrências | — |
| AUC não calculada nos scripts de FV | `grep -i auc ml/vf/*/src/*.py hw/vf/frontend/ref_model/*.py` sem ocorrências | — |
| AUC FV-vs-resto (softmax) pré-registrada | ml/vf/target_hw_v2/PROTOCOLO.md | §6, l. 102 |
| Teste FA avaliado em 4 sementes às 20:26Z, antes do v18b (20:41Z) | dados/af_seed_sweep.csv ← jsonl l. 889; metrics/v18b_*/medical_metrics.txt (jsonl l. 967, 20:41:45Z) | — |

## Capítulo 2 — acréscimo (acurácia × prevalência)
| Valor | Origem |
|---|---|
| Tab. V do artigo (segmentos de 5 s por base) | dados/afibri_tabela_V.csv (transcrição manual da imagem, p. 4967) |
| Tab. XII do artigo (TS/TP por registro) | dados/afibri_tabela_XII.csv (transcrição manual da imagem a 300 dpi, p. 4970) |
| Frações de FA 0,623 / 0,982 / 0,620 / 0,430; Acc agregada 87,89; G-Mean agregado 89,53; média por registro 82,89 (FA 5 s); G-Mean derivados 97,26 / 94,80 | dados/afibri_proporcoes.txt ← scripts/afibri_proporcoes.py |
| Acc v18 reponderada 90,15 / 93,02 / 90,13 / 88,61 / 88,37 | dados/v18_acc_por_prevalencia.txt ← scripts/v18_acc_por_prevalencia.py (Se 93,16 / Sp 85,17 de metrics/v18_DualLead_ApplesToApples/medical_metrics.txt) |
| Fração de FA no teste v18 = 2659/6638 | train_v18.log ("Auditoria [Test]: AFib 2659 ... Normal 3979") |
| LTAF: 8300 segmentos de 5 s usados | artigo, Seç. IV-C, p. 4969 |

## Capítulo 3 — capitulos/03_fa_scripts.tex
| Valor/afirmação | Origem |
|---|---|
| Estado dos scripts (M/N) | `git status --short ml/af/target_hw/src` em 2026-11-21; commit 829c73a |
| Commit de versionamento: `e12525a3a5ea22558368f0539fc89a6354f81382` (tag `af-v18`, branch `fpga-af-v18`) | `git rev-parse af-v18^{commit}`; hashes conferidos com `git show e12525a:<arquivo> \| sha256sum` (2026-11-21) |
| `train.py` no commit: SHA-256 b19b84ae648ef09dbfdc59ff1e54f274facbc82cf64ee127caa87de37dbec28d (configuração do v18); com `VERSION_TAG`→v18b e `RATE_RESAMPLE_PROB`→0.0 reaplicados, volta a c1b066759f337fb1 (estado lido) | `git show e12525a:ml/af/target_hw/src/train.py`, `sed` das duas linhas e `sha256sum` (2026-11-21) |
| SHA-256 completos dos scripts | `sha256sum ml/af/target_hw/src/*.py src/afib_export_ext/*` (2026-11-21): afib_golden 12a1d99e9d502054ead69f4b65aa7f998736956f6f99c14ee74af0f0d96c242f; dsp_pipeline f927e781d69d328622a7c4165e8ceb32c2b45cde8825362a87b668c6d4438934; export_ecg_vectors 43196f12005e9a338249416b4df87788efd4fd3e5b73a0e190fbb0e679f11835; export_weights d60efdb153c42b9638aced0acf28ddb18dea3b1165131f9e563d7eb3440f2f51; model 66ab72a5fa152ea41b37038dce6f86e2798dc19b48cfba0dd6fb44624797293d; train c1b066759f337fb12de56e2145f67fd9afbedbb67b3e82a41dadb37d8e6ac413; afib_ref_model.c 8c3791fcc663ec216c8a877549264ae2ddd65b5cd438e501048e56b08fcee013; afib_ref_pkg.sv d282500cbefce29a4d6f6b0667cedb0933654996e8fda3a4842075bff9a886c6; sched_model 16edfa3f49e017a70c9861d6d8d595369dd9e948d72a898a2d550a135bb02b5c; selftest d8f5a0cab93cc239269308ef0a5c37ac27207a8235603758660e112c9d45ace1 |
| SHA-256 completos dos artefatos | v17b .pth 198b0efcc41c451b83c5de7708c630cc9504aea72944ac2348b3e292efa1d6c1; v18b .pth 1b1388228fd4eccf04679d37ff3fc5335f92a233476051d327d3663011759263; v18 .pth 3e9f58c3cc4633e8bc0f7312b519d9e69b7845af9947eaeeb02c9848a1c654a2; staging/v18/afib_params.svh 798fb3188a2207b0067e9a2d0eb25b5ab8bf069392a9193322f05f0e936157a9; afib_params.h ff17a8ff351465824d12033afce6fb09429c99586809e3ecec30ed8a0435ab02; tb_vectors/manifest.json 0e21c328d00d384a4aebd9e5e9e93151c5c6344fc04dbe5eb5a3238a1b8d7f25 |
| Ambiente: torch 2.12.1, numpy 2.5.4, scipy 1.18.1, wfdb 4.3.1, sklearn 1.9.0 | `spyder-env/bin/python -c "import ..."` (2026-11-21); "CPU only" registrado na memória do projeto e no transcript ae7c9a0b |
| Argumentos e padrões de export_weights (`--version-tag`, `--out-dir`, 32, 16; VERSION_TAG v17b) | src/export_weights.py, `main()` e constante `VERSION_TAG` |
| Argumentos de export_ecg_vectors (`--svh`, `--tb-vectors`, `--out`, `-n 32`, `--n-sim 4`, `--seed 2026`) | src/export_ecg_vectors.py, `main()` |
| selftest `--sets 4 --windows 24` | src/afib_export_ext/selftest_afib_golden.py, l. 85–86 |
| Limites de janelas 800/800/1000 | src/dsp_pipeline.py, `fetch_inter_patient_data` |
| Paciência 20, MIN_DELTA 0,04, 65 épocas, semente 42 | src/train.py, `Config` |
| 2048 janelas de calibração, semente 42; P99,95 | src/export_weights.py, `main()` |
| Comando do treino v18 (4 threads) | transcript ae7c9a0b, jsonl l. 730 (2026-11-20T19:43:26Z) |
| sed para v18b (VERSION_TAG, RATE_RESAMPLE_PROB 0,5→0,0) e treino v18b (8 threads) | transcript ae7c9a0b, jsonl l. 925 (20:29:32Z) |
| Edições posteriores ao v18 só em docstring | transcript ae7c9a0b, jsonl l. 894, 896, 987, 989 |
| Comando do export v18 inferido | caminhos em evidencias/export_v18.log (passos 1 e 4) |
| export_weights.py mtime 2026-11-21 01:17; export_v18.log 01:19 | `ls -la` (horário local) |
| Harness s42 91,14 × train.py 90,32 | dados/af_seed_sweep.csv |

## Capítulo 3 — ajustes de 2026-11-21
| Valor/afirmação | Origem |
|---|---|
| Comando do export v18: `export_weights.py --version-tag v18_DualLead_ApplesToApples --out-dir ml/af/target_hw/staging/v18` | sw/af_v18/reports/conformidade.md, l. 4–5 (sha256 b84a064459ea93887faa7b7695df1704722d3ce8d79eeaeb1d687ccc7dcdc0ca) |
| Saída do export v18 (fase 1) | sw/af_v18/reports/local_logs/phase1_export_weights_v18.log (sha256 5a00b884f81f02379450bd862bc8bf7fa4c59f054387661d1055dcb18206fcac); conteúdo igual a evidencias/export_v18.log exceto o prefixo de caminho `<VentiSoC>` (diff: 2 linhas) |
| Script executado = ml/af/target_hw/src/export_weights.py | caminho dos pesos no log (passo 1: `<VentiSoC>/ml/af/target_hw/weights/...`) + `weights_path = join(current_dir, "..", "weights", ...)` em export_weights.py `main()` |
| Cópias hw/af/frontend/afib_export_ext/export_weights.py e hw/af_soc_v18/afib_export_ext/export_weights.py: sha256 5200c9798e608bd8753e3f81f23d4efd8d4f78afb5e6c82d1d818b8c79eb0b3b | `find . -name export_weights.py -exec sha256sum` |
| Export sem argumentos após o patch: 582/582 arquivos idênticos | sw/af_v18/reports/README_reports.md, l. 10 (sha256 af4f52b6e502e151c386377425cb8c78c973331aa8cb59e2f158cf906d007700); **reconferido em 2026-11-21 (Cap. 6): o arquivo foi reescrito pela sessão do FPGA, sha256 0b35f5cda787b3c4ad5b4632f84717b4505616c768a1bbc51d2bb72d3fd87071, e a afirmação está na l. 13**; local_logs/phase1_export_weights_default.log (sha256 75406046bddefc505ae721a7b65d11a54ab5527e7790a057e2f26d8f18442ded) |
| Regressão UVM com pesos v18: 57/57 PASS; 48/48 janelas | sw/af_v18/reports/README_reports.md, tabela "Validado localmente", fase 2 (na versão 0b35f5cd…: l. 15) |
| Comando exato de export_ecg_vectors não registrado | sw/af_v18/reports/local_logs/phase4_export_ecg_vectors.log (só saída); sw/af_v18/README.md l. 168 (só menciona o script) |

## Capítulo 4 — capitulos/04_fa_modelo.tex
| Valor/afirmação | Origem |
|---|---|
| 23 registros com sinal; 00735 e 03665 sem `.dat` | src/dsp_pipeline.py, `VALID_AFDB_RECORDS` e comentário |
| Rótulos `(AFIB`→1, `(N`→0, demais excluídos; janelas puras de 25 s sem sobreposição; limite 800/800/1000 por `np.linspace`; rejeição NaN / std ≤ 1e-5 | src/dsp_pipeline.py, `extract_windows_from_records`, `fetch_inter_patient_data` |
| Janelas por paciente (Tab. 4.1) | ml/af/target_hw/train_v18.log, l. 4–31 |
| Totais 14 730 (7130/7600), 2698 (298/2400), 6638 (2659/3979); ECG2 14 730 | train_v18.log, l. 34–35, 40–41, 46–47, 71–72 |
| Divisão fixa desde v09 | src/dsp_pipeline.py, comentário de `TEST_RECORDS` |
| 04043: 243 de 298 janelas de FA da validação (82 %) | Tab. 4.1 (243/298 = 0,815) |
| Escore S = 0,7·G_s + 0,3·AUC; paciência 20; MIN_DELTA 0,04; 65 épocas | src/train.py, `main()` e `Config` |
| Melhor época 61, S = 90,32 | metrics/v18_DualLead_ApplesToApples/training_history.json (`best_epoch`, max `val_score`) |
| Grade de 261 τ em [−0,65; 0,65]; σ 0,45; objetivo com 0,025 / 0,06 / 0,08; encolhimento 0,65 | src/train.py, `find_optimal_threshold_on_val` (l. 1019–1028) e `Config.CALIB_*` |
| τ = +0,1495, prob. 0,537 | metrics/v18_.../medical_metrics.txt; evidencias/export_v18.log |
| Cadeia de sinal (PA 0,5 Hz ord. 4; PB 28 Hz ord. 4; filtfilt; resample FFT; z-score; std ≤ 1e-6 → zero) | src/dsp_pipeline.py, `butter_highpass_filter`, `butter_lowpass_filter`, `preprocess_ecg_segment` |
| scale_x = 0,052807 | evidencias/export_v18.log, `[Quantização Entrada]` |
| v04: TARGET_FS 300, WINDOW_SEC 5 | doc/ml_docs/af_training_rca/AF-ML-RCA-003_dataset_imbalance_patient_coverage.md |
| "sosfilt e filtfilt não são intercambiáveis"; host armazena a janela completa | doc/hw_docs/spec_af/af_spec.tex, Seção Host–ASIC Partitioning (l. 146–161) |
| Blocos nulos de 10,24 s em 04043, 08405, 08434 | docstring de src/dsp_pipeline.py |
| Auditoria (planos/picos) | train_v18.log, l. 36–38, 42–44, 48–50 |
| Parâmetros por camada 24+8 / 168+16 / 656+32 / 17 = 921; 836 W INT8, 29 B INT21, 3 shifts | src/model.py; af_spec.tex, Tab. Network Topology (l. 199–206) |
| MAC mínimo (2/0/1) 30 000 / 79 680 / 105 600 / 16 = 215 296; tensor = executado pelo RTL (2/2/2, spec rev. 1.4) 30 000 / 80 000 / 106 240 / 16 = 216 256 | af_spec.tex, Tab. Workload (l. 175–176) e Tab. Cycle Budget; conferido por cálculo |
| v18 não altera model.py nem Config | docstring de src/train.py, classe `Protocol` ("None of the Config hyperparameters ... nor model.py are modified") |
| Perda, pesos de classe 1,007/0,994, AdamW β, wd, SAM ρ, LR, warmup, cosseno, clip, lote 64, 230 passos, EMA 1,25 / 0,99759, BN exato, amostragem n^−0,5, ECG2, augmentation (probabilidades), dropout 0,22, avaliação apples-to-apples, semente 42 | src/train.py (`Config`, `Protocol`, `CalibratedMedicalKLLoss`, `build_decoupled_optimizer_and_scheduler`, `train_one_epoch_sam`, `apply_data_augmentation`, `apply_rate_resampling`, `patient_balanced_weights`, `evaluate_split`); train_v18.log l. 52 (pesos), l. 79 (EMA); 230 = 14 730 // 64 |
| 4 threads no v18 | transcript ae7c9a0b, jsonl l. 730 |

## Capítulo 5 — capitulos/05_fa_iteracoes.tex
| Valor/afirmação | Origem |
|---|---|
| Transições v1→v04, mudanças e problemas declarados | doc/ml_docs/af_training_rca/AF-ML-RCA-001/002/003 (§1–4) |
| "100 % de sensibilidade" do v02 sem relatório | RCA-002 §1; `ls metrics/v02_inter` (só 2 PNG) |
| 3 × 4 pacientes; `08431` | RCA-003 §2–3 e nota de tradução |
| Métricas v03–v18 (Acc, Se, Sp, F1, AUC, G-Mean, limiar, matriz, nº de janelas); G-Mean calculado | dados/af_iteracoes.csv ← scripts/af_iteracoes_metricas.py (confere com a matriz e com doc/ml_docs/af_training_rca/README.md) |
| Teste fixo desde v09 | src/dsp_pipeline.py, comentário de `TEST_RECORDS` |
| Relato do autor sobre v17/v17b/back-end | mensagem do autor, 2026-11-21 (citado como "relato do autor, 2026-11-18") |
| Métricas "v17" de 2026-11-17 (88,43 …; τ +0,2697; 2551/736/3243/108) | `git show 829c73a:doc/ml_docs/af_training_rca/README.md` l. 54; `git show 829c73a:ml/af/target_hw/src/train.py` l. 23–25; `git show 53afa85:doc/hw_docs/spec_af/af_spec.tex` l. 213–237 |
| v17b reproduz (mesma matriz) | metrics/v17b_TapeOutCandidate/medical_metrics.txt |
| f000f513 = blob do commit 53afa85 | `git show 53afa85:ml/af/target_hw/weights/v17_…/afib_golden_model.pth | sha256sum` |
| Reexport v17 → svh idêntico ao HEAD (772D2AC1, τ +0,2405); FP32 69,43/56,26/85,67/82,85; INT8 69,37/56,53/85,12/82,78; concordância 98,96 % | analises/v17_reexport/export_v17.log; `diff` com `git show 829c73a:hw/af/frontend/rtl/afib_params.svh` (sem diferenças). Comando: `export_weights.py --version-tag v17_TapeOutCandidate_SAM_CleanDSP_60HzASIC --out-dir doc/ml_spec/analises/v17_reexport` (2026-11-21, autorizado pelo autor) |
| Reexport v17b → svh idêntico a src/ (942D22C3, τ +0,2697); FP32 88,43/95,94/81,50/97,08; INT8 89,13/95,83/82,91/97,08; concordância 98,96 % | analises/v17b_reexport/export_v17b.log |
| README raiz l. 307 (τ 0,2405 × 0,2697) | `git show 829c73a:README.md` l. 307 |
| dsp_pipeline mudou só em refatoração desde 829c73a | `git diff 829c73a -- ml/af/target_hw/src/dsp_pipeline.py` (ids, canal, constantes de divisão, ECG2) |
| v17b, v18b, v18 no protocolo v18 (perda/Acc/BalAcc/AUC treino/val/teste z≥0; τ; tabelas por paciente) | dados/af_avalia_checkpoints.txt ← scripts/af_avalia_checkpoints.py (controle: v18 e v18b idênticos a metrics/*/medical_metrics.txt) |
| 04043: 243/298 FA, 800/2400 N da validação | train_v18.log l. 4–31 (Tab. 4.1) |
| FC por paciente e classe; treino Normal 67 (58–84; 04908 101), FA 91 (65–118) | dados/af_fc_por_paciente.csv ← scripts/af_fc_por_paciente.py (QRS `.qrs` lido via `pn_dir='afdb'`); agregação ponderada calculada na sessão |
| `.qrs` automático, não corrigido; `.qrsc` só 05091 e 07859 | https://physionet.org/content/afdb/1.0.0/ (lido 2026-11-21) |
| "tachycardic sinus" 06995 veio de `find_peaks` | transcript ae7c9a0b l. 468 (comando) e saída seguinte |
| Ablação do harness (seed 42): base 76,28 … l2fbalrs 91,14; perdas e Sp 04043 | evidencias/seed_sweep_tables.txt, resumos das l. 647 e 791 |
| Harness sorteia número extra por lote | transcript l. 715 |
| Inversão temporal/reamostragem condicionada "prejudiciais": não estão nos resumos | memória afib-v18-training-findings; ausentes de evidencias/seed_sweep_tables.txt |
| Varredura de sementes; média OFF 89,76; teste ON 88,03 ± 0,78 (pop.) / 0,89 (amostral) | dados/af_seed_sweep.csv; média/desvio calculados na sessão (`statistics.pstdev/stdev`) |
| Cronologia: 19:33:50 (l. 650), 19:43:22 (l. 729), 20:22 (mtime metrics/v18 17:22 −03), 20:26:17 (l. 889), 20:29:30 (l. 924–925), 20:41 (mtime metrics/v18b) | transcript ae7c9a0b; `ls --time-style=full-iso metrics/v18*/medical_metrics.txt` |
| "89,0 de média contra 89,8 sem ela" | transcript l. 924 (raciocínio da sessão); pareceres do revisor l. 699 e 922 criptografados |
| Critério da escolha do v18 = correção da divergência entre curvas de treino e validação apontada pelo orientador no v17/v17b; decisão com o teste já consultado; regra multi-semente só como registro histórico | decisão do autor, 2026-11-21 (mensagem nesta sessão f7b9e944); substitui a instrução de 828dc969 l. 6 |
| v18 × v18b: perda val 0,2836/0,4738; AUC val 97,30/96,26; 04043 Sp 66,00/14,38; teste G-Mean 89,07/86,21 | metrics/v18*/medical_metrics.txt |
| Teste externo pendente (LTAFDB/NSRDB, modelo congelado) | lacunas.md, seção "Teste externo do v18 congelado" |

## Pendência de hardware — latência (atualização de 2026-11-21)
| Valor/afirmação | Origem |
|---|---|
| Causa dos +995 ciclos: flush 2/2/2 no RTL × 2/0/1 no spec; núcleo 240 920 = 239 925 + 995; extras 3 + 336 + 656; bit-exato; SVA F17 usa `MAX_EOW_CYC` | sw/af_v18/reports/divergencia_latencia.md (sha256 85811bb8d78174c3017b0a015a5e825931df35a92cadabcf590d482925ea66af) |
| `FLUSH_CYCLES = PAD` (l. 85) | hw/af/frontend/rtl/afib_pkg.sv = sw/af_v18/rtl/afib/afib_pkg.sv (sha256 0e63a0236276a48122a54a0858070aeb3a3f5d9f2aed69562ae1f1fd8df6d55a) |
| Spec rev. 1.3 pedia 2/0/1 (rev. 1.4, 2026-11-21: 2/2/2; linhas citadas são da rev. 1.3) | doc/hw_docs/spec_af/af_spec.tex l. 104 ("minimal trailing flush (2/0/1)"), l. 625 (`sec:flush`), l. 732 (F9) |
| Decisão B (spec → 2/2/2): Cycle Budget 240 920, fim de janela 2544; 240 920/2544 e 239 925/1549 (`--flush 2,0,1`) reproduzidos por `sched_model.py`; 2575 = 31 + 2544 | commits `c54bdd7` (spec) e `c4aa79d` (sched_model); `scripts/cycles_reconcile.py`; `hw/af/backend/scripts/gls/tb_gls.sv` (`t_last`) |

## Capítulo 5 — revisão de 2026-11-21 (acréscimos)
| Valor/afirmação | Origem |
|---|---|
| Tab. 5.x (`ml:tab:fa_gap`): v17b 0,0585/1,7394 (dif. 1,68), AUC 99,83/78,93; v18b 0,1112/0,4738 (0,36), 99,62/96,26; v18 0,1219/0,2836 (0,16), 99,52/97,30 | dados/af_avalia_checkpoints.txt (v17b); metrics/v18*/medical_metrics.txt, bloco "Golden epoch" |
| Diferença val − treino, épocas 20–65: v18 0,162–0,362; v18b 0,363–0,623; v18 últimas 10 épocas 0,162–0,164 | metrics/v18*/training_history.json (`val_loss − train_loss`, índices 19–64), calculado na sessão |
| v17b época 60 | af_spec.tex, legenda da figura de curvas ("Epoch 60 selected", v17/v17b) |
| 1,7394/0,0585 ≈ 29,7 ("cerca de 30 vezes"); 99,83 − 78,93 = 20,9; 99,52 − 97,30 = 2,22 | cálculo sobre os valores acima |
| Export do v17 original (τ +0,2697) com corpo idêntico ao v17b (942D22C3); 86 linhas de diff contra 772D2AC1 | evidencias/v17_original_afib_params_53afa85.svh; comparação do corpo sem comentários/identidade (comando em handoff_cap5.md §1.3) |
| RTL = export original às 2026-11-17T00:38Z | transcript `~/.claude/projects/-home-physicsofsemiconductors-Projetos-VentiSoC-hw-af-frontend/6ef2b3b3-…jsonl` l. 49, 60; tool-results/b76pdphp4.txt l. 678–755 (arquivo inteiro = 5babbed2…) |
| RTL = 772D2AC1 às 2026-11-17T04:04:10Z | transcript `…-hw-af-frontend/972178a5-…jsonl` l. 49 |
| Sem transcript entre 00:43:32Z e 04:03:56Z | varredura de `~/.claude/projects/*VentiSoC*/*.jsonl` (handoff_cap5.md §1.3) |
| Datas de `weights/` = checkout | `git reflog --date=iso` (checkout fv_algorithm → main, 2026-11-17 17:02:24 −03) |

## Capítulo 1 — nota sobre linhas de transcript (2026-11-21)
| Afirmação | Origem |
|---|---|
| Linhas de transcript contadas a partir de zero | convenção deste arquivo (cabeçalho); scripts/extract_seed_sweep.py (`enumerate` sem `start`) |

## Capítulo 6 — capitulos/06_fa_int8.tex
| Valor/afirmação | Origem |
|---|---|
| τ +0,1495 (prob. 0,5373); clip ±6,7064; scale_x 0,052807; SHIFT 7/7/6; scale_out 0,056886/0,029536/0,061769; scale_gap 0,071877; B_FC −1991; acumulador observado e pior caso (Tab. `ml:tab:fa_int8_acc`); FP32/INT8/concordância do v18; 6638 logits idênticos | evidencias/export_v18.log, passos 2–5 (= sw/af_v18/reports/local_logs/phase1_export_weights_v18.log, sha256 5a00b884…) |
| **Hash do v18 = 4EBF3FF6** (SHA-256 4ebf3ff6db856f8b…) | evidencias/export_v18.log, passo 4; ml/af/target_hw/staging/v18/export_ecg_vectors.log l. 31 (sha256 41f8e00e67431eae44bf4104cf569330319bc4e509559b3a384c4098b00a4307); staging/v18/tb_vectors/manifest.json `param_sha256` |
| Passos do export (encolhimento 0,65, calibração 2048/semente 42, fold, laço ×1,15 com margem 4096, busca de SHIFT `range(max(0,c-2), min(16,c+4))`, half-LSB, clamp, GAP ≫ 6 e 64/55, B_FC com Nagel e −τ, z ≥ 0) | ml/af/target_hw/src/export_weights.py: `fold_conv_bn`, `compute_adversarial_acc_bounds`, `quantize_conv_layer_bit_true`, `simulate_asic_bit_true`, `main()`; constantes l. 86–90 (sha256 d60efdb1…, Cap. 3) |
| FP32 em prob ≥ `best_th` (≡ z ≥ τ); INT8 em `preds_hw` (z ≥ 0); AUC INT8 sobre `acc_fc * scale_acc_fc` | export_weights.py, `main()`, bloco "5. Sign-Off" |
| max\|W_l\| = 127 nas 3 convoluções (laço ×1,15 parou na 1ª tentativa); W_FC também 127 (sem laço); faixas de bias; 836 pesos, 29 biases, 7297 bits; FC pior caso [−66301, 108099], 18 bits; larguras 17/18/18; folgas 27,9×/13,5×/15,4×/9,7× | dados/af_int8_v18_confere.txt ← scripts/af_int8_v18_confere.py, lendo staging/v18/afib_params.svh (sha256 798fb318…) |
| Spec × código: SHIFT [0,15] (l. 248, 434); clip ±127 (l. 247); "no clamp required" (l. 436); prova de overflow (l. 461–471); requantização (l. 473–479); Equivalence Evidence (rev. 1.3: 78/78, parâmetros aleatórios, flush 2/0/1, 537 826; l. 895–910; a rev. 1.4 registra também a execução em 2/2/2); "repeated with the frozen afib_params.svh" (l. 912); "consumed positions only" (l. 915) | doc/hw_docs/spec_af/af_spec.tex (árvore de 2026-11-21) |
| Manifest: 48 janelas; balanceadas 16 (1,1) + 16 (0,0); fronteira 6 VN, 4 VP, 4 FP, 2 FN; consumed [1500, 498, 165]; pools [500, 166, 55]; arquivos CP | ml/af/target_hw/staging/v18/tb_vectors/manifest.json (sha256 0e21c328…); contagens em dados/af_int8_v18_confere.txt |
| Placar CP0–CP9 das 48 janelas, 0 erros; 1536 descartadas; busy 855 / 2575 | sw/af_v18/reports/local_logs/phase2_uvm_afib_golden_ecg_seed1.log l. 35–53 (sha256 bb5eefcb…); comando (l. 1) com `+AFIB_VEC_DIR=…/staging/v18/tb_vectors` |
| **Regressão UVM 57/57 com 4EBF3FF6**; 19 testes × 3 sementes; 9 execuções com vetores ECG do staging; 19 janelas sintéticas; "FC extreme … NOT reached" | sw/af_v18/reports/local_logs/phase2_uvm_regress_stdout.log (sha256 34522004…): l. 1–3 (1-based), linhas `PASS`, `passed: 57 / 57`; contagem em dados/af_int8_v18_confere.txt |
| Firmware32: 32/32, CP0–CP9 sem erro, 1024 descartadas, "parameter hash RTL == M2 == 4ebf3ff6" | sw/af_v18/reports/local_logs/phase5b_uvm_afib_golden_ecg_firmware32.log (sha256 a9ef9a6c…) l. 23, 108–122 |
| TB AXIS com as 32 janelas do firmware: PASS | sw/af_v18/reports/local_logs/phase5b_axis_tb_firmware32_seed11.log (sha256 d8eda1f3…) l. 43 `TB_AXIS PASS` |
| 32 janelas do firmware (test_idx), 3 em comum com as 48, 77 distintas | staging/v18/export_ecg_vectors.log l. 33–64; dados/af_int8_v18_confere.txt |
| RTL testado = hw/af_soc_v18 (afib_params.svh sha256 798fb318… = staging) | `sha256sum hw/af_soc_v18/rtl/afib_params.svh` (2026-11-21); comando dos logs UVM (`hw/af_soc_v18/build/simv`) |
| Flush 2/2/2 também na cópia FPGA | hw/af_soc_v18/rtl/afib_pkg.sv l. 85 (sha256 0e63a023… = hw/af/frontend/rtl/afib_pkg.sv) |
| README_reports reconferido: 582/582 l. 13; 57/57 l. 15; 5b 32/32 l. 19; RTL_TAPEOUT intacto l. 26 | sw/af_v18/reports/README_reports.md (sha256 0b35f5cda787b3c4ad5b4632f84717b4505616c768a1bbc51d2bb72d3fd87071) |
| v17b FP32/INT8 (88,43/95,94/81,50/85,81/97,08; 89,13/95,83/82,91/86,56/97,08; 98,96 %) | analises/v17b_reexport/export_v17b.log; idênticas em sw/af_v18/reports/local_logs/phase1_export_weights_default.log l. 49–51 (`diff` das linhas, 2026-11-21) |
| v17/back-end FP32/INT8 (69,43/56,26/85,67/63,32/82,85; 69,37/56,53/85,12/63,23/82,78; 98,96 %) | analises/v17_reexport/export_v17.log |
| **Arquivos v17b (942D22C3) em ml/af/target_hw/src e tb_vectors vêm da exportação default** (l. 1 carrega v17b_TapeOutCandidate; l. 45 hash 942D22C3), gerada pela sessão a244eb03 por volta de 04:18Z de 21/11; a exportação default ainda aponta para o v17b | sw/af_v18/reports/local_logs/phase1_export_weights_default.log (sha256 75406046…); mtime de src/afib_params.svh 2026-11-21 01:18:32 −03 e de src/tb_vectors/manifest.json 01:18:39 −03 (`ls --time-style=full-iso`); manifest `version_tag` v17b_TapeOutCandidate; `VERSION_TAG` de export_weights.py (Cap. 3); atribuição à sessão a244eb03: informação do autor (2026-11-21) |
| **RTL de tape-out em 942D22C3 desde 2026-11-18 07:54 −03, sem commit; HEAD em 772D2AC1** | `ls --time-style=full-iso hw/af/frontend/rtl/afib_params.svh`; `grep HASH32` (32'h942D22C3); sha256 113a2ec7… = src/afib_params.svh; `git show HEAD:hw/af/frontend/rtl/afib_params.svh \| grep HASH32` (32'h772D2AC1); `git log -- hw/af/frontend/rtl/afib_params.svh` (último commit 53afa85) |
| HEAD de src/afib_params.svh e src/tb_vectors/manifest.json = 772D2AC1 (tag v17) | `git show HEAD:<arquivo> \| grep` (2026-11-21) |
| **Alvo de FPGA e de tape-out: v18; convergência em outra sessão; aqui só documentação** | decisão do autor (mensagem desta sessão, 2026-11-21) |
| 0,74–3,14 MB do artigo; G-Mean 97,26 / 89,53 / 94,80 | Cap. 2, Tab. `ml:tab:afibri_metricas` e `ml:tab:fa_prevalencia` (dados/afibri_proporcoes.txt) |
| "≈ 31 decisões trocadas" | 6638 × (1 − 0,9953) = 31,2, calculado da porcentagem arredondada |
| Tamanho: FP32 921 × 4 B ≈ 3,6 KiB → 0,74 MB / 3,6 KiB ≈ 200×; INT8 7297 bits ≈ 912 B → ≈ 800× | cálculo na sessão (0,74e6/3684 = 201; 0,74e6/912 = 811) |


## Capítulo 7 — capitulos/07_matriz.tex (2026-11-21)

| Afirmação | Fonte | Local |
|---|---|---|
| Células INT8/FP32 do v18 (89,00 / 93,08 / 85,10 / 86,43 / 95,66; 89,07 / 93,16 / 85,17 / 86,52 / 95,64; concordância 99,53 %) | evidencias/export_v18.log; Cap. 6, Tab. `ml:tab:fa_int8_metricas` | cópia, sem recálculo |
| FV baseline: 1762 janelas; acc 0,92; recall VT/VF 0,70 / Normal 0,92 / Ruído 1,00 | ml/vf/baseline/results/metrics_report_paper.txt | tabela de classificação |
| FV baseline_leakage: 829 janelas; acc 1,00; recall VT/VF 0,98 | ml/vf/baseline_leakage/results/metrics_report_leakage.txt | idem |
| FV target_hw: acc 0,8765; Se FV 0,9864; precisão FV 0,8346; recall Normal 0,6892; F1 macro 0,8789 | ml/vf/target_hw/results/performance_metrics_3classes.csv | linhas 2–6 |
| Estimativa HLS da FV (BRAM 170, DSP 57, FF 85 855, LUT 42 073, 7,966 ns, 0,274 ms) | ml/vf/target_hw/hls/myproject_prj/solution1/syn/report/myproject_csynth.rpt (via divergencias_tcc.md, item 2) | o .rpt não foi relido nesta sessão |
| Back-end v17: área de células 8641,81 µm² (síntese 8573,98), núcleo 15 553,8 µm², 942 registradores, 198 µW (janela), 167 µW (vazamento), 4,77 µJ, setup +39,378 ns, hold +0,001438 ns, GLS 48/48, 240 922 ciclos | doc/hw_docs/backend_af/results.tex (gerado por collect_results.py; execução de 2026-11-18) | macros \resFinalArea, \resSynArea, \resCoreArea, \resSynRegs, \resPowerWin, \resPowerLeak, \resEnergy, \resStaSetup, \resStaHold, \resGls, \resWinCycles |
| 213/808 janelas "FV" do teste dentro de FV anotada | dados/tcc_label_audit.csv | linha `teste,cudb,TOTAL` |
| Nenhum script de FV calcula AUC; especificidade da FV não é calculada | `grep -i auc ml/vf/*/src/*.py` (sem ocorrências; ver Cap. 1); model.py `"especificidade_Normal": report_dict['Normal']['recall']` | — |
| Parâmetros/MACs da FV: não registrados | busca em ml/vf (manifests, logs, .md, .json, .yml) em 2026-11-21: nenhum valor | item 18 da Tab. `ml:tab:mat_pend_fv` |
| Prioridades, escopo (FA e FV no TCC2; optim_sw futuro) e ordem de execução (FA 1→2→3→4; FV 16→15→14→18→17a; por último 5) | decisão do autor, 2026-11-21 (mensagem desta sessão) | Seção 7.2 |
| Referências indefinidas: `ml:chap:fv_auditoria` (cap. 8) e `ml:chap:fv_target_hw` (cap. 10) | compilação de main_ml.tex | resolvem quando esses capítulos existirem |
| Item 3: params/vetores v18 em tape-out, `src/`, `weights/` byte-idênticos a `staging/v18`; regressão UVM 57/57 (9 ECG); cobertura 95,25 % bruto; `prove-acc`: conv2 ACC_TOP5/ACC_LOW5 atingíveis no v18 (W1/W2 refutados) | commits `6a873be`, `211f08f`, `17030b5`, `6a1de59`, `063dba4`; `evidencias/regress_v18/` (`regress.log`, `urg_dashboard_raw.txt`, `urg_dashboard_waived.txt`, `acc_reach.json` (registro completo; `prove_acc_stdout.txt` é parcial, 6 de 27 linhas), `runs/`); `evidencias/prove_acc/` (refutação: `v18_4EBF3FF6_witness.json`) |

## Item 4 — back-end em v18 (2026-11-21)

| Afirmação | Fonte | Local |
|---|---|---|
| Fluxo v18 = cópia byte a byte do v17 salvo `gls_zd`; entradas e kit com SHA-256 | hw/af/backend_v18/DIFF_v17.md, INPUTS_SHA256.txt, TECH_SHA256.txt | commit `e1b8441` |
| v18: área síntese 8473,96 / pós-rota 8580,91 µm²; 3907 células; núcleo 15 285,42 µm²; utilização 0,5614 | hw/af/backend_v18/reports: syn/qor.rpt:47; sta/qor.rpt:65,75; finish/utilization.rpt:11,7 | mesmas linhas no v17 (hw/af/backend/reports): 8573,98 / 8641,80 / 3975 / 15 553,82 / 0,5556 |
| Setup WNS +39,339 (v18) / +39,378 (v17); hold WNS +0,000383 / +0,001438; TNS 0 | evidencias/backend_v18/pt_signoff.log:142; evidencias/backend_v17/pt_signoff.log:143; reports/sta/qor.rpt:13,22,31,40,49,58 | hold "fechado sem margem" nas duas |
| Potência janela SAIF 191,3 µW (v18) / 197,9 (v17); vazamento 161,9 / 166,5; sem vetores 148,2 / 150,0 | reports/power/power.window.rpt:30,28; reports/sta/power.summary.rpt:30 | sem vetores: não comparável |
| Energia 4,61 µJ (v18) / 4,77 (v17) | scripts/backend_energia.py (fórmula de collect_results.py:136-138) | P_janela × 240 922 × 100 ns |
| Formality 945/945 syn e pnr | evidencias/backend_v18/fm_syn.log:283,302; fm_pnr.log:282,301 | v17: fm_*.log:288,307 |
| GLS v18: zd 48/48, max 48/48, min 4/4 | evidencias/backend_v18/gls_zd_sim.log:341; gls_sim.log:342; gls_min_sim.log:34 | — |
| Controle negativo 35/48 (13 falhas) | evidencias/backend_v18/ctrl_netlist_v17_vetores_v18_zd_sim.log:341; comando em COMANDOS.txt | discriminação parcial |
| 240 922 = 240 920 + 2 ciclos ociosos (amostras 1 e 2) | scripts/gls_probe_ciclos.sv; evidencias/backend_v18/gls_probe_ciclos_sim.log:5,6,14; tb_gls.sv:57; fsm.sv:38 | — |
| TB compara só pred_out | hw/af/backend_v18/scripts/gls/tb_gls.sv:92 | — |
| 48 janelas do GLS = manifest (32 balanceadas + 16 fronteira) | ml/af/target_hw/src/tb_vectors/manifest.json; export_weights.py:419-441 | — |
| Vazamento dependente de estado | hw/af/backend/tech/nangate45/lib/NangateOpenCellLibrary_typical.lib:323-337 | — |
| DRC de rota v17 0 hard / 0 soft; v18 0 hard / 1 soft (*Diff net var rule spacing*, `clk_ndr`) | hw/af/backend/reports/finish/check_routes.rpt:60,63; hw/af/backend_v18/reports/finish/check_routes.rpt:62,65-66 | registrado, não corrigido (decisão do autor) |
| Removal +0,002 (v17) / +0,001 ns (v18), "fechado sem margem" | reports/sta/timing.removal.rpt:50 (v17), :51 (v18) | — |
| Área pós-rota pelo PrimeTime (8580,91) nas três tabelas; utilização pela área do FC (8580,894) | hw/af/backend_v18/reports/sta/qor.rpt:65; finish/utilization.rpt:7,11,13 | Tab. 7.3, af_backend rev. 2.0, spec §11 |
| Tempos por etapa (elapsed LM/FC/FM/PT; CPU VCS) | evidencias/backend_v18/{build_ndm,syn,fm_syn,01..05,fm_pnr,pt_signoff,pt_power,gls_*_sim}.log (linhas na Tab. "Run Time per Stage" do af_backend) | — |
| Documentação de back-end em v18 conferida contra os relatórios (results.tex, §11 à mão, Tab. 7.3) | scripts/confere_backend_docs.py (0 divergências; controle negativo com 3 valores adulterados: 3 falhas) | v17 congelado: doc/hw_docs/backend_af/af_backend_v17.tex, spec_af/af_spec_s11_v17.tex |

## Pendência 1 do handoff_cap7 §8 — bug de cache do VCS (2026-11-21)

| Afirmação | Fonte | Local |
|---|---|---|
| Mecanismo: o VCS reaproveita `afib_ref_model.o` quando só `afib_params.h` muda; corrigido apagando csrc/simv.daidir/simv na regra do header | `git show 6a1de59`; hw/af/frontend/Makefile:67-68; afib_ref_model.c:26 | n0: evidencias/cache_vcs/n0/comp.log sem `-c …afib_ref_model.c` na 2ª compilação; n0c: comp.log:481 |
| Regressões citadas são pré-fix: frontend 13:36:18 (comp.log:7), af_soc_v18 01:22:31 (phase2_uvm_regress_stdout.log:28); fix 14:36:47 | evidencias/regress_v18/comp.log:7; sw/af_v18/reports/local_logs/phase2_uvm_regress_stdout.log:28; `git log 6a1de59` | classificação: pré-fix |
| Frontend reproduzido em build limpo no HEAD `e3f5754`: 57/57, mesmos pares, contadores e placares | evidencias/cache_vcs/fe_rerun/make_stdout.log:579; HEAD.txt:1 | dados/cache_vcs_compara.txt |
| Cobertura reproduzida: GROUP 95,25 bruto (linha Total idêntica; o relatório waived também é idêntico, mas não vale para o v18) | evidencias/cache_vcs/fe_rerun/urg_dashboard_raw.txt:14, urg_dashboard_waived.txt:14 = evidencias/regress_v18/urg_dashboard_{raw,waived}.txt:14 | dados/cache_vcs_compara.txt |
| af_soc_v18 reproduzido: 57/57; linhas do gerador idênticas (FC extreme NOT reached; hash32=4EBF3FF6 ok) | evidencias/cache_vcs/soc_rerun/make_stdout.log:2,3,579 = phase2_uvm_regress_stdout.log:2,3,579 | ECG em src/tb_vectors (byte-idêntico a staging/v18) |
| n1: header v17b no DPI → 0/57, TP23 fatal 942d22c3 != 4ebf3ff6 | evidencias/cache_vcs/n1/runs/afib_golden_ecg_1.sim.log:21; afib_scoreboard.sv:89 | — |
| n2: AFIB_B_FC −1990 com hash mantido → 12 PASS / 45 FAIL; CP8 delta +1 (63 RTL×M2, 240 M1×M2); CP1–CP7 sem erro | evidencias/cache_vcs/n2/regress.log; n2/runs/afib_smoke_zero_window_1.sim.log:31; afib_ref_model.c:123-131; afib_scoreboard.sv:274-277,301; afib_ref_model.sv:180 | — |
| n0 (Makefile 6a1de59^): 0/57 TP23; n0c (Makefile HEAD): 57/57 | evidencias/cache_vcs/n0/regress.log; n0c/regress.log | — |
| Campos do hash: format, shift1–3, SHIFT_GAP, w1–3, b1–3, w_fc, b_fc; fora: ACC_MIN/MAX, tag, constantes do RTL | hw/af/frontend/afib_export_ext/afib_golden.py:158-166; afib_ref_model.c:30-31 | TP23 compara só o `#define` |
| Comandos exatos das rodadas | scripts/cache_vcs_rodadas.sh; comparação: scripts/cache_vcs_compara.py | — |

## Item 16 — revalidação dos baselines de FV (2026-11-22)

| Afirmação | Fonte | Local |
|---|---|---|
| Desenho congelado antes do treino: D16-1 a D16-8, critério do §6 | ml/vf/baseline_rotulos/PROTOCOLO.md (commit ca503b9) | §2, §6 |
| `avalia.py` implementa o §6 sem diferença | ml/vf/baseline_rotulos/src/avalia.py (commit 32eb93b) | l. 15–16, 25, 46–49, 53, 57 |
| Regra do rótulo: `[ ]`, `(VT`/`(VFL`/`(VF`/`(VFIB`, `(N` da MITDB; convenção WFDB | ml/vf/baseline_rotulos/src/rotulos.py | l. 64–66, 77–79; PROTOCOLO.md §3 |
| Contagens: original 202/1040/520 e 101/520/208 (= histórico); corrigido strict teste 42/888/520 (VT/VF 42/1450 = 2,9 %), leakage teste 25/490/208; treino strict VT/VF 74 (cu01 72, cu02 2); 0 janelas com rótulo trocado | ml/vf/baseline_rotulos/results/contagens/resumo.txt | conf 1–4 |
| Controle: critério do §6 4/4; acurácia do leakage só pelo intervalo (máx + 0,005 = 1,0002) | ml/vf/baseline_rotulos/results/avaliacao_original.txt | linhas `[§6]`, `CRITÉRIO §6` |
| Original: strict acc 0,906 ± 0,025, recall VT/VF 0,750 ± 0,040, F1 0,878 ± 0,028; leakage 0,992 ± 0,004, 0,990 ± 0,012, 0,988 ± 0,005 | ml/vf/baseline_rotulos/results/avaliacao_original.txt | linhas `acuracia`, `recall_0`, `f1_macro` |
| Corrigido: strict acc 0,906 ± 0,006, recall VT/VF 0,862 ± 0,011, F1 0,908 ± 0,006; leakage 0,993 ± 0,002, 0,936 ± 0,022, 0,974 ± 0,007 | ml/vf/baseline_rotulos/results/avaliacao_corrigido.txt | idem |
| Strict corrigido: 108 recall 0,748 ± 0,016 (erros quase todos → Ruído, 119–137 por semente); 106 1,000; cu05 1,000 (n = 17); cu06 0,768 ± 0,018 (n = 25) | ml/vf/baseline_rotulos/results/avaliacao_corrigido.txt | linhas `recall registro`, `matriz s0`–`s4` |
| ICs de Wilson do recall VT/VF e inflação (Newcombe): original +0,241 [+0,170; +0,305]; corrigido +0,074 [−0,106; +0,217] | ml/vf/baseline_rotulos/results/avaliacao_corrigido.txt (bloco post-hoc); src/posthoc_ic.py | bloco `ANÁLISE POST-HOC` |
| Inflação da acurácia +0,086 (original) e +0,087 (corrigido) | diferenças das médias de acurácia nos dois arquivos de avaliação | — |
| Determinismo (seed 0, corrigido, strict): resultado.json idêntico | evidencias/baseline_rotulos_determinismo.txt | sha256 8ecc9f14… |
| Dados brutos conferidos contra SHA256SUMS.txt da PhysioNet (31/31) | evidencias/baseline_rotulos_dados_sha256.txt | cabeçalho |
