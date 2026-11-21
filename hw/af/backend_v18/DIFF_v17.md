# DIFF_v17 — diferenças entre `hw/af/backend` (v17, histórico) e `hw/af/backend_v18`

Regra: `scripts/`, `constraints/`, `rtl/` e `README.md` são cópias byte a byte do v17
(`diff -r` sem saída, conferido antes de qualquer execução). Mesmo SDC, mesma biblioteca
(Nangate45 `typical`, 1,10 V, 25 °C, corner único `typ`), mesmas ferramentas X-2025.06-SP2.

| # | Arquivo | Diferença | Justificativa |
|---|---|---|---|
| 1 | `Makefile` | novo alvo `gls_zd` (zero-delay: `+delay_mode_zero +notimingcheck`, sem SDF); incluído em `all` antes de `gls` | pedido do autor; separa função de timing; não existe no v17 |
| 2 | `tech` | symlink `../backend/tech` (kit Nangate45 idêntico, não duplicado) | `make ndm` escreve só em `work/ndm`; nada grava em `tech/`. SHA-256 de `.db/.tlup/.nxtgrd` em `TECH_SHA256.txt` |
| 3 | RTL de entrada | `afib_params.svh` 772D2AC1 → 4EBF3FF6 (commit 211f08f); demais `.sv` idênticos | é o objeto do item 4. `FE_ROOT=../frontend` aponta para `hw/af/frontend` (mesma profundidade) |
| 4 | Vetores do GLS | `GLS_VEC` = `ml/af/target_hw/src/tb_vectors` (mesmo caminho relativo), conteúdo v18 | objeto do item 4 |
| 5 | `scripts/common/collect_results.py` | (a) área final do PrimeTime (`reports/sta/qor.rpt`, "Total cell area") em vez do FC (`finish/qor.rpt`); área do FC e núcleo do `utilization.rpt` em macros à parte; (b) DRC de rota separado em *hard* (`TOTAL VIOLATIONS`) e *soft* (`TOTAL SOFT VIOLATIONS`, com o tipo); o v17 usava o total da ferramenta; (c) macros novas: GLS zero-delay, controle negativo, tempo por etapa lido de cada log (*elapsed* de LM/FC/Formality/PrimeTime; CPU do VCS); (d) `versiontagnote` e `resParamHash` lidos do `manifest.json` (o v17 tinha a tag fixa); `RunDate` vem de `RUN_DATE`, sem padrão de data | (a) mesma ferramenta e netlist/SPEF de timing e potência, decisão do autor; (b) o total misturava 1 soft; (c) `gls_zd` e controle são novos; o v17 lia `work_full_run*.log` de `time`, que o v18 não tem; (d) a tag fixa diria v17. Executado depois do fluxo, não altera nenhum resultado |
