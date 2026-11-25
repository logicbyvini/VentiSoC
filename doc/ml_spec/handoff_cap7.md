# Handoff — capítulo 7 (matriz e pendências), preparado em 2026-11-21 (sessão "cap6")

## 1. Estado

**Capítulos 1–6 escritos.** `main_ml.tex` inclui de 01 a 06 e compila com `latexmk -pdf` sem *overfull*. A única referência indefinida é `ml:chap:fv_auditoria` (cap. 8).

Commits desta sessão (só `doc/ml_spec`):
- **`1a0f21c`** — `capitulos/06_fa_int8.tex` (`\label{ml:chap:fa_int8}`); `scripts/af_int8_v18_confere.py` e `dados/af_int8_v18_confere.txt` (no MANIFEST); `lacunas.md`, `rastreabilidade.md` (nova seção `## Capítulo 6 — capitulos/06_fa_int8.tex`, MANIFEST, README_reports reconferido) e `sumario.md` (itens 6.1–6.7). Inclui também, forçados com `git add -f` porque `*.log` é ignorado: `evidencias/export_v18.log`, `analises/v17_reexport/export_v17.log` e `analises/v17b_reexport/export_v17b.log`.
- **`a230c1c`** — ajustes:
  - §6.6: tamanho FP32 (≈ 3,6 KiB, ~200× menor que 0,74 MB) separado do INT8 (≈ 912 B, ~800×);
  - lacunas: "6638/6638 software × software; RTL em 77 janelas";
  - rastreabilidade: max|W| = 127 nas 3 convoluções e W_FC também 127, sem laço.

Seções do cap. 6:
- `ml:sec:fa_int8_esquema` (tabelas `ml:tab:fa_int8_params` e `ml:tab:fa_int8_spec_codigo`)
- `ml:sec:fa_int8_overflow` (`ml:tab:fa_int8_acc`)
- `ml:sec:fa_int8_ref` (`ml:tab:fa_int8_cp`)
- `ml:sec:fa_int8_metricas` (`ml:tab:fa_int8_metricas`)
- `ml:sec:fa_int8_rtl`, com a subseção `ml:sec:fa_int8_bitexato` (`ml:tab:fa_int8_rtl`)
- `ml:sec:fa_int8_artigo` (`ml:tab:fa_int8_artigo`)
- `ml:sec:fa_int8_estado` (`ml:tab:fa_int8_artefatos`)

## 2. Achados novos do cap. 6 (todos em lacunas.md, bloco "Cap. 6 — INT8 e equivalência com o RTL", e na rastreabilidade)

1. **Só 9 das 57 execuções da regressão UVM usam ECG real.** São `afib_golden_ecg`, `afib_logit_boundary` e `afib_smoke_ecg_window`, cada um com 3 sementes, sobre os vetores de `staging/v18`. As outras 48 usam 19 janelas sintéticas geradas de `rtl/afib_params.svh` (`phase2_uvm_regress_stdout.log`, l. 3: `hash32=4EBF3FF6 ok`).
2. **O limite de 21 bits da FC está demonstrado só analiticamente.** O gerador sintético não alcançou o extremo: `FC extreme: acc_fc=+50638, top-5% edge +99379 -> NOT reached, window skipped` (mesmo log, l. 2). Pior caso analítico [−66301, 108099], 18 bits.
3. **77 janelas distintas, e não 80.** As 48 do manifest e as 32 do firmware (`staging/v18/export_ecg_vectors.log`, l. 33–64) têm 3 índices de teste em comum. A igualdade nas 6638 janelas é só PyTorch bit-true × NumPy.
4. **M2 só por hash.** Os placares registram `file 48, dpi 0` e `file 32, dpi 0`. O RTL foi comparado com os vetores do NumPy (`afib_golden`). O M2 (C/DPI-C) aparece só no TP23, "parameter hash RTL == M2 == 4ebf3ff6" (firmware32, l. 23), e em `m2_xcheck=1`.
5. **O RTL de tape-out está em 942D22C3 (v17b) na árvore.** `hw/af/frontend/rtl/afib_params.svh` está assim desde 2026-11-18 07:54 −03, sem commit, sha256 113a2ec7… = `src/afib_params.svh`. No HEAD está 772D2AC1, e o back-end também é 772D2AC1. `ml/af/target_hw/src/` e `tb_vectors/` estão em 942D22C3, vindos da exportação default (`phase1_export_weights_default.log`, sessão a244eb03, ~04:18Z de 21/11), que ainda aponta para o v17b. **Nenhum artefato de tape-out está em v18.** O único RTL em v18 é a cópia `hw/af_soc_v18`.

Também registrado no cap. 6:
- "bit-exato" = igualdade nas grandezas que o modelo de referência define, ou seja, nas posições consumidas. As 1536 saídas extras do flush 2/2/2 (1024 no firmware32) não são comparadas (D5).
- Os 78/78 do spec usam parâmetros aleatórios e (rev. 1.3) flush 2/0/1; o modelo agora tem `--flush` com padrão 2/2/2; não foram repetidos com o v18 (spec l. 912).
- A fração de ativações saturadas não foi medida.

## 3. Pendências

1. **Procurar "80" (janelas no RTL) nos caps. 1–5, no resumo e na conclusão.**
   - Grep feito em 2026-11-21 (`\b80\b`, `48 + 32`, `80 janelas`, `80/80`) em `capitulos/01–05`: nenhuma ocorrência no sentido de janelas no RTL. As ocorrências são métricas, 80/20 ou MACs.
   - Ainda não existem no ml_spec: resumo, conclusão e caps. 7–11. Refazer o grep quando forem escritos e no TCC, quando integrar.
   - O handoff_cap6 (§4 item 7, "RTL com 80 janelas") é histórico e não deve ser corrigido.
2. **Exceções no `.gitignore` para os 3 logs.** Hoje eles estão versionados com `add -f`, mas um `git add` comum não pega mudanças futuras sem `-f`. Duas opções:
   - (a) linhas `!doc/ml_spec/evidencias/export_v18.log` etc. no `.gitignore` da raiz, que fica **fora de doc/ml_spec** e exige autorização;
   - (b) um `doc/ml_spec/.gitignore` com `!*.log` restrito aos três caminhos.
   - Decisão do autor.
3. **Atualizar o spec** (`doc/hw_docs/spec_af/af_spec.tex`, fora do ml_spec, outra frente):
   - SHIFT: "busca em [c−2, c+3] ∩ [0, 15] em torno de c = round(log2(scale_out_ideal/scale_acc))" no lugar de "[0, 15]" (l. 248, 434);
   - descrever o laço de `scale_w` (até 10 × 1,15, margem de 4096);
   - **manter** o clamp de `gap >> 6` em [0, 127] como está no código, ajustando o "no clamp required" (l. 436) para dizer que o clamp existe e nunca atua (máx. 109).
   - Somam-se às pendências já registradas: métricas v17b → v18, ~~flush 2/0/1 × 2/2/2~~ (resolvido: spec → 2/2/2, rev. 1.4) e a repetição do 78/78 com os parâmetros congelados.
4. **hyperref no cap. 5, l. 141:** `\section{v17b $\rightarrow$ v18: …}` gera "Token not allowed in a PDF string". Corrigir com `\texorpdfstring{v17b $\rightarrow$ v18}{v17b → v18}`. É só um aviso, e o cap. 5 já está aprovado: alterar só com o aval do autor.

## 4. O que o cap. 7 (`07_matriz.tex`) precisa saber do cap. 6

- **Célula INT8 do v18 (teste interno, 6638 janelas):**
  - G-Mean 89,00 / Se 93,08 / Sp 85,10 / F1 86,43 / AUC 95,66, em z ≥ 0 com −τ em B_FC;
  - FP32 89,07 / 93,16 / 85,17 / 86,52 / 95,64, em z ≥ τ = +0,1495;
  - concordância 99,53 %;
  - fonte: `evidencias/export_v18.log`; remeter a `ml:tab:fa_int8_metricas`.
  - Na matriz, o "INT8 v18" deixa de ser pendente. **Pendente continua o teste externo** (LTAFDB/NSRDB, FP32 e INT8).
- **v17b e v17 (back-end) em INT8:**
  - v17b: 89,13 / 95,83 / 82,91 / 97,08;
  - v17 (772D2AC1): 69,37 / 56,53 / 85,12 / 82,78;
  - concordância 98,96 % nos dois.
- **Tabela de custo (back-end):** anotar "pesos v17, hash 772D2AC1, G-Mean de teste 69,43 FP32 / 69,37 INT8". Esses números serão substituídos na convergência ao v18.
- **Estado por artefato:** remeter a `ml:tab:fa_int8_artefatos` e não repetir.
- **Tamanho:** 921 parâmetros (FP32 ≈ 3,6 KiB); pacote INT8 com 836 pesos e 29 biases = 7297 bits (≈ 912 B).
- **Cobertura de verificação para a coluna "equivalência RTL":** 57/57 (9 com ECG real), 48/48 + 32/32 = 77 janelas distintas, FC só analítica, M2 só por hash, RTL = `hw/af_soc_v18` (não o de tape-out).
- **§7.2 Trabalhos pendentes:** substituir "INT8 v18" por:
  - convergência de spec, RTL de tape-out, regressão e back-end ao v18 (outra sessão);
  - decisão do flush (D5);
  - repetição do 78/78 com o v18;
  - simulação do extremo da FC;
  - teste externo.
  - O `sumario.md` §7.2 já foi atualizado.
- **Decisão do autor (2026-11-21): v17 e v17b descartados; o modelo oficial é o v18.** O backend fechado (772D2AC1, v17) fica só como histórico do fluxo. **Pendência: reexecutar o backend em v18.** Risco: o *hold* fechou com +0,001 ns e pode violar no novo P&R. Na tabela de custo do cap. 7, os números do backend são do v17 e devem ser marcados como tal.
- **FC:** o argumento max|W| = 127 não vale para a FC (não há laço, `scale_w_fc` é de uma passada). A garantia é analítica: pior caso 108 099 / −66 301 (18 bits, folga 9,7×).
- Commits desta frente: `.gitignore` (2292dee), spec rev. 1.3 (dd8762f), backend (7c9e2ae, cbd2c54, 17429f7). `afib_params` (942D22C3) e `tb_vectors` v17b continuam sem commit.
- **Resumo e conclusão** (ainda não escritos) devem usar **77 janelas distintas** no RTL (48 + 32, com 3 índices em comum), e nunca 80.
- Convenções: as mesmas do handoff_cap6 §3 (linhas de transcript 0-based, limiar sempre declarado, somente leitura fora de `doc/ml_spec`, grep depois de cada escrita).

## 5. Atualização — cap. 7 escrito (2026-11-21, sessão "cap7")

- `capitulos/07_matriz.tex` (`ml:chap:matriz`) escrito e incluído em `main_ml.tex`. Compila sem *overfull*. Referências indefinidas: `ml:chap:fv_auditoria` (cap. 8) e `ml:chap:fv_target_hw` (cap. 10).
- Seções: 7.1 (qualidade, custo, equivalência, histórico v17/v17b), 7.2 (21 itens com prioridade) e 7.3 (limites de leitura).
- **Escopo (autor):** FA e FV entram no TCC2; `optim_sw` (FA e FV) é trabalho futuro.
- **Prioridades aprovadas:** bloqueia o TCC = 1, 2, 3, 4, 5, 14, 15, 16, 18, 17a; desejável = 6, 7, 8, 9, 17b, 19, 20; futuro = 10, 11, 12, 13, 21. O item 17 foi separado em 17a (csim) e 17b (cosim).
- **Item 1 (flush): CONCLUÍDO em 2026-11-21** (spec → 2/2/2, rev. 1.4; RTL inalterado). Commits: `c54bdd7` (spec), `c4aa79d` (`sched_model.py`), `ab627e4` (ml_spec), `dd6310f` (Tab. Equivalence Run do spec), `930af9c` (avisos de histórico, rótulos, `needspace`). Detalhes na §6. Próximo da ordem: item 2.
- **ORDEM DE EXECUÇÃO:** FA 1 → 2 → 3 → 4. FV 16 → 15 → 14 → 18 → 17a. Por último, 5 (teste externo: avaliação única, só com o v18 congelado, depois de 1–3).
- **Para os caps. 8–11:** o cap. 8 resolve `ml:chap:fv_auditoria`, o cap. 10 resolve `ml:chap:fv_target_hw`. O cap. 9 não é referenciado pelo cap. 7.
- **Resumo e conclusão:** continuam a usar 77 janelas distintas, nunca 80. Grep no cap. 7: sem ocorrência no sentido de janelas.
- Fora do escopo desta sessão e não commitados por ela: `afib_params`/`tb_vectors` v17b e `ml/vf/target_hw_v2/`.

## 6. Atualização — item 1 (flush) decidido e diagramação da 7.2 (2026-11-21, sessão "fa-flush")

- **Decisão do autor (opção B): spec → 2/2/2.** O RTL (`FLUSH_CYCLES = PAD`) não muda. O 2/0/1 (−995 ciclos, 0,41 %) fica como otimização futura.
  - Spec `af_spec.tex` rev. 1.4 (commit `c54bdd7`): §6.4, F9, F17 (≤ 2544), SPEC-18, Tab. Cycle Budget (**240 920 ciclos; fim de janela 2544**; 24,09 ms), FSM (`fl_step` 0–6, 3 bits; FF 52/≈957), Tab. workload (216 256 MAC), nota do §11.3, entrada de revisão.
  - `sched_model.py` (`ml/af/target_hw/src/afib_export_ext/`, commit `c4aa79d`): `--flush`, padrão 2/2/2, `FLUSH_MINIMAL = [2,0,1]`. **As cópias em `hw/af/frontend/afib_export_ext/` e `hw/af_soc_v18/afib_export_ext/` (byte-idênticas antes) não foram alteradas**; hoje divergem da cópia de `ml/`.
  - O item de latência do vPlan usa **240 920 ciclos e fim de janela 2544** (não 239 925 / 1549).
  - Resíduo de 31 ciclos (2575 núcleo × 2544 spec): explicado, 31 = processamento da amostra 1500; GLS 2567 = 2575 − 8. Ver D5.
- Corrigido por consequência: `lacunas.md` (bloco de ciclos e itens 1–3 de hardware), `divergencias_tcc.md` (D5, D7, D11, pendências), cap. 4 (Tab. de arquitetura: colunas "MAC mín." e "MAC tensor"), cap. 6 (§ bit-exato e 78/78), cap. 7 (custo, item 1 resolvido, item 8).
- **Verificação da inversão** pedida: cap. 7 e D5 já diziam "RTL 2/2/2, spec 2/0/1" (correto); nada estava invertido.
- **Execução incidental:** `sched_model.py` rodou com parâmetros aleatórios (semente 2026) em 2/2/2 e 2/0/1: 78/78 nos dois. Não é o item 6 (parâmetros congelados do v18).
- **Diagramação da 7.2:** as tabelas das pendências viraram `longtable` (preâmbulo: `\usepackage{longtable}`), cada uma logo após a frase introdutória da sua subseção; `\FloatBarrier` antes de 7.2.2 e de 7.3; legenda da Tab. 7.4 encurtada. Conferido em PNG (págs. 59–61). Resta uma folga no pé da pág. 60 (a Tab. 7.5 começa na pág. 61).
- `rastreabilidade.md`: linhas de MAC e de flush atualizadas. Não tocados: `handoff_cap5.md` e `handoff_cap6.md` (históricos), `sumario.md` l. 34 e `inventario_fase0.md` l. 28 (ainda dizem 215 296 MAC executados).

## 7. Atualização — item 3 (RTL de tape-out e regressão v18) concluído (2026-11-21, sessão "fa-item3")

- **Feito.** Verificação prévia por `cmp`/`diff -rq`: as cópias v17b da árvore (frontend/rtl, `src/`, `weights/`, `src/tb_vectors`) eram idênticas a `analises/v17b_reexport/`; só então foram sobrescritas pelo `staging/v18`. Commits: `6a873be` (sched_model 2/2/2 em `hw/`), `211f08f` (convergência v18), `17030b5` (`CLIN_VEC_DIR` do `af_soc_v18/Makefile`), `6a1de59` (Makefile limpa cache VCS), `063dba4` (logs em `evidencias/regress_v18/` + `doc/ml_spec/.gitignore`). A documentação (cap. 6 Tab. de artefatos, cap. 7, lacunas, rastreabilidade) está no commit seguinte.
- **Resultados:** regressão 57/57 PASS (9 ECG v18); cobertura 95,25 % bruto (principal) / 95,97 % waived; `prove-acc`: conv2 ACC_TOP5 (+43672) e ACC_LOW5 (−71500) NOT proven; cone ch 4 pos 497 OPEN, LP −77898.
- **Pendências novas (em `lacunas.md`; não viraram linhas da Tab. 7.2 para não renumerar os 21 itens; decisão do autor):**
  1. (desejável antes da defesa) investigar `prove_acc_reach.py` no v18;
  2. `make prove-acc` sai com 0 mesmo com bins não provados (deveria falhar);
  3. o GLS do back-end (netlist v17) falha contra `src/tb_vectors` v18 até o item 4.
- **Armadilha:** antes do commit `6a1de59`, trocar `afib_params` sem apagar `build/csrc`, `build/simv`, `build/simv.daidir` reaproveitava o modelo DPI antigo (0/57 por hash 942D22C3 × 4EBF3FF6; depois 57 INFRA).
- **Próximo da ordem:** item 4 (back-end em v18). O item 6 (78/78 com params congelados) depende do item 3 e está liberado.
- Não commitado e fora de escopo: `ml/vf/target_hw_v2/`.

## 8. Atualização — item 4 (back-end em v18) concluído (2026-11-21, sessão "fa-item4")

- **Feito.** `hw/af/backend_v18/` (cópia do fluxo v17; única diferença: alvo `gls_zd`; `DIFF_v17.md`). `tech` é symlink para `../backend/tech` (`make ndm` só escreve em `work/ndm`). v17 (`hw/af/backend`) intocado; `doc/hw_docs/backend_af` e a §11 do spec só ganharam aviso.
- **Resultados (corner único `typ`):** Formality 945/945 (syn e pnr); setup +39,339 ns; *hold* +0,000383 ns, fechado sem margem, sem ECO; GLS zd 48/48, SDF max 48/48, min 4/4; 240 922 ciclos; janela 191,3 µW; 4,61 µJ. Tabela `ml:tab:mat_backend` no cap. 7.
- **Controle negativo:** netlist v17 × vetores v18 = 35/48 (13 FAIL): discriminação parcial, porque o TB compara só `pred_out`.
- **Ciclos:** 240 922 − 240 920 = 2 ciclos ociosos do host do `tb_gls` depois das amostras 1 e 2 (medido por sonda). Corrigido na documentação de back-end (spec rev. 1.6 §11, `af_backend.tex` rev. 2.0).
- Pendência "GLS netlist v17 × vetores v18" removida de `lacunas.md`.
- Commits: ver tabela na mensagem final da sessão (conferida com `git log --oneline`).
- Fora de escopo e não iniciado: item 6. Não tocado: `ml/vf/target_hw_v2/`.
- **Rev. v18 da documentação de back-end (mesma sessão, decisão do autor):** `af_backend.tex` rev. 2.0 e `af_spec.tex` rev. 1.6 (§11) descrevem o v18; números do `af_backend` gerados por `hw/af/backend_v18/scripts/common/collect_results.py` (diferenças do v17 no `DIFF_v17.md`, linha 5); os da §11 são escritos à mão com a fonte em comentário. `doc/ml_spec/scripts/confere_backend_docs.py` confere os dois documentos e a Tab. 7.3 contra os relatórios. v17 congelado em `af_backend_v17.tex` (+ `results_v17.tex`, `img_v17/`, PDF em `build_v17/`) e `af_spec_s11_v17.tex`.
- **Achados desta rodada:** DRC de rota v18 = 0 *hard* / 1 *soft* (`clk_ndr`), v17 = 0/0; registrado, não corrigido (melhoria opcional em `lacunas.md`). Área pós-rota pelo PrimeTime nas três tabelas; utilização pela área do FC. *Removal* +0,001 ns descrito como "fechado sem margem", como o *hold*. DEF/GDS/LEF/SPEF/SDF em `~/arquivos/ventisoc_backend_v18_2026-11-21.tar.zst` (sha256 em `OUTPUTS_SHA256.txt`); o fluxo não é bit-reprodutível.

### Para a próxima sessão (pendências do item 3, ainda abertas)
1. ~~**Bug de cache do VCS e regressões antigas:**~~ **FECHADA em 2026-11-21 (ver §9).** o Makefile reaproveitava `build/csrc`, `simv`, `simv.daidir` quando `afib_params` mudava (corrigido em `6a1de59`). Falta verificar quais regressões anteriores à correção podem ter rodado com o modelo DPI antigo.
2. **Origem do golden dos 48 testes não clínicos** (19 janelas sintéticas da regressão 57/57): documentar de onde vem o esperado.
3. **`make prove-acc` sai com código 0 com bins não provados** (conv2 ACC_TOP5/ACC_LOW5 NOT proven; cone ch 4 pos 497 OPEN); deveria falhar.
4. **3a/3b na Tab. 7.2:** separar o item 3 em 3a/3b para as pendências acima (decisão de 2026-11-21 foi não renumerar os 21 itens; revisar).
- Item 6 não iniciado. Push: o autor faz.

## 9. Atualização — pendência 1 do §8 (bug de cache do VCS) fechada (2026-11-21, sessão "bug-cache-vcs")

- **Conclusão:** as regressões 57/57 e a cobertura 95,25 % / 95,97 % citadas são anteriores ao `6a1de59`, mas foram **reproduzidas em build limpo no HEAD `e3f5754`** com resultado idêntico. Os números documentados ficam como estão. Isso não prova que os logs originais eram válidos: a árvore do frontend não estava commitada na hora da rodada, e `rtl/afib_params.svh` foi regravado às 14:36:46, depois dela. O que vale é a reprodução.
- **Mecanismo:** o VCS recompila `afib_ref_model.o` só quando o `.c` muda. O header `afib_params.h`, incluído via `-I` (`afib_ref_model.c:26`), não é rastreado. Com `build/csrc` antigo e o svh trocado, o RTL fica com o hash novo e o M2 com o velho. O fix (`Makefile:67-68`) apaga csrc, simv.daidir e simv sempre que o header é regenerado.
- **O bug falha alto:** DPI ≠ RTL dispara `uvm_fatal` TP23 no tempo 0 (`afib_scoreboard.sv:86-90`; o scoreboard existe em todos os testes, `afib_env_cfg.sv:13`). simv inteiro velho com vetores v18 dá erro TP23 (`afib_scoreboard.sv:263`). Header sem re-hash faz o gerador abortar (`gen_tb_vectors.py:166-169`).
- **Inventário e classe:**

  | Log | Gerado | Classe | Re-rodada |
  |---|---|---|---|
  | `evidencias/regress_v18/` (frontend 57/57, urg 95,25/95,97) | 13:36–13:54 (`comp.log:7`, `urg_dashboard_raw.txt:3`) | pré-fix | idêntica (fe_rerun) |
  | `phase2_uvm_regress_stdout.log` (af_soc_v18 57/57) | 01:22:31 (`:28`) | pré-fix | idêntica (soc_rerun) |
  | `phase5b_uvm_afib_golden_ecg_firmware32.log` (32/32) | ~02:53 | pré-fix, com prova de hash em execução (`:23`, RTL == M2 == 4ebf3ff6) | não rodada (decisão do autor) |
  | GLS, Formality, 78/78, prove-acc | — | não se aplica (sem DPI-C: `backend_v18/Makefile:88,105,117`; Python) | — |
  | `handoff_cap5.md:114` (57/57; documento histórico, não reescrito) | 21/11; é a mesma regressão do `phase2_uvm_regress_stdout.log` (v18) | pré-fix | idêntica (soc_rerun) |
  | `tb/cov/README.md` (99,17 %), frontend e cópia `af_soc_v18` | 17/11, compilado às 11:02:47 (`build/regress_final.out:6`); **v17 (`772D2AC1`)**, hash inferido (`build/acc_reach_smoke.json:2`, local e não versionado; svh em `53afa85`), porque o log não grava o hash | histórico (v17) | não se aplica; aviso no topo dos dois READMEs |

- **Testes negativos** (cópias `git archive` do HEAD, fora do repo):
  - n1 (header v17b no DPI): 0/57 por TP23.
  - n2 (`AFIB_B_FC` −1990, hash mantido): 12 PASS / 45 FAIL, todos no CP8 com delta +1.
  - n0 (Makefile `6a1de59^`, v17b → v18): 0/57, DPI não recompilado.
  - n0c (controle): 57/57.
- **Limite da guarda TP23 (registrar):** o TP23 compara só o `#define AFIB_PARAM_HASH32`, não o conteúdo do header. O hash cobre format, shift1–3, SHIFT_GAP, w1–3, b1–3, w_fc e b_fc (`afib_golden.py:158-166`). **Não cobre** `AFIB_ACC_MIN/MAX` (`afib_ref_model.c:30-31`), a *tag* de versão nem as constantes estruturais do RTL. Um campo alterado sem mudar o hash só é detectado pela comparação de valores (CP8 no n2).
- **Ponto cego (sem resolver; é a pendência 2 do §8):** as 48 execuções sintéticas acompanham qualquer svh coerente. Só os 9 runs com ECG e os hashes amarram a rodada ao v18.
- **Arquivos:** `scripts/cache_vcs_rodadas.sh` (comandos; `S` e `R` no topo), `scripts/cache_vcs_compara.py` → `dados/cache_vcs_compara.txt` (todas as conferências OK), `evidencias/cache_vcs/{fe_rerun,soc_rerun,n1,n2,n0,n0c}/` (3,6 MB; exceções no `doc/ml_spec/.gitignore`, sem `add -f`).
- **Verificação final:** sha256 de todos os `afib_params.{svh,h}` e dos dois Makefiles, `git status --ignored` e a impressão digital dos `build/` originais iguais antes e depois.
- Pendências 2–4 do §8 continuam abertas. Item 6 não iniciado. Não tocado: `ml/vf/target_hw_v2/`. Push: o autor faz.
- **Correção (commit posterior ao `06289d0`):** a tabela acima dizia "17/11, v17b" para o `handoff_cap5.md:114` e para o `tb/cov/README.md`. O primeiro é v18 (21/11); o segundo é v17 (`772D2AC1`). Não houve commit do `rtl/afib_params.svh` do frontend em 17/11 entre 11:02 e 11:32: o primeiro commit que o toca é `53afa85`, às 16:59. Mudanças não commitadas nesse intervalo não são determináveis pelo git.
- Referências indefinidas do ml_spec (`ml:chap:fv_auditoria`, `ml:chap:fv_target_hw`): já registradas (§5, l. 84 e 90; `rastreabilidade.md:334`). Resolvem-se com os caps. 8 e 10.

### Para a próxima sessão (pendências do §8 ainda abertas)
1. Pendência 1: **fechada** (acima).
2. Pendência 2 do §8 (origem do golden dos 48 testes não clínicos): aberta. Ver também o ponto cego acima.
3. Pendência 3 do §8 (`make prove-acc` sai com 0 com bins não provados): aberta. **Relevante para ela:** `AFIB_ACC_MIN/MAX` (`afib_ref_model.c:30-31`) e as constantes estruturais do RTL estão fora do `param_hash32` (`afib_golden.py:158-166`). Mudança nos limites do acumulador (conv2 ACC_TOP5/ACC_LOW5) não é detectada pela guarda TP23, só pela comparação de valores.
4. Pendência 4 do §8 (3a/3b na Tab. 7.2): aberta.
- Item 6 não iniciado. Push: o autor faz.

## 10. Atualização — pendência 3 do §8 (`make prove-acc` e waivers de cobertura) (2026-11-21, sessão "prove-acc")

- **Aviso sobre os números acima:** o "95,97 % waived" dos §§7 e 9 (l. 110, 140, 147) **não vale para o v18**. Os registros ficam como estão (histórico); a correção está nos documentos vigentes (cap. 7, `lacunas.md`, `rastreabilidade.md`, avisos dos `tb/cov/README.md`). Número de cobertura do v18: **95,25 % bruto**, sem número com waivers.
- **Waivers W1/W2 (conv2) no v17 (`772D2AC1`): provados no sentido do solver.** O log de 17/11 (`hw/af/frontend/build/prove_acc.log`) fecha 27/27 cones (11 LP, 16 MILP infactível). Foi reproduzido cone a cone numa cópia de `53afa85`. Os 11 LP têm `res.status` = 0 (ótimo; `evidencias/prove_acc/v17_772D2AC1_lp_status.json`). Ressalvas: HiGHS, ponto flutuante, sem certificado exato; o log não grava o hash; o JSON original foi sobrescrito em 21/11 14:03. **W3–W5 nunca foram provados** (só existe o smoke de 5 s).
- **No v18 (`4EBF3FF6`), W1/W2 são refutados:** 9 testemunhas do MILP, passadas no `afib_golden`, atingem conv2 ACC_TOP5 (5 janelas, até +43 816, borda +43 672) e ACC_LOW5 (4 janelas, até −71 740, borda −71 500) (`evidencias/prove_acc/v18_4EBF3FF6_witness.json`). O `.el` e os READMEs restringiam os waivers a `772D2AC1`, mas eles eram aplicados ao banco do v18.
- **Bound analítico** (`scripts/conv2_acc_bound.py` → `dados/conv2_acc_bound.txt`): pior caso |acc| da Conv2 = 103 980 < 2^20 (9,9 %), inclusive somas parciais. Justifica ausência de estouro de 21 bits, **não** justifica nenhum bin LOW5/TOP5 (as bordas são 5 % do próprio intervalo). O RTL não tem `ACC_MIN/MAX`: tem `ACC_WIDTH` (`afib_pkg.sv:65`) e `ACC_LIMIT` (`:359`); `AFIB_ACC_MIN/MAX` estão no DPI (`afib_ref_model.c:30-31`) e em cópias Python. Nenhum entra no `param_hash32`.
- **Não existe bin de overflow** entre os não cobertos dos 95,25 %. O equivalente são as SVA `SVA_ACC_NO_WRAP`/`FM_ACC_NO_WRAP_A`, fora do score de grupos.
- **Correção do `prove-acc` (`b03715d`):** exit ≠ 0 se (a) um bin tentado não estiver provado, (b) um waiver PROVEN da tabela do cabeçalho do `.el` não for tentado (tabela × exclusões conferidas nos dois sentidos), (c) o hash do `.el` diferir do svh, (d) um LP não terminar ótimo (o cone fica OPEN). **Exit 0 significa "os waivers PROVEN estão provados", e não "o número com waivers é válido"** (W3–W5 são review notes e não são conferidos). Validação: v18 → ≠0; v17 → 0; v17 `--attempt-conv3` → ≠0; LP forçado → ≠0 (`evidencias/prove_acc/validacao/`).
- **Guarda do `.el` em `make cov`/`verdi-cov` (`438cfbf`):** waivers só com hash igual ao do svh; senão só o relatório bruto, e um `build/urgReport` antigo vai para `urgReport.STALE` (`evidencias/prove_acc/guarda_el/`).
- **Conferidor:** `scripts/confere_cobertura_docs.py` → `dados/confere_cobertura_docs.txt`. Falha se o número com waivers aparecer fora de `handoff_*.md`, `evidencias/` e `dados/`, e confere os extremos das testemunhas citados nos textos.
- **Fonte trocada:** `rastreabilidade.md` cita `regress_v18/acc_reach.json` como registro completo; `regress_v18/prove_acc_stdout.txt` é parcial (texto de Makefile colado, 6 de 27 linhas) e não foi reescrito.

- **Testemunhas no RTL (`16bf0d8`):** teste dirigido `afib_acc_witness`, fora da regressão de 57, com conjunto M1 separado (`tb/scripts/gen_acc_witness_vectors.py`). Nas duas árvores: TP23 RTL == M2 == 4ebf3ff6; 9/9 janelas carregadas e PASS (RTL == M1 == M2), CP1–CP9 sem erro; no banco de cobertura do próprio teste, conv2 ACC_TOP5 = 5 e ACC_LOW5 = 4 hits (`evidencias/acc_witness/`). **Os bins são atingíveis também no RTL.** Sem merge com o banco da regressão.
- **Re-rodada dos 57 depois do teste (`16bf0d8`):** 57/57 nas duas árvores; pares, placares por run e linha Total (GROUP 95,25) idênticos aos do `06289d0`; o relatório waived não é mais gerado (guarda) (`evidencias/regress_57_16bf0d8/`).
- **Pendência 3: FECHADA (decisões do autor, 2026-11-21).**
  - **W1/W2 ficam no `.el`** (histórico do v17). Comentário no topo de `tb/cov/afib_cov_waivers.el` (frontend e `af_soc_v18`, idênticos): válido só para `772D2AC1`; no v18 W1/W2 refutados (RTL: `afib_acc_witness`, `16bf0d8`) e W3–W5 nunca provados. A guarda (`438cfbf`) continua impedindo a aplicação ao v18. Conferido com o comentário, em cópias `git archive` (`evidencias/prove_acc/validacao/`, `guarda_el/`): `make prove-acc` v18 → 2 e v17 → 0; `make cov` v18 → só o bruto e `.STALE`, v17 → os dois relatórios (saída do urg igual à anterior).
  - **`afib_acc_witness` fica fora do fechamento de cobertura.** O número de cobertura do v18 continua sendo 95,25 % bruto, da regressão de 57. Fechar cobertura por teste dirigido (merge do banco do teste, ou o teste na regressão) fica como trabalho futuro.
  - Cap. 7 (`07_matriz.tex`, Tab. de equivalência): acrescentado que os bins também são atingidos no RTL pelo teste dirigido, que as janelas são testemunhas do *solver* (entradas adversariais, não ECG) e que o teste não entra no 95,25 %.

### Para a próxima sessão
1. **Pendência 2 do §8:** origem do golden dos 48 testes não clínicos (19 janelas sintéticas da regressão 57/57). **Ponto cego registrado na §9:** as 19 janelas são regeneradas do `rtl/afib_params.svh`, então as 48 execuções sintéticas acompanham qualquer svh coerente; só os 9 runs com ECG e os *hashes* amarram a rodada ao v18.
2. **Pendência 4 do §8:** 3a/3b na Tab. 7.2.
- Trabalho futuro (não é pendência): fechar cobertura com o teste dirigido `afib_acc_witness`.
- Item 6 não iniciado. Push: o autor faz.

## 11. Atualização — pendências 2 e 4 do §8 (2026-11-21, sessão "golden-48-testes")

### Pendência 2 (origem do golden dos 48 testes não clínicos): FECHADA (aprovada pelo autor)
- **São dois conjuntos de 48.**
  - **GLS:** 48 janelas **clínicas** congeladas (`ml/af/target_hw/src/tb_vectors`, `211f08f`; 32 balanceadas, as 16 primeiras de cada rótulo, e 16 de fronteira minadas pelos logits v18). O `tb_gls.sv` lê `cp9_pred.hex` (l. 71, 92), não usa DPI nem lê `meta.json`.
  - **Regressão:** 16 testes × 3 sementes, sem vetor clínico. O esperado vem do svh, via M1 sintético (`gen_tb_vectors.py`, regenerado em `Makefile:66-69`) ou via M2 (DPI-C). A amarração ao v18 é circular. Dependem das 19 janelas sintéticas `smoke_zero_window`, `pad_flush_impulse`, `reset_any_state`, `multi_window` e `param_consistency`. O TP05 `afib_golden_ecg` (clínico) usa as mesmas 48 janelas do GLS.
- **Origem dos vetores do GLS:** `export_weights.py` (sha256 `d60efdb1…`, igual em `e12525a` e no HEAD), padrões 32/16; `.pth` v18 `3e9f58c3…`; 4EBF3FF6; log `evidencias/export_v18.log:1,44,52-53`. A linha de comando não foi registrada e o AFDB não tem hash. Cópia byte a byte de `staging/v18`; sem mudança desde `211f08f`. Novo: `evidencias/gls_v18_vectors_sha256.txt` (144 arquivos: `in.hex`, `cp9_pred.hex` e `meta.json` das 48 janelas; o `INPUTS_SHA256.txt` do back-end só cobria o manifest e o `expected_outputs.hex`).
- **Controle negativo:** previsto offline (modelo bit-true com o svh `772D2AC1` de `53afa85` nas entradas v18). Deu os mesmos 13 FAIL do log, janela a janela (win_000–002 e 10 das 16 de fronteira); os logits v17 ≠ v18 nas 48/48. ~~O script e a saída ficaram só no scratchpad da sessão (não versionados).~~ **Resolvido:** `scripts/gls_negctl_v17_previsto.py` → `evidencias/gls_negctl_v17_previsto.txt`.
  - Entradas: svh v17 de `analises/v17_reexport/`, idêntico ao de `53afa85`, sha256 `899c673f…`. O sha256 de cada entrada está no topo da saída.
  - Contagens calculadas e comparadas só com o log real, janela a janela: resumo nas l. 109–112 (`resultado: OK`).
  - Saída determinística: 2 rodadas sem diferença no `diff`.
  - Teste negativo (log adulterado em win_005, fora do repositório): rc 1.
- **Texto da limitação** aplicado em `07_matriz.tex` (item "Limite do GLS"), `hw/af/backend_v18/README_v18.md:8` e `lacunas.md` (bloco do item 4).
- **Registrados em `lacunas.md`, sem corrigir:** hash ausente nos `sim.log` (`VERB=UVM_NONE`); janela `extreme` não gerada no v18 (+50 638 < +99 379; TP07 só DPI, `uvm_warning`); comparação de `cp8_logit` no `tb_gls` (trabalho futuro).

### Pendência 4 (3a/3b na tabela das pendências da FA): FECHADA
- A tabela é a **Tab. 7.5** (`ml:tab:mat_pend_fa`, Seção 7.2); a Tab. 7.2 do PDF é a de custo. Os outros itens não foram renumerados (mesmo padrão do 17a/17b da FV).
- `07_matriz.tex`: item 3 → **3a** (RTL e regressão v18, Resolvido, os mesmos commits) + **3b** (verificação complementar: cache do VCS §9, `prove-acc`/waivers §10, origem do golden §11; Resolvido). "14 pendências"; "itens 1, 3a, 3b e 4 resolvidos"; ordem FA 1 → 2 → 3a → 4 → 3b; item 1 "libera os itens 3a e 4"; item 5 "depois do item 3b"; item 6 "Item 3a".
- `lacunas.md`: a decisão está registrada no bloco "Cap. 7 — prioridades"; as linhas antigas ficam como registro.
- Conferido: 2 compilações com `pdflatex`, só as 4 referências indefinidas conhecidas (`fv_auditoria` ×3, `fv_target_hw`), 0 overfull; `confere_cobertura_docs.py` OK e `confere_backend_docs.py` com 0 divergências; tabela conferida em PNG.

### Estado e próxima sessão
- **Item 3 (3a e 3b) fechado.** Todas as pendências do §8 estão fechadas (1: §9; 2 e 4: aqui; 3: §10).
- **Próxima sessão: FV, item 16** (ordem da FV: 16 → 15 → 14 → 18 → 17a).
- Item 6 não iniciado. Não tocado: `ml/vf/target_hw_v2/`. Push: o autor faz.

## 12. Atualização — FV, item 16 (revalidação de baseline e baseline_leakage) (2026-11-22, sessão "fv-item16")

- **Feito.** `ml/vf/baseline_rotulos/` (`PROTOCOLO.md`; cópias dos dois scripts com rótulo por janela, `DIFF_original.md`). Commits:
  - `ca503b9`: desenho congelado (protocolo, scripts, contagens);
  - `32eb93b`: `avalia.py` e `roda_treinos.sh`, escritos depois de `ca503b9` e antes do controle;
  - `9a0c84a`: resultados.
- **Decisões do autor (D16-1 a D16-8, no PROTOCOLO §2):**
  - o rótulo corrigido é a definição do Phukan aplicada às anotações, não o protocolo da v2, e por isso a dependência do item 15 cai;
  - `(VT` conta em todos os registros;
  - mesmos registros do original;
  - 5 sementes com determinismo;
  - `original_filtrado` não roda, porque a correção é pura exclusão;
  - `(N` do CUDB excluído;
  - aux da classe 0 = `(VT`/`(VFL`/`(VF`/`(VFIB`, com a convenção WFDB;
  - critério do §6 com ±0,005, ddof = 1 e 4/4; split do leakage com `random_state=42`.
- **Resultados** (Tab. `ml:tab:mat_fv_baselines`; `lacunas.md`, bloco FV):
  - o controle reproduz o histórico (4/4; a acurácia do leakage só reproduz dentro do arredondamento);
  - corrigido: strict acc 0,906, recall VT/VF 0,862; leakage 0,993 e 0,936;
  - inflação da acurácia +0,086 → +0,087; inflação do recall VT/VF +0,24 → +0,07, com IC 95 % de −0,11 a +0,22 (*post-hoc*);
  - no strict corrigido, o erro se concentra no 108 (Normal → Ruído).
- **Limitação principal:** o treino de VT/VF tem 72 das 74 janelas do cu01, e o teste tem 2 pacientes.
- **Determinismo:** 1 rodada repetida, idêntica (`evidencias/baseline_rotulos_determinismo.txt`).
- **Fora do git:** `data/` (sha256 em `evidencias/baseline_rotulos_dados_sha256.txt`), `logs/` e os `.h5`.
- Não tocados: `ml/vf/target_hw_v2/`, os scripts e resultados originais dos baselines e os números congelados da FA.
- **Cap. 7:** a tabela nova `ml:tab:mat_fv_baselines` (Tab. 7.7) e o parágrafo da revalidação ficam depois da Tab. 7.6, na Seção 7.2.2. Se entrassem depois da "Nota sobre as métricas de teste", renumerariam as Tabs. 7.2–7.6, que são citadas pelo número em `confere_backend_docs.py`, `rastreabilidade.md`, `lacunas.md`, nos handoffs e no `PROTOCOLO.md` congelado. As células de baseline/FV da Tab. 7.1 apontam para a 7.7.
- **Compilação:** 2 passadas, 0 *overfull*, 3 referências indefinidas (`fv_auditoria` ×2 e `fv_target_hw`; uma `fv_auditoria` saiu com a célula "revalidação pendente"). Os 2 conferidores deram OK. Registrado, sem corrigir: a Tab. 7.5 (longtable) deixa um cabeçalho repetido sem linhas no topo da p. 65. Isso já acontecia no HEAD anterior (`9a0c84a`, compilado de uma cópia `git archive`).

### Próxima sessão
- **FV, item 15** (`target_hw_v2`; ordem: 15 → 14 → 18 → 17a). O PROTOCOLO.md da v2 ainda tem D1–D6 abertas.
- Item 6 não iniciado. Push: o autor faz.

## 13. Atualização — FV, item 15 (`target_hw_v2`), até a PARADA 1 (2026-11-22, sessão "TCC2-FV-15")

- **Estado: PARADA 1** (contagens prontas, nenhum treino, nenhum script de treino escrito). Aguardando o autor.
- **Commits:**
  - `0b5c669`: Fase 0 como estava, com o `.gitignore` local; os 10 hashes do PROTOCOLO conferem;
  - `6609f40`: decisões D1–D10, regra da poda, interpretações de implementação e correções do §13 (antes de contar);
  - `0921afa`: E2–E6 (dados, contagens, `split_v2`, cache, cronômetro, conferidor).
- **Decisões (PROTOCOLO §12.1):**
  - D1: VT fora do treino; no teste, fração da VT classificada como FV.
  - D2: CUDB fora de `[...]` excluído; VFDB co-primária; métricas por base.
  - D3: ruído somado.
  - D4: só para o 17a.
  - D5: números antigos como relatados.
  - D6: s1/s2 do denso no teste, como descritivo.
  - D7: o 15 termina no PyTorch; a regra de precisão do hls4ml é commitada antes do 1º acesso ao teste.
  - D8: scripts do experimento em `src/`, conferidores em `doc/ml_spec/scripts/`.
  - D9: sem `hls/smoke_phase0/`.
  - D10: `~` ignorado e contado.
  - Poda: T₁₀₅ = 6,94 h → **105** *fine-tunes* (`dados/cronometro_target_hw_v2.txt`).
- **Contagens:** PROTOCOLO §12.2 e `ml/vf/target_hw_v2/results/contagens_v2.txt`.
  - Teste: 17 sujeitos, 6 com FV; 0/1/2/VT = 3350/222/1117/265.
  - Validação final: fold4.
- **Achados para o autor decidir (em `lacunas.md`, bloco FV/item 15):**
  1. a co-primária VFDB do teste tem 1 paciente com FV (vfdb_426, 158 de 222);
  2. descartes de FV por NaN (saturação −2048) na CUDB, inclusive com NaN só no histórico: 21 de 243 no teste;
  3. o mitdb_105 saiu do teste: a justificativa da D5 no §10 não vale mais; a D5 continua.
- **Registrados para corrigir antes da entrega (não corrigidos):** a atribuição do Ruído do item 16 ao Phukan (`07_matriz.tex:277`) e o bloqueio desatualizado do 17a (`07_matriz.tex:248`).
- **Próximos passos (depois da aprovação da PARADA 1):** E7 (`train.py`, `prune.py`, `avalia.py` commitados antes de rodar), E8 (CV do denso, 15 rodadas), E9 (poda, 105), PARADA 2 antes do teste e E10 (teste único, cap. 7, handoff).
- Fora do git: `data/raw/` (136 MB, sha256 contra a PhysioNet) e `data/cache/` (318 MB, sha256 no `MANIFEST.sha256`). Push: o autor faz.
- **Acréscimo (mesma sessão):** saturação conferida. Nos registros da CUDB, os dois trilhos do ADC são atingidos (−2048: 35 662 amostras; +2047: 30 423; os dois em 27 registros), e −2047 só 10 vezes (`ml/vf/target_hw_v2/results/contagens_v2.txt:56-57`).
- **Trava da D7, obrigatória antes da PARADA 2:** a regra de escolha da precisão do hls4ml na fold4 tem de estar commitada **antes do primeiro acesso ao teste**. Sem esse commit, o teste do csim (17a) não é permitido. O §9 do PROTOCOLO (l. 147) tem uma regra incompleta: falta desempate entre I = 6 e I = 8, falta o que fazer se nenhum W passar e falta definir o S de referência. Pergunta ao autor na PARADA 1.
- **Acréscimo (mesma sessão, depois da aprovação da PARADA 1):**
  - `529125d`: decisões da PARADA 1 e regra completa da D7, no PROTOCOLO §12.3:
    - guarda por classe;
    - filtro do `target_hw` antigo;
    - co-primária VFDB = OOF do CV;
    - teste por sujeito e macro;
    - NaN descartado;
    - "10 h" = tempo de relógio.
  - `eb0c9a4`: C3 independente, 30/30 OK, controle negativo 10/10 (`evidencias/target_hw_v2_c3_independente.txt`).
  - `ca4273d`: E7 (`train.py`, `prune.py`, `avalia.py`, `roda_fase1.sh`), commitados antes de rodar.
  - **E8 + E9 em execução** desde 2026-11-22, destacadas com `nohup setsid`:
    - log em `ml/vf/target_hw_v2/logs/fase1/roda_fase1.log`;
    - o script retoma do ponto onde parou: basta rodar `bash src/roda_fase1.sh` de novo.
  - Depois: `python src/avalia.py` → `results/cv_resumo.*` → PARADA 2. **Nenhum acesso ao teste.**
- **Acréscimo (2026-11-22, retomada da E9):**
  - A 1ª execução do executor completou a E8 (15/15, todas íntegras: sha256 do `.pt` = MANIFEST = `resumo.json`, sha256 do `val_pred.npz` confere) e parou ao entrar na E9, por um `printf '%.2f'` que depende da locale (pt_BR) em `src/roda_fase1.sh:22` (`logs/fase1/roda_fase1.log:18`). Nenhuma poda rodou; não havia rodada parcial.
  - `066447d`: E8 commitada (resumos, históricos, logs, MANIFEST; `.pt` e `.npz` fora do git).
  - `c686365`: executor com a lista literal das 7 retenções (iguais às de `PROTOCOLO.md:138` e `src/prune.py:33`), com linha no §13 do PROTOCOLO.
  - `b738fe7`: `avalia.py` informa a época de parada (melhor/épocas) de cada rodada densa e de poda.
  - **Limitação registrada (lacunas.md):** o *early stopping*, a escolha do checkpoint e a regra da poda usam S na mesma dobra de validação cujas predições compõem a OOF; a OOF (inclusive a co-primária VFDB) e a comparação entre retenções têm viés otimista. Não corrigido.
  - E9 relançada com `nohup setsid`, log em `ml/vf/target_hw_v2/logs/fase2/roda_fase2.log`. Para retomar se cair: `bash src/roda_fase1.sh` de novo (pula o que tem `resumo.json`; rodada parcial vai para `_parciais/`, sem apagar). **Nenhum acesso ao teste.**
- **Acréscimo (2026-11-23): E9 concluída — PARADA 2.**
  - `0f6235c`: 105/105 *fine-tunes* (íntegros: sha256 do `.pt` = MANIFEST = `resumo.json`; `val_pred.npz` confere; log termina normalmente), `results/cv_resumo.{json,txt}`. E9 de 20:29:43 a 01:16:37 (`logs/fase2/roda_fase2.log`).
  - Regra da poda: S_ref 0,9941, Se_ref 0,9943; passam r ∈ {1,0; 0,75; 0,5; 0,4}; **escolhida r = 0,40**, canais (6, 12, 19), 1875 parâmetros, 212 457 MACs (`results/cv_resumo.txt:24,28`).
  - Co-primária VFDB OOF: denso s0 Se_macro 0,9984, Sp 0,9743; podado r = 0,40 s0 Se_macro 0,9979, Sp 0,9600 (`cv_resumo.txt:15,29`).
  - Candidatos congelados (`cv_resumo.txt:32-35`): denso f4 s0/s1/s2 e `weights/poda_r0.40_f4_s0_20261122.pt` (S_val 0,9793).
  - Achados para o autor (lacunas.md, 2026-11-23). Nenhum foi corrigido.
  - Próximo: script de avaliação do teste (E10) proposto na PARADA 2, para aprovação antes do único acesso ao teste. **Nenhum acesso ao teste até lá.**
- **Acréscimo (2026-11-23): PARADA 2 aprovada; E10 (teste único) executada. Parado antes do cap. 7.**
  - `35416a2`: verificação (lacunas) de que a VT não entrou no S do CV (dobras sem rótulo 3; S sem AUC).
  - `e629c2a`: `src/avalia_teste.py`, commitado antes de rodar. Fumaça no scratchpad, com teste sintético da fold3: OK. Aborta com S adulterado em 2e-6, recusa reexecução e para sem métricas com o hash adulterado.
  - `6c01ec2`: resultado. Teste aberto uma vez em 2026-11-23T02:22:07 (`ml/vf/target_hw_v2/results/fase4/TESTE_ABERTO.txt`). Pré-voo com |ΔS| = 0 nos 4 modelos; hash de conteúdo e contagens conferem (`results/fase4/teste_resumo.txt:4-10`).
  - Números (`results/fase4/teste_resumo.txt`):
    - denso s0: S 0,9898, Se_macro 0,9882, Sp 0,9915 (l. 13);
    - podado r = 0,40: S 0,9765, Se_macro 0,9628, Sp 0,9904 (l. 52);
    - IC 95 % e diferença pareada nas l. 65-67. A diferença em S é [−0,0360; −0,0001].
  - **Próximo (não iniciado):** cap. 7 (`07_matriz.tex:49, 246`) com pdflatex e conferência visual, lacunas, fechamento do handoff. **O teste não pode ser reaberto**: `results/fase4/` existe e o script recusa.
