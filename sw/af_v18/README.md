# af_v18: AF accelerator (SystemVerilog) + NEORV32 over AXI4-Stream on the Basys 3

Self-contained bundle for a Vivado installation on Windows: full-SoC co-simulation, synthesis,
implementation, bitstream and programming. No RISC-V toolchain and no access to the repositories are
needed: the firmware is already embedded in the IMEM (`rtl/neorv32/neorv32_imem_image.vhd`).

- **Model:** `v18_DualLead_ApplesToApples`, parameter hash `4EBF3FF6`, bit-true INT8 with a test G-Mean of 89.00 %.
- **Board:** Digilent Basys 3 (xc7a35tcpg236-1), 100 MHz oscillator, SoC at **50 MHz** (MMCM).
- **Vivado:** validated **only with 2023.2** (Linux, local). **Older versions were not tested.** The scripts only use commands that exist from 2020.2 to 2024.x, but that comes from static review, not from a run.
- **Board run (2026-11-28):** this SoC, built with these scripts but with the v2 image of [`../af_v18_stream/`](../af_v18_stream/README.md) (self-test + stream mode), was run on a Basys 3 (self-test 32/32 PASS, log in `../af_v18_stream/results/board_selftest_uart_manual.txt`). On the whole internal test split (6 638 windows) the board gave the same decision as the bit-true INT8 model. Full write-up: [`doc/sw_docs/fpga_af/`](../../doc/sw_docs/fpga_af/build/af_fpga.pdf).

## 1. Step by step on Windows

1. **Copy the folder** `af_v18` (or extract `af_v18_bundle.zip`) to a **short path without spaces or accents**, for example `C:\work\af_v18`. The root may have **at most 100 characters**: Vivado creates paths of up to 92 characters below it (measured in `build\bd\...\ipshared\...`), and the Windows limit is 260.
2. **Open a Command Prompt** (`cmd.exe`) and load the Vivado environment:
   ```bat
   C:\Xilinx\Vivado\2023.2\settings64.bat
   cd /d C:\work\af_v18
   ```
   Replace `2023.2` with your version. If you skip `settings64.bat`, `run_all.bat` looks for the newest Vivado under `C:\Xilinx\Vivado\*` by itself.
   The **"Vivado 20xx.x Tcl Shell"** shortcut also works: inside it, `cd C:/work/af_v18` and then `exec cmd /c run_all.bat`. In that case the output only appears at the end.
3. **Run the flow:**
   ```bat
   run_all.bat
   ```
   - **[1/2] Co-simulation.** `scripts\run_cosim.tcl` runs the full SoC in xsim with the real firmware and decodes the UART. By default (`quick`) it uses 4 windows: the two of patient 06995 and two of 04048. **It must print `COSIM RESULT: PASS`** and write `PASS` to `reports\cosim_status.txt`; otherwise the build does not start. `run_all.bat` requires both conditions and does not rely only on the exit code of `vivado.bat`.
     - Duration: about 25 min (local reference with Vivado 2023.2: see `reports\README_reports.md`). The time is dominated by the accelerator (4 × 242 419 cycles at 50 MHz). In `quick` mode the UART runs at 1 Mbaud.
     - `run_all.bat full`: all 32 windows, at 1 Mbaud. About 160 ms simulated, roughly 3 hours. **This mode was not validated to the end locally** (run interrupted after window 7, with 0–7 OK). The 32 windows were covered on the RTL by the AXIS TB and by the UVM (32/32), and later on the board; see `reports\README_reports.md`.
     - `run_all.bat uart115k`: 1 window with the UART at **115200**, exactly the board path. Takes about 30 min.
     - The firmware knows it is running in simulation through the **NEORV32 SYSINFO** register (bit `SOC[31]`, which is 1 only in a simulator). Only in that case does it read the "straps" the testbench drives on the GPIO inputs to select the mode.
   - **[2/2] Build.** `scripts\build.tcl` runs synthesis, implementation and `build\impl\soc_top.bit`. **It must print `BUILD RESULT: PASS`** (and `reports\build_status.txt` = `PASS`), which requires timing closure (WNS ≥ 0 and WHS ≥ 0). Takes about 10 min.
4. **Program the board.** Connect the Basys 3 through the micro-USB cable (PROG/UART) and turn on the POWER switch; JTAG works with JP1 in any position. Run:
   ```bat
   vivado -mode batch -source scripts\program.tcl
   ```
   Programming goes to SRAM and is lost at power-off. **The switches do not matter:** on hardware the firmware ignores them and always runs the 32 windows at 115200.
5. **Open the serial terminal:** the Basys 3 COM port (the higher-numbered "USB Serial Port", from the FTDI), **115200 baud, 8N1, no flow control**. PuTTY, Tera Term or the Arduino Serial Monitor all work.
6. **Press btnC** (centre button, the reset). The firmware runs the 32 windows in about 0.3 s and prints the report.

Individual commands, from the bundle folder:
```bat
vivado -mode batch -source scripts\run_cosim.tcl              & rem quick co-sim (4 windows)
vivado -mode batch -source scripts\run_cosim.tcl -tclargs full & rem co-sim with 32 windows
vivado -mode batch -source scripts\build.tcl
vivado -mode batch -source scripts\program.tcl
vivado -mode batch -source scripts\build_bd.tcl               & rem optional: block design
```

## 2. Expected output on the board (115200 baud)

The columns are: `id patient label expected logit_expected got framing_error hw_cycles cpu_cycles status`.
- `expected` and `logit` come from the bit-true INT8 model (the logit is the expected one; the board does not return it).
- `got` is the `pred` read from the accelerator.
- `hw_cycles` is measured by the wrapper and is always 242419 (the core schedule does not depend on the data).
- `cpu_cycles` is the `mcycle` measured by the CPU, including sending and waiting. The values below are approximate.

The **first line** always shows the detected mode. On the board it must say `HARDWARE ... switches ignored`; if it says `SIMULATION`, the bitstream is not the one produced by `build.tcl`.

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

The PASS criterion is **hardware decision = decision of the bit-true INT8 model** (32/32), not clinical accuracy; the board returns only the decision, not the logit. The `clinical` line (28/32 = 87.5 %) only reports the hits against the medical label. The model's own errors must be reproduced as well: windows 1, 21 and 31 of 06995 are known false positives (cause not measured; the "sinus tachycardia" label is not confirmed by the reference annotation, see `doc/ml_spec/capitulos/05_fa_iteracoes.tex`), and window 28 of 08219 is a false negative.

Window lines 0 to 3 above came out exactly like this in the local co-simulation (`reports/local_logs/`); there the first line says `SIMULATION/...`. `run_all.bat` writes yours to `reports/cosim_uart0_<mode>.log`.

The `hw_cycles` of 242 419 is 1.04 % above the SPEC budget of 239 925. This is the divergence D6 (`reports/divergencia_latencia.md`): +995 cycles come from the core (flush 2/2/2 in the RTL against 2/0/1 in the SPEC) and +1 499 from the wrapper. There is no functional impact.

> **Note (2026-11-28):** the reports of this bundle predate SPEC rev. 1.4 and still call D6 open. Rev. 1.4 adopted the RTL flush 2/2/2, so the SPEC budget is now 240 920 cycles and the core matches it. The remaining 1 499 cycles belong to the wrapper (approved divergence D3).

## 3. LEDs

| LED | Meaning |
|---|---|
| LD0 | heartbeat: toggles on every processed window |
| LD1 | **PASS**: every window equal to the INT8 model |
| LD2 | **FAIL**: at least one divergence, framing error or timeout |
| LD3 | running (on from reset to the end of the test) |
| LD15..LD8 | number of processed windows, in binary (32 = `00100000` → only LD13 on) |

Final LED pattern per mode:

| Mode (first UART line) | Windows | LEDs at the end (PASS) |
|---|---|---|
| `HARDWARE` (the board, always) | 32 | **LD1 + LD13** |
| `SIMULATION/quick` | 4 | LD1 + LD10 |
| `SIMULATION/full` | 32 | LD1 + LD13 |
| `SIMULATION/uart115k` | 1 | LD1 + LD8 |

On FAIL, LD2 lights instead of LD1. During the run LD3 and the counter are on and LD0 blinks.

**Switches:** none is used on the board. The firmware only reads the GPIO inputs when SYSINFO reports a simulation.

## 4. In case of FAIL

| Symptom | What to check |
|---|---|
| `COSIM RESULT: FAIL` | `reports\cosim_simulate_quick.log`: the last `[UART]` line shows where it stopped. `ERROR: timeout` with no UART line means the CPU did not boot; check that `rtl\neorv32\neorv32_imem_image.vhd` is the bundle's (sha256 in `MANIFEST.sha256`). Run `certutil -hashfile <file> SHA256` to compare files. |
| Compilation error in xsim or synthesis | Only 2023.2 was tested. With another version, send the log (`reports\vivado_cosim.log` or `vivado_build.log`). Also check the files against `MANIFEST.sha256`. |
| `BUILD RESULT: FAIL (timing not met)` | `reports\timing_summary.rpt`. Locally the WNS was +6.84 ns at 50 MHz, so a failure here points to another version or part. Check the part `xc7a35tcpg236-1`. |
| Empty terminal | Wrong COM port (use the higher number), baud other than 115200, or btnC was not pressed after opening the terminal. |
| Lines with `MISMATCH` | The hardware diverged from the INT8 model. Write down id, patient, got and expected, keep the serial log and send it together with the whole `reports\` folder. |
| `TIMEOUT` or `err=1` | The accelerator did not answer or there was a framing error. Press btnC and repeat. If it persists, send the log. |
| LD2 on with no serial output | Run the co-simulation and the terminal again and send `reports\`. |

For any FAIL, send the `reports\` folder (it includes `vivado_cosim.log`, `vivado_build.log`, `cosim_*.log` and `*.rpt`) and the serial terminal text.

## 5. Architecture

```
100 MHz (W5) -> MMCM -> 50 MHz -----------------------------+
                                                            |
NEORV32 rv32imc (IMEM 64 KiB ROM w/ firmware, DMEM 16 KiB)  |
  UART0 -> RsTx/RsRx (A18/B18)       GPIO -> LEDs / switches|
  SLINK TX ==AXI4-Stream 32b==> afib_axis_wrapper ---------+
  SLINK RX <==AXI4-Stream 32b== afib_axis_wrapper
                                    |  8-bit serial, MSB first (en/valid_in/data_in, busy/valid_out/pred_out)
                                    v
                          afib_target_top (tape-out core, unchanged; only the weights are v18)
```

- **s_axis:** 4 INT8 samples per word (little endian), 375 words per window, `tlast` on the last one.
- **m_axis:** one word per window: `[0]` pred, `[1]` framing error, `[31:8]` cycles. `tlast = 1`.
- **Datapath clock gate:** a `BUFGCE`, through the core's own `AFIB_ICG_CELL` hook (`rtl/afib/afib_fpga_icg.v`). The core files were not changed.
- **Divergence D3 (approved):** SPEC §3.1 has the host launching on the falling edge. Here the host is the wrapper, synchronous on the rising edge, with identical per-cycle semantics. The deviation lives only in the wrapper; the core is identical to the tape-out.
- **50 MHz is a limit of the FPGA prototype, not of the ASIC SPEC (10 MHz).** At 100 MHz the core does not close (WNS −1.82 ns). The critical path is `gap_q` → activation mux → 8×8 LUT multiplier → 21-bit adder → `acc_q` (11.5 ns, 14 logic levels). It was measured out of context with the behavioural latch, but the data path alone (11.46 ns) already exceeds the 10 ns period: the limit is intrinsic to the core and unrelated to the latch or the `BUFGCE`.
- **Details:** `reports/conformidade.md` and `reports/recursos.md`.

## 6. Contents

| Folder | Contents |
|---|---|
| `rtl/afib/` | Core (byte-for-byte copy of the tape-out RTL, plus the v18 `afib_params.svh`), `afib_axis_wrapper.sv`, `afib_axis_top.v` (Verilog-2001 top for IP packaging), `afib_fpga_icg.v` |
| `rtl/neorv32/` | NEORV32 v1.13.7.2 (`file_list.f` = official compile order, library `neorv32`) with the `afib_cosim` image |
| `rtl/neorv32_ip/` | `neorv32_vivado_ip.vhd` and the AXI bridge, used only by `build_bd.tcl` |
| `rtl/soc_top.vhd` | SoC top: MMCM, reset, NEORV32 and accelerator wired directly through AXIS |
| `constraints/basys3.xdc` | Pins checked against Digilent's Basys-3-Master.xdc |
| `scripts/` | `run_cosim.tcl`, `build.tcl` (non-project), `program.tcl`, `build_bd.tcl` (optional) and `sources.tcl` (file lists) |
| `sim/tb_soc.sv` | SoC testbench (clock, reset, mode straps, UART decoder, PASS/FAIL) |
| `sim/tb_afib_axis.sv` | Reference: the wrapper TB used locally with VCS (gaps, backpressure, framing, latency decomposition) |
| `firmware/` | `main.c`, `Makefile`, `ecg_vectors.h`, `main.elf`, `neorv32_raw_exe.bin`, `main.asm`. Reference only: the Windows flow does not recompile |
| `reports/` | Conformance, resources, metrics, logs and reports of the local validations (in Portuguese) |
| `MANIFEST.sha256` | sha256 of every file in the bundle |

### Optional path: block design

`scripts\build_bd.tcl` packages `afib_axis_top` and NEORV32 as IP and builds the `soc_bd` BD: clk_wiz, proc_sys_reset, NEORV32 `s0_axis` → afib `s_axis` and afib `m_axis` → NEORV32 `s1_axis`. It then validates the BD and generates the wrapper. Open `build\bd\bd.xpr` in the GUI to see the connections. This path is **not** the validation path and does not produce a bitstream. Locally, the BD was validated and synthesised.

### Regenerating the firmware (Linux only, with the NEORV32 repository)

```
cd neorv32/sw/example/afib_cosim && make clean_all && make elf asm bin image
cp neorv32_imem_image.vhd <bundle>/rtl/neorv32/
```
Do not use `make install`: it would overwrite `rtl/core` of the NEORV32 repository. The vectors come from `ml/af/target_hw/src/export_ecg_vectors.py`.
