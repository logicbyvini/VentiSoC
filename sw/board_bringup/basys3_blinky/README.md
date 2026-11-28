# basys3_blinky: board bring-up test (Basys 3)

The smallest possible design, used on 2026-11-28 to check the Basys 3, the USB/JTAG cable and the
Vivado 2023.2 hardware manager before loading the AFib SoC (`sw/af_v18`). It has nothing to do with
the accelerator.

| Item | Value |
|---|---|
| Part | `xc7a35tcpg236-1` |
| Logic | `top.v`: LD0 toggles every 0.5 s (1 Hz blink at 100 MHz), LD1 follows switch SW0 |
| Constraints | `basys3.xdc`: W5 clock (100 MHz), V17 SW0, U16/E19 LD0/LD1 |
| Timing (local) | WNS +6.470 ns, WHS +0.262 ns |

```sh
vivado -mode batch -source build.tcl     # top.bit, timing.rpt
vivado -mode batch -source program.tcl   # JTAG, volatile (SRAM)
```

Run from this directory. Build outputs (`top.bit`, `*.rpt`, `*.log`, `.Xil/`) are not versioned.
