# Conformidade SPEC × pesos v18 — pacote af_v18

SPEC: `doc/hw_docs/spec_af/af_spec.tex` (AFIB_ASIC_MICRO_SPEC Rev. 1.3).
Pesos: `v18_DualLead_ApplesToApples`, exportados com
`export_weights.py --version-tag v18_DualLead_ApplesToApples --out-dir ml/af/target_hw/staging/v18`.
Hash dos parâmetros: `AFIB_PARAM_HASH32 = 4EBF3FF6`
(SHA-256 `4ebf3ff6db856f8b0b3cff2577dd2ddd44fee649adfe0eb5ebc149cce3e62821`).

## 1. Rede e aritmética

| Item | SPEC | v18 | v17b (tape-out, referência) | Status |
|---|---|---|---|---|
| Topologia / parâmetros | 921 (836 W INT8, 29 B INT21, 3 shifts) | 921 | 921 | ✔ |
| Pesos W | INT8 simétrico, [−127, 127] | ✔ | ✔ | ✔ |
| Ativações | UINT7 [0, 127], clamp único | ✔ (RTL inalterado) | ✔ | ✔ |
| Acumulador | INT21, sem saturação, bias preload | ✔ (RTL inalterado) | ✔ | ✔ |
| SHIFT Conv1/2/3 | [0, 15] | 7 / 7 / 6 | 8 / 7 / 5 | ✔ (dentro da faixa; mudança só de valor) |
| SHIFT_GAP | 6 | 6 | 6 | ✔ |
| Prova adversarial 21 bits Conv1/2/3 | ≤ 2^20 | [−37585, 37640] / [−77898, 50070] / [−65409, 67871] (17/18/18 bits) | 17/18/18 bits | ✔ |
| Prova adversarial FC | ≤ 2^20 | [−66301, 108099] | [−66277, 89593] | ✔ |
| Logit INT21 observado (6638 janelas de teste) | [−2^20, 2^20−1] | [−29587, +31702] | [−35060, +31731] | ✔ |
| B_FC (inclui −tau) | INT21 | −1991 (tau = +0,1495) | −2403 (tau = +0,2697) | ✔ |
| Entrada | só ECG1, 60 Hz, 1500 amostras, INT8, round-half-even | scale_x = 0,05280653, clip ±6,7064 | idem | ✔ |
| Cross-check bit-true (PyTorch × NumPy) | obrigatório | 6638/6638 | 6638/6638 | ✔ |

## 2. Métricas (teste inter-paciente, 6638 janelas)

| Métrica | FP32 v18 | INT8 v18 (bit-true) |
|---|---|---|
| G-Mean | 89,07 % | **89,00 %** |
| Sensibilidade | 93,16 % | 93,08 % |
| Especificidade | 85,17 % | 85,10 % |
| F1 (AFib) | 86,52 % | 86,43 % |
| ROC-AUC | 95,64 % | 95,66 % |
| Concordância de decisão FP32 × INT8 | — | 99,53 % |

Log: `local_logs/phase1_export_weights_v18.log`.

## 3. Divergências SPEC registradas (nenhuma no núcleo)

| # | Divergência | Tratamento |
|---|---|---|
| D1 | `\versiontag` da SPEC = `v17_TapeOutCandidate_SAM_CleanDSP_60HzASIC`, mas a tabela de métricas (G-Mean 88,43 %, tau 0,2697, TP/FP 2551/736) e o RTL de tape-out são **v17b**. | Só reportado. O pacote usa v18 (aprovado). |
| D2 | O comentário de `afib_target_top.sv` manda esperar 2 ciclos após o reset; a SPEC §8.2 exige ≥ 4. | O wrapper espera 8 ciclos (`RST_WAIT`), o que atende a SPEC. |
| D3 | A SPEC §3.1 prevê o host lançando `en/valid_in/data_in` na **borda de descida**. No FPGA o host é o `afib_axis_wrapper`, **síncrono na borda de subida** (captura pelo núcleo na subida seguinte; semântica por ciclo idêntica). | **Aprovado.** Desvio só do wrapper; o núcleo é idêntico ao tape-out. |
| D4 | A coluna INT8 da tabela de métricas da SPEC está vazia. | Os valores INT8 v18 estão na seção 2 acima. |
| D5 | O núcleo só tem o pino `pred_out` (1 bit); o logit é uma rede interna de DV. | O resultado AXIS leva a classe. O logit bit-exato foi verificado em simulação (UVM CP8 e sonda hierárquica no TB do wrapper). |
| D6 | **ABERTA.** A latência medida é 242 419 ciclos por janela, contra 239 925 da SPEC (+2 494, +1,04 %). Decomposição: **+995 do núcleo**, porque o RTL faz flush 2/2/2 (`FLUSH_CYCLES = PAD = 2` em `afib_pkg.sv`) em vez do mínimo 2/0/1 da SPEC §6.4 e do F9; e **+1 499 do wrapper**, 1 ciclo de IDLE por amostra (consequência de D3). Os +995 explicam os +997 do GLS que a SPEC §11.3 atribui ao busy polling. | Só reportado; o núcleo não foi alterado. Detalhes em `divergencia_latencia.md`. |

## 4. Diferenças de implementação no FPGA (não alteram o núcleo)

| Item | ASIC (SPEC) | FPGA (este pacote) | Justificativa |
|---|---|---|---|
| Clock | 10 MHz nominal | **50 MHz** via MMCM, domínio único (SoC inteiro) | Limitação do protótipo em FPGA, não da SPEC. A 100 MHz o núcleo isolado dá WNS −1,820 ns (OOC, xc7a35t-1). Caminho crítico: `u_folded_mac/gap_q_reg` → mux de ativação → multiplicador 8×8 em LUT → somador 21 bits → `acc_q_reg`; 11,46 ns de caminho de dados, 14 níveis lógicos (5 CARRY4, MUXF7/F8). No SoC a 50 MHz o pior caminho é `u_fsm/idx_q[ic]` → ROM de pesos → MAC → `acc_q[20]`, 13,2 ns, com WNS +6,84 ns. |
| Clock gate do datapath | ICG da biblioteca (latch + AND) | `BUFGCE` (`afib_fpga_icg.v`) pelo hook existente `` `AFIB_ICG_CELL `` | Mesma técnica de "technology view" da SPEC §11.1. Os arquivos do núcleo são idênticos byte a byte; o define entra só no `synth_design` / xsim. |
| Interface | 8 pinos seriais | `afib_axis_wrapper`: s_axis 32 bits (4 amostras/beat, 375 beats, `tlast` no último), m_axis 32 bits (1 beat, `tlast=1`) | Encapsulamento AXI4-Stream só fora do núcleo (regra 2). |
| SVA no xsim | — | o núcleo é compilado com `SYNTHESIS` no xsim | O xsim não suporta `default disable iff` (XSIM 43-3980). As SVAs foram checadas na regressão VCS (57/57). |

## 5. Formato AXIS

- **s_axis (CPU → acelerador):** `tdata[8k+7:8k]` é a amostra INT8 de índice 4·beat+k (little endian). São 375 beats por janela, com `tlast` no beat 375. O `tready` só fica alto com o wrapper em IDLE e sem resultado pendente.
- **m_axis (acelerador → CPU):** `tdata[0]` = pred (1 = AFib), `tdata[1]` = erro de framing, `tdata[31:8]` = ciclos do núcleo (do primeiro beat aceito até o `valid_out`, saturado em 24 bits), `tlast = 1`.
- **Framing:** um `tlast` antes do beat 375 descarta o beat, reseta o núcleo (SPEC-09) e emite um resultado com `err=1`. Um beat 375 sem `tlast` é processado e o resultado sai com `err=1`.
- **Latência medida:** 242 419 ciclos por janela, contra 239 925 no orçamento da SPEC (host back-to-back): +1,04 %, sendo +995 do núcleo (flush 2/2/2) e +1 499 do wrapper. É a divergência aberta D6 (`divergencia_latencia.md`). A 50 MHz isso dá 4,85 ms por janela.
