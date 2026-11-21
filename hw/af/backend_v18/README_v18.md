# backend_v18 — back-end da FA com os pesos v18 (hash 4EBF3FF6)

Fluxo idêntico ao de `hw/af/backend` (v17, histórico, não editar). Diferenças: `DIFF_v17.md`.
Entradas e kit: `INPUTS_SHA256.txt`, `TECH_SHA256.txt`.

Limitações do escopo (herdadas do v17, registradas aqui):
- **Corner único `typ`** (Nangate45 `typical`, 1,10 V, 25 °C, SPEF `nominal_25`). A biblioteca não tem outros corners. "Setup e hold em todos os corners" significa, aqui, `typ`; o SDF `max`/`min` só muda qual campo do triplo é anotado no GLS, não é um corner de PVT.
- **O `tb_gls.sv` compara só `pred_out`** (1 bit por janela, `tb_gls.sv:92`) com `cp9_pred.hex`, mais `valid_out` de 1 ciclo e os valores de reset. Não compara logits, `cp*` nem somas de GAP. O aceite do GLS é, portanto, "decisão idêntica nas 48 janelas", não "bit a bit nos logits"; o controle negativo (netlist v17 × vetores v18) só prova que o GLS distingue as netlists nas janelas em que a decisão difere. A equivalência bit a bit fica a cargo do Formality (RTL × netlist) e da regressão 57/57 (RTL × modelo).
- As 48 janelas do GLS são as 48 de `tb_vectors/manifest.json` (32 balanceadas + 16 de fronteira, `export_weights.py:419-441`), não um subconjunto escolhido para o GLS.
