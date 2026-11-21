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

Sem diferença em: SDC, incertezas, `CORE_UTIL`, `DONT_USE`, opções de otimização, `run_tool.sh`, `fm.tcl`, `pt_*.tcl`, `tb_gls.sv`.

Limitações herdadas: um único corner (`typ`; a biblioteca só tem o `typical`); GLS compara só `pred_out` (ver `README_v18.md`).
