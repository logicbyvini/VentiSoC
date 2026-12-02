# sw: embedded software, FPGA bundles and host tools

This folder holds everything that runs **on or next to** the FPGA prototype. It contains the NEORV32
firmware, the Vivado bundles that build the SoC around the AF accelerator, the PC host tool, and the
board results.

> [!IMPORTANT]
> The design emulated on the FPGA is the **AF v18** accelerator: model `v18_DualLead_ApplesToApples`,
> parameter hash `4EBF3FF6`. Its core RTL is byte-for-byte the tape-out RTL in `hw/af/frontend/rtl`
> (sha256 in [`doc/hw_docs/rtl_tapeout_v18.sha256`](../doc/hw_docs/rtl_tapeout_v18.sha256)). It runs
> inside a NEORV32 RISC-V SoC on a Digilent Basys 3 (xc7a35tcpg236-1) at 50 MHz. No VF design was
> run on the FPGA.

Full documentation (architecture, methodology, verification ladder, results, divergences,
limitations): [`doc/sw_docs/`](../doc/sw_docs/README.md).

## Contents

| Path | What it is | State |
|---|---|---|
| [`af_v18/`](af_v18/README.md) | Self-contained Vivado bundle: tape-out core + AXI4-Stream wrapper + NEORV32, xsim co-simulation, build, programming. Firmware v1 (32-window self-test) | ✅ Co-simulated and built (WNS +6.841 ns at 50 MHz). Its SoC and scripts ran on the board with the v2 image of `af_v18_stream` |
| [`af_v18_stream/`](af_v18_stream/README.md) | Firmware v2 (self-test + UART stream mode), PC host `afib_live.py`, board results of the full test split | ✅ Board self-test 32/32 PASS and **6 638 / 6 638 windows with the same decision as the INT8 model**, G-Mean 89.00 % (2026-11-28) |
| [`board_bringup/basys3_blinky/`](board_bringup/basys3_blinky/README.md) | Blink test used to check the board, cable and hardware manager before the SoC | ✅ Run 2026-11-28 |
| [`vf/`](vf/) | Legacy VF firmware (`neorv32/src/main.c`) and its vector generator (`data_test/soc_validation_script.py`) | ⚠️ Historical: built for the legacy VF model (invalid labels, Q6.10). Never run on a board |

## Quick start (AF v18 on the Basys 3)

```sh
# 1. Self-test bundle (Windows: run_all.bat; Linux: the same Tcl scripts)
cd sw/af_v18
vivado -mode batch -source scripts/run_cosim.tcl   # COSIM RESULT: PASS (4 windows, ~12-25 min)
vivado -mode batch -source scripts/build.tcl       # BUILD RESULT: PASS, build/impl/soc_top.bit
vivado -mode batch -source scripts/program.tcl     # JTAG, volatile
# terminal 115200 8N1, press btnC -> 32 windows, RESULT: PASS, LEDs LD1 + LD13

# 2. Stream mode: copy af_v18 out of the repo, swap the IMEM image, rebuild, then from the PC
python sw/af_v18_stream/host/afib_live.py --patient 06995 --speed 5 --max-windows 12   # live demo
python sw/af_v18_stream/host/afib_live.py --no-plot --order as-is --patient 04048 \
       --max-windows 100000 --csv full_04048.csv                                     # decision check
```

Firmware sources are built in a NEORV32 checkout
(`neorv32/sw/example/afib_cosim`, `make clean_all && make elf asm bin image`). The `.c` files and
IMEM images versioned here are copies, pinned by each bundle's `MANIFEST.sha256`.

## Conventions

- **Bundles are frozen.** A new behaviour gets a new folder (`af_v18_stream` extends `af_v18`
  without touching it). Each bundle carries a `MANIFEST.sha256`; check it with
  `sha256sum -c MANIFEST.sha256` from inside the bundle.
- **The pass criterion is decision equality**, not clinical accuracy: every hardware decision must
  equal the decision of the bit-true INT8 model (`ml/af/target_hw/src/afib_golden.py`). The model's own clinical
  errors must be reproduced.
- **Divergences are reported, never adjusted.** The SPEC (`doc/hw_docs/spec_af/af_spec.tex`) rules.
  The bundle files call the latency gap "D6, open" (242 419 vs 239 925 cycles). It was resolved by SPEC rev. 1.4
  (flush 2/2/2, 240 920 cycles for the core); the remaining 1 499 cycles are the wrapper's (approved D3). See
  [`af_v18/reports/divergencia_latencia.md`](af_v18/reports/divergencia_latencia.md) and the FPGA report.
- Reports inside the bundles (`af_v18/reports/*.md`) are in Portuguese; READMEs are in English.
