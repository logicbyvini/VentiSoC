# backend_v18 — back-end da FA com os pesos v18 (hash 4EBF3FF6)

Fluxo idêntico ao de `hw/af/backend` (v17, histórico, não editar). Diferenças: `DIFF_v17.md`.
Entradas e kit: `INPUTS_SHA256.txt`, `TECH_SHA256.txt`.

Limitações do escopo (herdadas do v17, registradas aqui):
- **Corner único `typ`** (Nangate45 `typical`, 1,10 V, 25 °C, SPEF `nominal_25`). A biblioteca não tem outros corners. "Setup e hold em todos os corners" significa, aqui, `typ`; o SDF `max`/`min` só muda qual campo do triplo é anotado no GLS, não é um corner de PVT.
- **Limite do GLS.** O `tb_gls.sv` compara só `pred_out` (1 bit por janela) com `cp9_pred.hex` (`tb_gls.sv:92`), além do pulso de `valid_out` e dos valores de reset. Não compara logits nem pontos internos, e não confere o hash dos vetores (não lê `meta.json`). As 48 janelas são clínicas: split de teste do AFDB, 32 balanceadas de 2 pacientes e 16 de fronteira de outros 2 (mapeamento deduzido das contagens por paciente do log de export). O esperado foi congelado pelo exportador v18 (`211f08f`, `4EBF3FF6`); o sha256 de cada `in.hex`, `cp9_pred.hex` e `meta.json` está em `doc/ml_spec/evidencias/gls_v18_vectors_sha256.txt`. O aceite é "mesma decisão do v18 nessas 48 janelas". O controle negativo (netlist v17 × vetores v18) separa as netlists em 13 das 48 janelas, exatamente as previstas pelo modelo bit-true v17, em que o sinal do logit muda. Nas outras 35 os modelos concordam no sinal, embora o logit difira nas 48. A igualdade bit a bit nessas mesmas janelas fica com o Formality (RTL × netlist) e com o TP05 `afib_golden_ecg` (RTL × M1 × M2, CP1–CP9).
- As 48 janelas do GLS são as 48 de `tb_vectors/manifest.json` (32 balanceadas + 16 de fronteira, `export_weights.py:419-441`), não um subconjunto escolhido para o GLS.
