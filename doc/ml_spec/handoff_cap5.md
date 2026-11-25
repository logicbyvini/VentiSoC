> **Documento histórico.** Flush resolvido em 2/2/2 (spec rev. 1.4); números de ciclos e MAC aqui refletem a rev. 1.3.

# Handoff — sessão f7b9e944 (2026-11-21), capítulo 5

Este é o único arquivo escrito em `doc/ml_spec` depois do checkpoint do capítulo 5. O conteúdo da §1.3 (ordem dos eventos) é **novo** e **ainda não está** em `lacunas.md`, `divergencias_tcc.md`, `rastreabilidade.md` nem no capítulo 5. Cabe à próxima sessão registrá-lo, conferindo cada escrita com grep.

Convenções: caminhos relativos à raiz do repositório. Linhas de transcript são 0-based (`enumerate` sem `start`). Horários com `Z` são UTC; os demais estão em −03.

---

## 1. Reverificação 2b: checkpoint v17, parâmetros do back-end e ordem dos eventos

### 1.1 Teste pedido: reexportar o arquivo atual do v17 e comparar com o HEAD

Comando, executado em 2026-11-21 a partir de `ml/af/target_hw/src` (export autorizado pelo autor):
```
/home/physicsofsemiconductors/.conda/envs/spyder-env/bin/python export_weights.py \
  --version-tag v17_TapeOutCandidate_SAM_CleanDSP_60HzASIC \
  --out-dir doc/ml_spec/analises/v17_reexport
```

| Item | Valor |
|---|---|
| Checkpoint lido | `ml/af/target_hw/weights/v17_TapeOutCandidate_SAM_CleanDSP_60HzASIC/afib_golden_model.pth`, sha256 `f000f513506645b4837942b7c0a85b60e52e486505192d71a33dbbacfcfb3956` |
| Mesmo blob no git | `git show 53afa85:<mesmo caminho> \| sha256sum` dá `f000f513…`. É o único commit que adiciona o arquivo (`git log --all`), e o blob é o mesmo em `main`, `origin/main`, `fpga-af-v18` e na tag `af-v18` |
| `.svh` gerado | `doc/ml_spec/analises/v17_reexport/afib_params.svh`, sha256 `899c673fdf8759b56a71134c8a583fb04351ce2433879318acf6d1dc934e6e90` |
| Comparação com o HEAD | `diff` contra `git show 829c73a:hw/af/frontend/rtl/afib_params.svh` (sha256 `899c673f…`, igual ao de 53afa85): **sem diferenças** (hash `772D2AC1`, τ = +0,2405) |
| `.h` gerado | sha256 `ccda86ff520da86aeec308906d7143b344556c9869be15e8423a51750f757702`, igual a `git show 829c73a:ml/af/target_hw/src/afib_params.h` |
| Log | `doc/ml_spec/analises/v17_reexport/export_v17.log`, sha256 `59af62f7701e1184bf25e9f07890484196584afc76ee5db8f39c3162298cf89b` |
| Teste (6638 janelas), FP32 | G-Mean 69,43 / Se 56,26 / Sp 85,67 / F1 63,32 / AUC 82,85 |
| Teste, INT8 bit-true | G-Mean 69,37 / Se 56,53 / Sp 85,12 / F1 63,23 / AUC 82,78; concordância 98,96 %; 6638 logits PyTorch × NumPy idênticos |

**Controle** com o mesmo código: o v17b (`ml/af/target_hw/weights/v17b_TapeOutCandidate/afib_golden_model.pth`, sha256 `198b0efc…`) foi reexportado para `doc/ml_spec/analises/v17b_reexport/`.
- `.svh` sha256 `113a2ec7d620d75129356957bec2e88422147429ca706ea03a74b7caf03e5562`, idêntico a `ml/af/target_hw/src/afib_params.svh` (`942D22C3`, τ +0,2697).
- Log sha256 `09cd8d63bb8731197325ce4ad801e81f6deb70c8f3caf425f8c78d8e887b154b`.
- FP32: 88,43 / 95,94 / 81,50 / 97,08 (igual ao `medical_metrics.txt` do v17b). INT8: 89,13 / 95,83 / 82,91 / 97,08.
- Portanto, o export atual reproduz o que foi gravado, e o recálculo de τ não explica τ 0,2405 × 0,2697.
- `git diff 829c73a -- ml/af/target_hw/src/dsp_pipeline.py` mostra só refatoração (ids, canal, constantes de divisão, ECG2), sem mudança de processamento.

**Leitura do teste:** o `.svh` bateu. Portanto, o arquivo atual chamado v17 é o checkpoint que gerou os parâmetros `772D2AC1` do RTL e do back-end. Ele **não** é o modelo das métricas "v17" (88,43), que o v17b reproduz.

### 1.2 Métricas "v17" registradas (item a)

Antes de o v17b existir (o v17b é de 2026-11-18), as métricas "v17" já constavam em três lugares:
- `git show 829c73a:doc/ml_docs/af_training_rca/README.md`, l. 54: Acc 87,29, Se 95,94, Sp 81,50, F1 85,81, AUC 97,08, G-Mean 88,43, limiar 0,567, VP/FP/VN/FN 2551/736/3243/108;
- `git show 829c73a:ml/af/target_hw/src/train.py`, l. 23–25 (docstring);
- `git show 53afa85:doc/hw_docs/spec_af/af_spec.tex`, l. 213–237 (τ +0,2697, "Epoch 60 selected").

`ml/af/target_hw/metrics/v17b_TapeOutCandidate/medical_metrics.txt` (mtime 2026-11-18 07:37) traz exatamente esses valores, com a mesma matriz de confusão. **"O v17b reproduziu as métricas do v17" se sustenta.** A §1.3 mostra que ele reproduziu também os parâmetros INT8.

Já em 2026-11-17, a README raiz (`git show 829c73a:README.md`, l. 307) registrava τ 0,2405 no RTL × 0,2697 no relatório e atribuía a diferença ao recálculo de τ.

### 1.3 Ordem dos eventos (evidência nova desta etapa)

**Achado principal:** existe uma cópia do export do v17 **original**, gravada no git.
- `git show 53afa85:ml/af/target_hw/weights/quantized_weights/afib_params.svh`, sha256 `5babbed26bcfe77ae047c0e40796164e07f1cfead8a89ea86838435716039f6a`.
- Cabeçalho: `v17_TapeOutCandidate_SAM_CleanDSP_60HzASIC`, τ +0,2697, formato antigo (sem linha de hash).
- **O corpo de parâmetros (tudo, exceto comentários e linhas de identidade) é idêntico ao do v17b** (`942D22C3`, `ml/af/target_hw/src/afib_params.svh`): `diff` com 0 linhas de 53.
- Contra o `772D2AC1`, o mesmo corpo difere em 86 linhas de diff.
- **Conclusão:** o v17b reproduziu o v17 original também nos pesos INT8, bit a bit.

Comando de comparação (cópias temporárias no scratchpad desta sessão; refazível pelo git):
```
body(){ grep -v '^\s*//' "$1" | grep -viE 'HASH32|SHA256|VERSION_TAG|ifndef SYNTHESIS|^`endif|^\s*$'; }
diff <(body <(git show 53afa85:ml/af/target_hw/weights/quantized_weights/afib_params.svh)) <(body ml/af/target_hw/src/afib_params.svh)   # vazio
```

Linha do tempo:

| Quando | Evento | Evidência |
|---|---|---|
| ≤ 2026-11-17T00:38:26Z | `hw/af/frontend/rtl/afib_params.svh` = export do v17 **original** (τ +0,2697, formato antigo). O arquivo lido nesse instante é byte a byte o mesmo `5babbed2…` acima | Transcript `~/.claude/projects/-home-physicsofsemiconductors-Projetos-VentiSoC-hw-af-frontend/6ef2b3b3-4f00-4ca6-8d24-71d6966b1d69.jsonl`, l. 49 (comando `cat -n rtl/*.svh` em `hw/af/frontend`) e l. 60. Saída persistida em `…/6ef2b3b3-…/tool-results/b76pdphp4.txt`, l. 678–755 (mtime 2026-11-16 21:38 −03) |
| 2026-11-17T00:43:32Z – 04:03:56Z | Nenhum transcript cobre essa janela (6ef2b3b3 termina às 00:43:32Z; 972178a5 começa às 04:03:56Z) | Varredura de todos os `.jsonl` em `~/.claude/projects/*VentiSoC*` |
| ≤ 2026-11-17T04:04:10Z | `hw/af/frontend/rtl/afib_params.svh` já contém `772D2AC1` (τ +0,2405, formato novo com hash). Esse export só pode ter vindo do checkpoint `f000f513…` (§1.1), que portanto já estava no lugar do v17 original | Transcript `…-hw-af-frontend/972178a5-9dd0-44e2-ac5e-79b3da956f96.jsonl`, l. 49 |
| 2026-11-17 16:59:11 −03 (19:59:11Z) | Commit **53afa85**. Contém: checkpoint v17 = `f000f513…`; `hw/af/frontend/rtl/afib_params.svh` = `772D2AC1` (sha256 `899c673f…`); `ml/af/target_hw/weights/quantized_weights/afib_params.svh` = export **original** (`5babbed2…`) | `git show -s 53afa85`; `git show 53afa85:<caminho> \| sha256sum` |
| 2026-11-17 17:02:24 −03 | Checkout `fv_algorithm → main`. Explica o mtime 17:02:24 do `.pth` do v17 e da pasta `quantized_weights`: **essas datas são de checkout, não de treino** | `git reflog --date=iso` |
| 2026-11-17T20:22:36Z (17:22 −03) | Sessão compara `weights/quantized_weights/afib_params.svh` (τ +0,2697) com `src/afib_params.svh` (τ +0,2405, `772D2AC1`): as duas versões coexistem | `~/.claude/projects/-home-physicsofsemiconductors-Projetos-VentiSoC-ml-af/0f233088-7dae-423b-9e81-230fb2d34001.jsonl`, l. 88–89 |
| 2026-11-17 17:45:56 −03 | Commit **829c73a** (HEAD de `main`). `quantized_weights/afib_params.svh` passa a ser a cópia de `772D2AC1` (`899c673f…`); o export original sai da árvore e fica só em 53afa85 | `git show -s 829c73a`; `git show 829c73a:… \| sha256sum` |
| 2026-11-18 07:28–07:37 −03 | Criados `weights/v17b_TapeOutCandidate_SAM_CleanDSP_60HzASIC/` (vazio, 07:28:17), `weights/v17b_TapeOutCandidate/` (07:31; `.pth` 07:37:17) e `metrics/v17b_TapeOutCandidate/` (07:37) | `ls --time-style=full-iso` |
| 2026-11-18T05:23Z em diante | Sessão de back-end trabalha com `772D2AC1` | `~/.claude/projects/-home-physicsofsemiconductors-Projetos-VentiSoC-hw-af-backend/59b0d210-a949-46c8-907a-a0455f7f0ca4.jsonl`, l. 94 |
| 2026-11-18 07:54:19 −03 | `weights/quantized_weights/afib_params.svh` sobrescrito pelo export do v17b (`113a2ec7…`, `942D22C3`) | mtime atual |
| 2026-11-21 09:57:41 −03 | Commit e12525a (branch `fpga-af-v18`, tag `af-v18`): o checkpoint v17 continua `f000f513…` | `git show -s e12525a` |

**O que isso estabelece:**
1. **A sobrescrita do checkpoint v17 ocorreu antes de 2026-11-17T04:04:10Z** (antes do commit 53afa85 de 16:59 −03), e não em 18/11. A data de 18/11 do relato é a da **descoberta**, compatível com o relato ("em 18/11 descobri…").
2. **O export do v17 original existia** pelo menos até 2026-11-17T00:38Z no RTL e até o commit 53afa85 em `quantized_weights`. Ele é bit a bit igual ao export do v17b.
3. **Entre 00:43Z e 04:04Z de 17/11, o `afib_params.svh` do RTL foi regenerado** a partir do checkpoint já sobrescrito, e o resultado foi `772D2AC1`. Não há transcript dessa janela, então **quem e com que comando: não determinado**.
4. O back-end (`772D2AC1`) usou, portanto, os parâmetros do checkpoint sobrescrito (G-Mean de teste 69,43 % FP32 / 69,37 % INT8), não os "pesos do v17 exportados antes da sobrescrita". Estes últimos são `5babbed2…`, cujo corpo é igual ao do v17b (`942D22C3`). **Essa parte do relato é contrariada.** A evidência é a da §1.1 mais a desta seção.
5. **Origem de `f000f513…`: não determinada.** O arquivo não é igual a nenhum outro checkpoint de `weights/` (sha256 comparados de v03 a v18). Treino 0,4307 de perda e AUC 95,38 no protocolo v18 (`doc/ml_spec/dados/af_avalia_checkpoints.txt`).

**Arquivos temporários** (scratchpad desta sessão, voláteis; refazíveis pelos comandos acima):
- `/tmp/claude-1000/-home-physicsofsemiconductors-Projetos-VentiSoC/f7b9e944-e12a-40d0-9115-b451c20c60fd/scratchpad/qw_53afa85.svh`
- `/tmp/claude-1000/-home-physicsofsemiconductors-Projetos-VentiSoC/f7b9e944-e12a-40d0-9115-b451c20c60fd/scratchpad/rtl_0038.svh` (ambos `5babbed2…`)

Sugestão para a próxima sessão: copiar `git show 53afa85:ml/af/target_hw/weights/quantized_weights/afib_params.svh` para `doc/ml_spec/evidencias/` e registrar o achado em lacunas.md, no §5.1 do divergencias_tcc.md, na rastreabilidade e na §5.4 do capítulo 5. Hoje a §5.4 diz "não foi possível determinar como nem quando"; a parte do "quando" agora tem limite superior (≤ 2026-11-17T04:04:10Z).

---

## 2. Latência (parágrafo para registro)

Fonte: `sw/af_v18/reports/divergencia_latencia.md` (sha256 `85811bb8d78174c3017b0a015a5e825931df35a92cadabcf590d482925ea66af`). Medida da sessão de FPGA com contadores de simulação nos pinos do núcleo.

A diferença entre o orçamento do spec (239 925 ciclos por janela, `sched_model.py`) e o GLS do back-end (240 922, +997) tem causa identificada:
- o RTL faz o *flush* final **2/2/2**: `localparam int unsigned FLUSH_CYCLES = PAD;` (= 2 nas três camadas), em `afib_pkg.sv` l. 85. O arquivo é idêntico em `hw/af/frontend/rtl/` e `sw/af_v18/rtl/afib/`, sha256 `0e63a0236276a48122a54a0858070aeb3a3f5d9f2aed69562ae1f1fd8df6d55a`;
- o spec pede **2/0/1**: `doc/hw_docs/spec_af/af_spec.tex` l. 104 ("minimal trailing flush (2/0/1)"), §"Processing Schedule and Trailing Flush" (l. 625, `sec:flush`) e F9 (l. 732).

Os *pushes* extras custam **995 ciclos**:
- 3 estados FLUSH a mais;
- 2 × 168 = 336 (Conv2, posições 498 e 499);
- 656 (Conv3, posição 165).

O núcleo leva 240 920 = 239 925 + 995 ciclos. Os 2 ciclos restantes até 240 922 são compatíveis com a convenção de contagem do GLS (não verificado). Os bursts de *busy* por amostra batem exatamente com o modelo; toda a diferença está no fim da janela (burst final medido de 2575 ciclos, contra 31 + 1549 = 1580).

**Sem impacto funcional:** as posições extras caem nas fases 0/1 do MaxPool(3,3) e nunca completam um grupo. Os vetores continuam bit-exatos (57/57 UVM; 48/48 e 32/32 janelas).

Outras observações do relatório:
- A SVA F17 do RTL usa `MAX_EOW_CYC`, que já embute o flush 2/2/2, e por isso não acusa a diferença.
- A nota do spec §11.3, que atribui os +997 ao *polling* do host de GLS, não se sustenta pela medida.
- No protótipo FPGA há ainda +1499 ciclos do wrapper AXIS (total 242 419), fora do núcleo.

**Correção a decidir na convergência ao v18:**
- (a) RTL → 2/0/1, com nova regressão e novo back-end; **ou**
- (b) spec → 2/2/2: Cycle Budget 240 920, fim de janela 2544, F9, nota do §11.3.

Já registrado (grep conferido): `lacunas.md`, item "PENDÊNCIA DE HARDWARE — ciclos por janela: CAUSA IDENTIFICADA"; `divergencias_tcc.md` §5, D5 e parágrafo de pendências (iii); `rastreabilidade.md`, seção "Pendência de hardware — latência".

---

## 3. Arquivos alterados hoje nesta sessão (f7b9e944) e o que mudou

**Capítulo 3 (`capitulos/03_fa_scripts.tex`): NÃO foi alterado por esta sessão.**
- O arquivo tem mtime 2026-11-21 10:08 −03 e sha256 atual `361f23750421f5f06a70ab438c67edd269bea0b97c43c3b2114734544362dfc9`.
- Hoje ele contém `e12525a` e `af-v18` nas l. 15, 139, 151, 162, 173 e 182 (os antigos "commit: PENDENTE").
- Essa edição foi feita por outro processo/sessão. Esta sessão não emitiu Edit/Write sobre ele e não verificou o conteúdo dessa atualização.
- Os SHA-256 dos scripts no capítulo 3 devem ser reconferidos contra o commit e12525a (o `train.py` mudou depois de 09:50).

| Arquivo (`doc/ml_spec/`) | sha256 final | O que mudou |
|---|---|---|
| `lacunas.md` | `6f0bc2ce…4c53340` | (i) Latência: item reescrito como "CAUSA IDENTIFICADA" (flush 2/2/2 × 2/0/1, 995 ciclos, decisão RTL × spec); item 3 da lista de pendências e nota da SVA F17. (ii) Varredura: horário corrigido (v18b lançado às 20:29:30Z, l. 925; término 20:41Z); novo item "regra multi-semente sem registro escrito anterior ao teste" (l. 924 × l. 889; pareceres do revisor criptografados; "89,0" não reproduzível; OFF 89,76); desvio padrão populacional 0,78 / amostral 0,89. (iii) "v17b apples-to-apples só na docstring" marcado RESOLVIDO (medido). (iv) Nova seção "v17 × v17b × back-end" (relato do autor; reexport bit-idêntico a 772D2AC1; 69,43/69,37; métricas "v17" de 17/11; conclusão; mecanismo não determinado). (v) Atalho de FC: associação medida, 06995 não taquicárdico, limitação do `.qrs`, sem ablação. (vi) Convenção 0-based. (vii) Seção de hardware: anotação do back-end com G-Mean 69,43/69,37 para a tabela do capítulo 7 |
| `divergencias_tcc.md` | `738f3468…6cd42` | §5.2, linha D5, reescrita com a causa (flush 2/2/2 × 2/0/1, +995, bit-exato, decisão pendente); parágrafo de pendências, item (iii), trocado para "decidir a correção do flush". §5.1: novo item "Achado de 2026-11-21 (reexport…)" (772D2AC1 vem de f000f513, com G-Mean de teste ≈ 69 %; relato contrariado) |
| `rastreabilidade.md` | `f1055995…5349` | Convenção 0-based no cabeçalho; 10 linhas novas no MANIFEST (reexports v17/v17b, 3 scripts, 3 arquivos de dados); seção "Capítulo 5" (28 linhas de origem); seção "Pendência de hardware — latência" |
| `capitulos/05_fa_iteracoes.tex` | `792d8446…1d83` | **Novo.** Capítulo 5 completo (fontes e limites; v1–v04 por RCA; v05–v16 sem causa; v17/v17b; v17b → v18 com FC, ablação e sementes; escolha do modelo e teste externo pendente; resultados v17b × v18b × v18) |
| `main_ml.tex` | `3b812ede…1373` | Acrescentado `\input{capitulos/05_fa_iteracoes}` |
| `main_ml.pdf`, `.aux`, `.log`, `.toc`, `.out`, `.fls`, `.fdb_latexmk`, `.bbl`, `.blg` | (pdf `45e31e42…61f0`) | Regenerados pelo `latexmk` |
| `scripts/af_iteracoes_metricas.py`, `scripts/af_fc_por_paciente.py`, `scripts/af_avalia_checkpoints.py` | ver MANIFEST | **Novos** |
| `dados/af_iteracoes.csv`, `dados/af_fc_por_paciente.csv`, `dados/af_avalia_checkpoints.txt` | ver MANIFEST | **Novos** |
| `analises/v17_reexport/`, `analises/v17b_reexport/` (`.svh`, `.h`, `tb_vectors/`, logs); `analises/af_fc_stderr.txt`, `analises/af_avalia_stderr.txt` | ver MANIFEST | **Novos** (saídas de análise) |
| `handoff_cap5.md` | — | Este arquivo |

**Fora de `doc/ml_spec`:** a importação de `train.py` criou `ml/af/target_hw/src/__pycache__/train.cpython-312.pyc` (ignorado pelo git). Ele foi removido na mesma sessão. Nenhum outro arquivo fora de `doc/ml_spec` foi escrito.
