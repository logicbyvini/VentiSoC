# af_v18 — Acelerador de FA (SystemVerilog) + NEORV32 via AXI4-Stream na Basys 3

Pacote autossuficiente para rodar num Vivado em Windows: co-simulação do SoC
completo, síntese, implementação, bitstream e programação. Não é preciso
toolchain RISC-V nem acesso aos repositórios: o firmware já vem embutido na
IMEM (`rtl/neorv32/neorv32_imem_image.vhd`).

- **Modelo:** `v18_DualLead_ApplesToApples`, hash dos parâmetros `4EBF3FF6`, INT8 bit-true com G-Mean de 89,00 % no teste.
- **Placa:** Digilent Basys 3 (xc7a35tcpg236-1), oscilador de 100 MHz e SoC a **50 MHz** (MMCM).
- **Vivado:** validado **somente com a 2023.2** (Linux, local). **Versões mais antigas não foram testadas.** Os scripts só usam comandos que existem de 2020.2 a 2024.x, mas isso vem de revisão estática, não de execução.

## 1. Passo a passo no Windows

1. **Copie a pasta** `af_v18` (ou extraia `af_v18_bundle.zip`) para um caminho **curto, sem espaços e sem acentos**, por exemplo `C:\work\af_v18`. A raiz pode ter **no máximo 100 caracteres**: o Vivado gera caminhos de até 92 caracteres abaixo dela (medido em `build\bd\...\ipshared\...`), e o limite do Windows é 260.
2. **Abra um Prompt de Comando** (`cmd.exe`) e carregue o ambiente do Vivado:
   ```bat
   C:\Xilinx\Vivado\2023.2\settings64.bat
   cd /d C:\work\af_v18
   ```
   Troque `2023.2` pela sua versão. Se você pular o `settings64.bat`, o `run_all.bat` procura sozinho o Vivado mais novo em `C:\Xilinx\Vivado\*`.
   Também dá para usar o atalho **"Vivado 20xx.x Tcl Shell"**: dentro dele, `cd C:/work/af_v18` e depois `exec cmd /c run_all.bat`. Nesse caso a saída só aparece no fim.
3. **Rode o fluxo:**
   ```bat
   run_all.bat
   ```
   - **[1/2] Co-simulação.** `scripts\run_cosim.tcl` roda o SoC completo no xsim com o firmware real e decodifica a UART. Por padrão (`quick`) usa 4 janelas: as duas do paciente 06995 e duas do 04048. **Precisa imprimir `COSIM RESULT: PASS`** e gravar `PASS` em `reports\cosim_status.txt`; se não, o build não começa. O `run_all.bat` exige as duas condições e não depende só do código de saída do `vivado.bat`.
     - Duração: cerca de 25 min (referência local com Vivado 2023.2: ver `reports\README_reports.md`). O tempo é dominado pelo acelerador (4 × 242 419 ciclos a 50 MHz). No modo `quick` a UART roda a 1 Mbaud.
     - `run_all.bat full`: as 32 janelas, a 1 Mbaud. São cerca de 160 ms simulados, umas 3 horas. **Esse modo não foi validado até o fim localmente** (rodada interrompida depois da janela 7, com 0–7 OK). As 32 janelas foram cobertas no RTL pelo TB AXIS e pela UVM (32/32); ver `reports\README_reports.md`.
     - `run_all.bat uart115k`: 1 janela com a UART a **115200**, exatamente o caminho da placa. Leva uns 30 min.
     - O firmware sabe que está em simulação pelo registrador **SYSINFO do NEORV32** (bit `SOC[31]`, que só vale 1 num simulador). Só nesse caso ele lê os "straps" que o testbench coloca nas entradas GPIO para escolher o modo.
   - **[2/2] Build.** `scripts\build.tcl` faz síntese, implementação e `build\impl\soc_top.bit`. **Precisa imprimir `BUILD RESULT: PASS`** (e `reports\build_status.txt` = `PASS`), o que exige timing fechado (WNS ≥ 0 e WHS ≥ 0). Leva cerca de 10 min.
4. **Programe a placa.** Ligue a Basys 3 pelo cabo micro-USB (PROG/UART) e a chave POWER; o JTAG funciona com o JP1 em qualquer posição. Rode:
   ```bat
   vivado -mode batch -source scripts\program.tcl
   ```
   A programação vai para a SRAM e se perde ao desligar. **As chaves não importam:** no hardware o firmware as ignora e sempre roda as 32 janelas a 115200.
5. **Abra o terminal serial:** porta COM da Basys 3 (o "USB Serial Port" de número maior, do FTDI), **115200 baud, 8N1, sem controle de fluxo**. Pode ser PuTTY, Tera Term ou o Serial Monitor do Arduino.
6. **Aperte o btnC** (botão central, o reset). O firmware roda as 32 janelas em cerca de 0,3 s e imprime o relatório.

Comandos individuais, a partir da pasta do pacote:
```bat
vivado -mode batch -source scripts\run_cosim.tcl              & rem co-sim rápida (4 janelas)
vivado -mode batch -source scripts\run_cosim.tcl -tclargs full & rem co-sim com 32 janelas
vivado -mode batch -source scripts\build.tcl
vivado -mode batch -source scripts\program.tcl
vivado -mode batch -source scripts\build_bd.tcl               & rem opcional: block design
```

## 2. Saída esperada na placa (115200 baud)

As colunas são: `id paciente rótulo esperado logit_esperado obtido erro_framing ciclos_hw ciclos_cpu status`.
- `esperado` e `logit` vêm do modelo INT8 bit-exato.
- `obtido` é o `pred` lido do acelerador.
- `ciclos_hw` é medido pelo wrapper e é sempre 242419 (o schedule do núcleo não depende dos dados).
- `ciclos_cpu` é o `mcycle` medido pela CPU, com envio e espera incluídos. Os valores abaixo são aproximados.

A **primeira linha** sempre mostra o modo detectado. Na placa ela precisa dizer `HARDWARE ... switches ignored`; se disser `SIMULATION`, o bitstream não é o gerado pelo `build.tcl`.

```
afib_cosim mode: HARDWARE (SYSINFO sim=0, switches ignored), 32 windows, 115200 baud
=== afib_cosim: NEORV32 + AFib accelerator (AXI4-Stream) ===
model v18_DualLead_ApplesToApples, param hash 4ebf3ff6, clock 50000000 Hz
id patient label expected logit got err hw_cycles cpu_cycles status
0 06995 1 1 +8859 1 0 242419 242562 OK
1 06995 0 1 +1577 1 0 242419 242562 OK
2 04048 1 1 +9591 1 0 242419 242562 OK
3 04048 0 0 -5831 0 0 242419 242562 OK
...
28 08219 1 0 -5468 0 0 242419 242562 OK
...
31 06995 0 1 +1081 1 0 242419 242562 OK
--- summary ---
windows 32, match 32, mismatch 0, framing/timeout errors 0
clinical (got vs label): 28/32
RESULT: PASS
```

O critério de PASS é **hardware = modelo INT8 bit-exato** (32/32), não acurácia clínica. A linha `clinical` (28/32 = 87,5 %) só informa os acertos contra o rótulo médico. Os erros do próprio modelo também precisam ser reproduzidos: as janelas 1, 21 e 31 do 06995 são falsos positivos conhecidos (taquicardia sinusal), e a janela 28 do 08219 é um falso negativo.

As linhas de janela 0 a 3 acima saíram exatamente assim na co-simulação local (`reports/local_logs/`); a primeira linha lá diz `SIMULATION/...`. O `run_all.bat` grava a sua em `reports/cosim_uart0_<modo>.log`.

O `hw_cycles` de 242 419 está 1,04 % acima do orçamento de 239 925 da SPEC. É a **divergência aberta D6** (`reports/divergencia_latencia.md`): +995 ciclos vêm do núcleo (flush 2/2/2 no RTL contra 2/0/1 na SPEC) e +1 499 do wrapper. Não há impacto funcional.

## 3. LEDs

| LED | Significado |
|---|---|
| LD0 | heartbeat: alterna a cada janela processada |
| LD1 | **PASS**: todas as janelas iguais ao modelo INT8 |
| LD2 | **FAIL**: pelo menos uma divergência, erro de framing ou timeout |
| LD3 | rodando (aceso do reset até o fim do teste) |
| LD15..LD8 | número de janelas processadas, em binário (32 = `00100000` → só LD13 aceso) |

Padrão final de LEDs por modo:

| Modo (primeira linha da UART) | Janelas | LEDs no fim (PASS) |
|---|---|---|
| `HARDWARE` (a placa, sempre) | 32 | **LD1 + LD13** |
| `SIMULATION/quick` | 4 | LD1 + LD10 |
| `SIMULATION/full` | 32 | LD1 + LD13 |
| `SIMULATION/uart115k` | 1 | LD1 + LD8 |

Em FAIL, LD2 acende no lugar de LD1. Durante a execução ficam acesos LD3 e o contador; LD0 pisca.

**Chaves:** nenhuma é usada na placa. O firmware só lê as entradas GPIO quando o SYSINFO indica simulação.

## 4. Em caso de FAIL

| Sintoma | O que verificar |
|---|---|
| `COSIM RESULT: FAIL` | `reports\cosim_simulate_quick.log`: a última linha `[UART]` mostra onde parou. `ERROR: timeout` sem nenhuma linha UART indica que a CPU não bootou; confira se `rtl\neorv32\neorv32_imem_image.vhd` é o do pacote (sha256 no `MANIFEST.sha256`). Rode `certutil -hashfile <arquivo> SHA256` para comparar os arquivos. |
| Erro de compilação no xsim ou na síntese | Só a 2023.2 foi testada. Em outra versão, mande o log (`reports\vivado_cosim.log` ou `vivado_build.log`). Confira também os arquivos contra o `MANIFEST.sha256`. |
| `BUILD RESULT: FAIL (timing not met)` | `reports\timing_summary.rpt`. Localmente o WNS foi +6,84 ns a 50 MHz, então uma falha aqui indica outra versão ou part. Confira o part `xc7a35tcpg236-1`. |
| Terminal sem nada | Porta COM errada (use a de número maior), baud diferente de 115200, ou faltou apertar o btnC depois de abrir o terminal. |
| Linhas com `MISMATCH` | O hardware divergiu do modelo INT8. Anote id, paciente, obtido e esperado, guarde o log serial e me envie junto com `reports\` inteiro. |
| `TIMEOUT` ou `err=1` | O acelerador não respondeu ou houve erro de framing. Aperte o btnC e repita. Se persistir, envie o log. |
| LD2 aceso sem saída serial | Rode a co-simulação e o terminal de novo e me envie `reports\`. |

Para qualquer FAIL, mande a pasta `reports\` (inclui `vivado_cosim.log`, `vivado_build.log`, `cosim_*.log` e `*.rpt`) e o texto do terminal serial.

## 5. Arquitetura

```
100 MHz (W5) -> MMCM -> 50 MHz -----------------------------+
                                                            |
NEORV32 rv32imc (IMEM 64 KiB ROM c/ firmware, DMEM 16 KiB)  |
  UART0 -> RsTx/RsRx (A18/B18)       GPIO -> LEDs / chaves  |
  SLINK TX ==AXI4-Stream 32b==> afib_axis_wrapper ---------+
  SLINK RX <==AXI4-Stream 32b== afib_axis_wrapper
                                    |  serial 8 bits MSB-first (en/valid_in/data_in, busy/valid_out/pred_out)
                                    v
                          afib_target_top (núcleo do tape-out, inalterado; só os pesos são v18)
```

- **s_axis:** 4 amostras INT8 por word (little endian), 375 words por janela, `tlast` no último.
- **m_axis:** um word por janela: `[0]` pred, `[1]` erro de framing, `[31:8]` ciclos. `tlast = 1`.
- **Clock gate do datapath:** um `BUFGCE`, via hook `AFIB_ICG_CELL` do próprio núcleo (`rtl/afib/afib_fpga_icg.v`). Os arquivos do núcleo não foram alterados.
- **Divergência D3 (aprovada):** a SPEC §3.1 prevê o host lançando na borda de descida. Aqui o host é o wrapper, síncrono na borda de subida, com semântica por ciclo idêntica. O desvio fica só no wrapper; o núcleo é idêntico ao tape-out.
- **50 MHz é limitação do protótipo em FPGA, não da SPEC do ASIC (10 MHz).** A 100 MHz o núcleo não fecha (WNS −1,82 ns). O caminho crítico é `gap_q` → mux de ativação → multiplicador 8×8 em LUT → somador 21 bits → `acc_q` (11,5 ns, 14 níveis lógicos). Medido fora de contexto com o latch comportamental, mas só o caminho de dados (11,46 ns) já passa do período de 10 ns: a limitação é intrínseca ao núcleo e não tem relação com o latch nem com o `BUFGCE`.
- **Detalhes:** `reports/conformidade.md` e `reports/recursos.md`.

## 6. Conteúdo

| Pasta | Conteúdo |
|---|---|
| `rtl/afib/` | Núcleo (cópia byte a byte do RTL de tape-out, mais `afib_params.svh` v18), `afib_axis_wrapper.sv`, `afib_axis_top.v` (top Verilog-2001 para IP), `afib_fpga_icg.v` |
| `rtl/neorv32/` | NEORV32 v1.13.7.2 (`file_list.f` = ordem oficial de compilação, library `neorv32`) com a imagem `afib_cosim` |
| `rtl/neorv32_ip/` | `neorv32_vivado_ip.vhd` e a ponte AXI, usados só pelo `build_bd.tcl` |
| `rtl/soc_top.vhd` | Top do SoC: MMCM, reset, NEORV32 e acelerador ligados direto pelo AXIS |
| `constraints/basys3.xdc` | Pinos conferidos com o Basys-3-Master.xdc da Digilent |
| `scripts/` | `run_cosim.tcl`, `build.tcl` (non-project), `program.tcl`, `build_bd.tcl` (opcional) e `sources.tcl` (listas de arquivos) |
| `sim/tb_soc.sv` | Testbench do SoC (clock, reset, straps de modo, decodificador UART, PASS/FAIL) |
| `sim/tb_afib_axis.sv` | Referência: TB do wrapper usado localmente com VCS (gaps, backpressure, framing, decomposição de latência) |
| `firmware/` | `main.c`, `Makefile`, `ecg_vectors.h`, `main.elf`, `neorv32_raw_exe.bin`, `main.asm`. Só referência: o servidor não recompila |
| `reports/` | Conformidade, recursos, métricas, logs e relatórios das validações locais |
| `MANIFEST.sha256` | sha256 de todos os arquivos do pacote |

### Caminho opcional: block design

`scripts\build_bd.tcl` empacota o `afib_axis_top` e o NEORV32 como IP e monta o BD `soc_bd`: clk_wiz, proc_sys_reset, NEORV32 `s0_axis` → afib `s_axis` e afib `m_axis` → NEORV32 `s1_axis`. Depois valida o BD e gera o wrapper. Abra `build\bd\bd.xpr` na GUI para ver as conexões. Esse caminho **não** é o de validação e não gera bitstream. Localmente, o BD foi validado e sintetizado.

### Regerar o firmware (só no Linux, com o repositório NEORV32)

```
cd neorv32/sw/example/afib_cosim && make clean_all && make elf asm bin image
cp neorv32_imem_image.vhd <pacote>/rtl/neorv32/
```
Não use `make install`: ele sobrescreveria o `rtl/core` do repositório NEORV32. Os vetores vêm de `ml/af/target_hw/src/export_ecg_vectors.py`.
