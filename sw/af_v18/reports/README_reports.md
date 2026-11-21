# Evidências — o que foi validado localmente e o que só o servidor pode validar

Máquina local: Linux, **Vivado 2023.2** (xsim e implementação), Synopsys VCS X-2025.06-SP2 (UVM), riscv-none-elf-gcc 13.2.
**Nenhuma outra versão do Vivado foi testada.**

Documentos: `conformidade.md` (SPEC × v18, divergências D1–D6), `divergencia_latencia.md` (D6, aberta), `recursos.md` (uso medido).

## Validado localmente

| Fase | Verificação | Resultado | Evidência |
|---|---|---|---|
| 0 | Núcleo isolado OOC a 100 MHz (xc7a35t-1) | WNS −1,820 ns → 50 MHz | `local_logs/phase0_core_ooc_100MHz_timing.rpt` |
| 1 | `export_weights.py` sem argumentos, depois do patch: saída idêntica | 582/582 arquivos com o mesmo sha256 | `local_logs/phase1_export_weights_default.log` |
| 1 | Export v18 (staging): bit-true PyTorch × NumPy, overflow 21 bits | 6638/6638; G-Mean INT8 89,00 % | `local_logs/phase1_export_weights_v18.log` |
| 2 | Regressão UVM (VCS) na cópia `hw/af_soc_v18` com pesos v18 | **57/57 PASS** (19 testes × 3 seeds); 48/48 janelas clínicas em todos os checkpoints | `local_logs/phase2_uvm_*.log` |
| 3 | TB do wrapper AXIS (gaps em `tvalid` e backpressure aleatórios, `tlast` adiantado ou ausente) | PASS em 3 seeds (0/0 %, 30/50 %, 90/95 %), 48 janelas + 3 casos dirigidos; `pred` e logit bit-exatos | `local_logs/phase3_axis_tb_*.log` |
| 4 | `ecg_vectors.h` × vetores UVM (estímulo e logit) | 48/48 idênticos; 32 janelas, 47,4 KiB | `local_logs/phase4_export_ecg_vectors.log` |
| 4 | Firmware: tamanho contra IMEM/DMEM | 53 860 B / 64 KiB; 260 B de `.bss` / 16 KiB | `../firmware/` |
| 5b | As 32 janelas exatas do firmware no RTL: TB AXIS + UVM `afib_golden_ecg` | 32/32 PASS nos dois | `local_logs/phase5b_*` |
| 5 | `run_cosim.tcl quick` (imagem final; SYSINFO sim=1; 4 janelas, 1 Mbaud) | **COSIM PASS**, 4/4, LEDs LD1+LD10, 727 s | `local_logs/phase5_*quick*` |
| 5 | `run_cosim.tcl uart115k` (imagem final; 1 janela, **UART a 115200** = caminho da placa) | **COSIM PASS**, 1/1, LEDs LD1+LD8, 1133 s | `local_logs/phase5_*uart115k*` |
| 5 | `run_cosim.tcl full` (imagem final; 32 janelas) | **NÃO TERMINOU.** Foi interrompida (fim de sessão) depois de cerca de 1 h, com as janelas 0–7 OK; o log parcial não foi preservado. **Não validada.** As 32 janelas estão cobertas no RTL pelo TB AXIS 32/32 e pela UVM `afib_golden_ecg` 32/32 (linha 5b), e a co-sim do SoC passou em 4/4 (quick) e 1/1 a 115200. | — |
| 5 | `build.tcl` (imagem e scripts finais) | **BUILD PASS**, WNS +6,841 / WHS +0,055 ns, 0 critical warnings, `.bit` gerado, `build_status.txt` = PASS | `local_build/` |
| 5 | `build_bd.tcl` + síntese do BD | BD validado; síntese completa com `BUFGCE` no clock gate. Rodado com a imagem anterior; o fluxo do BD não depende do conteúdo da IMEM. | `local_logs/phase5_build_bd_stdout.log` |
| 6 | Decomposição da latência (D6) | núcleo 240 920 (+995, flush 2/2/2) + wrapper 1 499 | `local_logs/phase6_*.log` |
| — | RTL_TAPEOUT intacto | diff vazio dos manifestos sha256 (1542 arquivos) | `tapeout_integrity/` |

## Só no servidor ou na placa

- O `run_all.bat` no `cmd.exe` do Windows: busca do Vivado, `errorlevel` e travas por arquivo de status. Foi feita só revisão estática.
- Vivado diferente da 2023.2 (não testado).
- `program.tcl`, porque não há placa aqui.
- Na placa: a primeira linha da UART tem de dizer `HARDWARE (SYSINFO sim=0, switches ignored)`. Isso confirma que o `pragma translate_off` do NEORV32 foi respeitado na síntese. Depois vêm as 32 janelas a 115200, com LEDs LD1+LD13.
