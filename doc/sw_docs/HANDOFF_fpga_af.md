# Handoff — frente FPGA AF (v18 na Basys 3), encerrada em 2026-12-02

Placa indisponível desde 2026-11-28. Nada abaixo depende de nova execução na placa.

## 1. O que está na placa e o que foi medido

- **Versão emulada:** AF **v18** (`v18_DualLead_ApplesToApples`, hash `4EBF3FF6`), núcleo idêntico byte a byte ao RTL de tape-out (`doc/hw_docs/rtl_tapeout_v18.sha256`), dentro de um SoC NEORV32 a 50 MHz. Firmware v2 (autoteste + modo stream), imagem da IMEM `sw/af_v18_stream/firmware/neorv32_imem_image.vhd` (sha256 `a8db0dbf…`).
- **Autoteste (32 janelas):** 32/32 PASS, clínico 28/32. Log copiado à mão: `sw/af_v18_stream/results/board_selftest_uart_manual.txt`.
- **Split de teste completo (2026-11-28):** 6 638 / 6 638 janelas com a **mesma decisão** do modelo INT8 bit-true, 0 erros de framing, `hw_cycles` = 242 419 em todas. CSVs: `sw/af_v18_stream/results/full_<paciente>.csv` (originais em `~/fpga_runs/af_v18/host/`, mesmo sha256). Recalculado por `doc/ml_spec/scripts/fpga_full_split_metrics.py` → `doc/ml_spec/dados/fpga_full_split_metricas.txt` (`RESULTADO: CONFERE`).

| Paciente | Janelas | TP | FN | TN | FP | Sens | Spec |
|---|---:|---:|---:|---:|---:|---:|---:|
| 04048 | 1 007 | 7 | 0 | 947 | 53 | 100,00 % | 94,70 % |
| 04746 | 1 463 | 773 | 6 | 684 | 0 | 99,23 % | 100,00 % |
| 05121 | 1 428 | 744 | 164 | 502 | 18 | 81,94 % | 96,54 % |
| **06995** | 1 464 | 689 | 0 | 268 | **507** | 100,00 % | **34,58 %** |
| 08219 | 1 276 | 262 | 14 | 985 | 15 | 94,93 % | 98,50 % |
| **Total** | **6 638** | **2 475** | **184** | **3 386** | **593** | **93,08 %** | **85,10 %** |

G-Mean 89,00 %, Acc 88,29 %. Confere com a SPEC (`af_spec.tex:228–232`, tabela *Classification Metrics*, coluna INT8, rev. 1.5 `c35c8a4`) e com a ml_spec (`evidencias/export_v18.log:50`, `dados/af_int8_v18_metricas.txt:33–34`).

## 2. Correções feitas nesta frente (commits `ac2e818`, `3dad471` e o deste handoff)

1. **"Mesma decisão", não "bit-exato".** O host compara só a decisão (`sw/af_v18_stream/host/afib_live.py:256`: `ok = (ferr == 0) and (pred == exp_pred[k])`); o autoteste também (`firmware/main.c:223`). A placa não devolve o logit (D5). A igualdade do logit só está demonstrada em simulação (UVM CP8, sonda do TB do wrapper). O `exp_pred` vem de `afib_golden.bit_true_forward` no host (`afib_live.py:227–228`), com os parâmetros de `sw/af_v18/rtl/afib/afib_params.svh` e hash `4EBF3FF6` conferido no arquivo, no parse e na linha HELLO (`:44–47`, `:237`).
2. **Latência.** Os "4,85 ms" da demo são uma constante, não uma medida: `afib_live.py:275` imprime `EXPECTED_HW_CYCLES / 50e3`, com `EXPECTED_HW_CYCLES = 242419` (`:34`). O medido é o `hw_cycles` do wrapper: **242 419 ciclos = 4,848 ms a 50 MHz** = 240 920 do núcleo (orçamento da SPEC desde a rev. 1.4) + 1 499 do wrapper (D3). Os 240 922 (4,82 ms) são do GLS do back-end (+2 da convenção do host do GLS). A 10 MHz, no ASIC, o núcleo leva 24,09 ms.
3. **D6 está resolvida** pela SPEC rev. 1.4 (`c54bdd7`, flush 2/2/2). Os relatórios congelados do bundle ainda dizem "aberta"; a resolução está no PDF e nos READMEs.
4. **06995 não tem taquicardia sinusal confirmada.** O rótulo vinha do README original do bundle; a ml_spec (cap. 5, l. 183 e 406) mostra FC normal mediana de 84 bpm e causa não medida. Removido do PDF e do README do `af_v18`.

## 3. Discrepância da janela 1 do autoteste — ENCERRADA

O log manual mostra `expected = 0` na janela 1; a imagem do firmware tem `exp_pred = 1` (`ecg_meta + 0x1D` = `0x01` no `main.elf` v2). O veredito `OK` é calculado na placa a partir de `exp_pred` em memória (`main.c:223`) e não depende do campo impresso (`main.c:228`). O v1 imprime as mesmas colunas (`sw/af_v18/firmware/main.c:119`), então a versão do firmware não explica.

**Encerramento:** captura bruta não realizada (placa indisponível); não reproduzida; causa não determinada (bit flip isolado na UART ou erro de transcrição). Observação: a avaliação completa (6 638 janelas) retornou pela mesma UART, sem CRC nas linhas placa → PC, com 0 mismatches.

## 4. Para a discussão do TCC

- **06995:** Spec 34,58 % com Sens 100 %; concentra 507 dos 593 FPs (85 %). Sem ele, os outros 4 pacientes somam 86 FPs. É limitação do modelo, reproduzida pelo hardware decisão a decisão. A AUC do paciente é alta (cap. 5), então as janelas normais ficam acima do limiar mas abaixo das de FA: um problema de calibração por paciente, não de ordenação. A causa não foi medida e o rótulo "taquicardia" não pode ser usado.
- **05121:** Sens 81,94 % (164 dos 184 FNs).
- O split de teste foi consultado durante a seleção do v18: as métricas são otimistas. O teste externo (LTAFDB/NSRDB, item 5) continua pendente e não passou pela placa.
- As janelas do teste **não são contíguas** no registro (split agrupado por classe, teto de 1000/classe); a demo ao vivo não é um registro contínuo.

## 5. O que fica aberto (sem placa)

- Firmware v3 (`firmware/v3_nao_validado/`): não compilado nem testado.
- Co-simulação `full` (32 janelas) nunca terminou; coberta pelo RTL e agora pela placa.
- Remover os 1 499 ciclos do wrapper (caminho combinacional `busy → valid_in`): não feito; exigiria nova placa para validar.
- O vPlan ainda não tem item que compare ciclos por janela com a SPEC.

Documento completo: `doc/sw_docs/fpga_af/build/af_fpga.pdf` (AFIB_FPGA_SW rev. 1.1).
