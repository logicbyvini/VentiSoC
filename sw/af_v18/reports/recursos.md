# Orçamento × uso medido de recursos — XC7A35T-1CPG236C (Basys 3)

Valores medidos: `build.tcl` rodado localmente com Vivado 2023.2, pós-route (`local_build/utilization_impl.rpt` e `utilization_hier.rpt`).

| Bloco | LUT | FF | BRAM36 | DSP | Orçamento (Fase 0) |
|---|---|---|---|---|---|
| Acelerador (`u_afib`: núcleo + wrapper AXIS) | 1 173 | 1 065 | 0 | 0 | ~1 364 LUT / ~1 040 FF |
| NEORV32 (`u_cpu`: rv32imc_zicsr_zicntr, UART0, GPIO16, SLINK, IMEM 64 KiB, DMEM 16 KiB) | 1 973 | 1 402 | 21 | 0 | ~2 300 LUT / ~1 700 FF / ~21 BRAM |
| **Total** | **3 147 (15,1 %)** | **2 470 (5,9 %)** | **21 (42 %)** | **0 (0 %)** | ~3 700 / ~2 750 / ~21 / 0 |
| Disponível | 20 800 | 41 600 | 50 | 90 | |

Outros recursos: 1 MMCME2 (100 → 50 MHz), 3 BUFGCTRL (sistema, `BUFGCE` do clock gate do datapath com 885 cargas, realimentação do MMCM) e nenhum latch.

IMEM: imagem de 53 860 bytes (código + 32 janelas × 1500 B de ECG + metadados) em 64 KiB, ou 82 %. DMEM: 260 B de `.bss` mais a pilha, em 16 KiB.

Timing a 50 MHz: WNS **+6,841 ns**, WHS **+0,055 ns**, TNS 0. A 100 MHz o núcleo isolado não fecha (WNS −1,820 ns OOC); ver `conformidade.md` §4.
