# af_v18_stream: stream mode + full test-split validation on the Basys 3

Extension of the [`sw/af_v18`](../af_v18/README.md) bundle, which stays untouched. The SoC is the same
(NEORV32 + AF accelerator v18, hash 4EBF3FF6, 50 MHz); only the firmware changes. It runs the 32-window
self-test (identical to v1) and then enters **stream mode**, in which the PC sends windows over the
UART and receives the prediction.

## Result (2026-11-28, Basys 3, Vivado 2023.2)
- **6 638 / 6 638 test-split windows with the same decision** as the bit-true INT8 model (`afib_golden.bit_true_forward`), 0 errors. The host compares only the decision (`host/afib_live.py:256`, `pred == exp_pred`); the board does not return the logit (D5), so logit equality is shown only in simulation (UVM CP8, wrapper TB probe).
- Clinical metrics on the board = INT8 model: Sens 93.08 %, Spec 85.10 %, **G-Mean 89.00 %**, Acc 88.29 %
  (TP 2475, FN 184, TN 3386, FP 593).
- Per patient: 06995 has Spec 34.58 % (507 FPs, 85 % of the total); a limitation of the model, not of the hardware.
- `hw_cycles` = 242 419 on every window: 240 920 from the core (= SPEC rev. 1.4 budget) + 1 499 from the wrapper (D3). The bundle's "D6" is resolved; see `sw/af_v18/reports/divergencia_latencia.md`.
- Self-test on the board: **32/32 PASS**, clinical 28/32 (the known errors of the model reproduced).
- Validated RTL == RTL delivered for tape-out (`hw/af/frontend/rtl`): see `doc/hw_docs/rtl_tapeout_v18.sha256`.

| Patient | Windows | TP | FN | TN | FP | Sens | Spec |
|---|---:|---:|---:|---:|---:|---:|---:|
| 04048 | 1 007 | 7 | 0 | 947 | 53 | 100.00 % | 94.70 % |
| 04746 | 1 463 | 773 | 6 | 684 | 0 | 99.23 % | 100.00 % |
| 05121 | 1 428 | 744 | 164 | 502 | 18 | 81.94 % | 96.54 % |
| 06995 | 1 464 | 689 | 0 | 268 | 507 | 100.00 % | 34.58 % |
| 08219 | 1 276 | 262 | 14 | 985 | 15 | 94.93 % | 98.50 % |
| **Total** | **6 638** | **2 475** | **184** | **3 386** | **593** | **93.08 %** | **85.10 %** |

Source: `results/full_<patient>.csv` (one row per window, `status = OK` on all 6 638). Provenance: written by `afib_live.py --csv` on 2026-11-28 between 17:03 and 17:16 in `~/fpga_runs/af_v18/host/` and copied here unchanged (same sha256 as the run directory). Recomputed by `doc/ml_spec/scripts/fpga_full_split_metrics.py`.

Self-test UART log of the same board session (firmware v2, 32 windows, `RESULT: PASS`, `HELLO ... selftest PASS`): `results/board_selftest_uart_manual.txt`, copied by hand from the terminal and kept unedited. **Unexplained discrepancy in the `expected` column of window 1:** the log reads `0`, while the firmware image has `exp_pred = 1` for that window (`ecg_vectors.h`; byte at `ecg_meta + 0x1D` = `0x01` in the v2 `main.elf`). The `OK` verdict is computed on the board from `exp_pred` in memory (`firmware/main.c:223`, `pass = !timeout && !ferr && (got == m->exp_pred)`) and does not depend on the printed field (`main.c:228` prints the same `m->exp_pred` afterwards). The other 31 lines match the vectors field by field. The log comes from firmware v2 (it ends with the stream-mode lines; the bitstream was built from the IMEM image of this folder, sha256 `a8db0dbf…`). Firmware v1 prints the same columns in the same order (`sw/af_v18/firmware/main.c:119`, commit `97beb52`; v2: `firmware/main.c:228`, commit `4b832c6`), so the firmware version does not explain it. **Closed (2026-12-02):** raw capture not performed (board unavailable); not reproduced; cause not determined (isolated UART bit flip or transcription error). Note: the full evaluation (6 638 windows, above) came back over the same UART, without CRC on the board-to-PC lines, with 0 mismatches.

Methodology: windows of the AFDB inter-patient test split (same preprocessing and `scale_x` as
`export_ecg_vectors.py`). The windows are **not contiguous in the record** (split grouped by class,
capped at 1000 per class). LTAFDB/NSRDB were not used (they are reserved for the external test).

## Contents

| Path | Contents |
|---|---|
| `firmware/main.c` | `afib_cosim` v2 firmware (self-test + stream mode); the one that ran on the board |
| `firmware/neorv32_imem_image.vhd` | IMEM image built from `main.c`; replaces the v1 image of `sw/af_v18` |
| `firmware/v3_nao_validado/main.c` | v3 draft: bounded wait on SLINK TX. **Not compiled and not tested** |
| `host/afib_live.py` | PC host: sends test-split windows, checks every answer against the INT8 model, live plot, CSV |
| `results/full_*.csv` | Board results of the full test split, one file per patient |
| `results/board_selftest_uart_manual.txt` | Terminal output of the 32-window self-test and the `HELLO` line, copied by hand (unedited) |
| `MANIFEST.sha256` | sha256 of every file in this folder |

## Stream protocol (UART0, 115200 8N1)

| Direction | Frame |
|---|---|
| PC → FPGA, ping | `'S' 'P'` |
| PC → FPGA, window | `'S' 'W' seq[1] data[1500 × INT8] crc16[2, little endian]`, CRC-16/CCITT-FALSE over the 1500 data bytes |
| FPGA → PC | `HELLO afib_stream v2 hash <hex> tag <tag> selftest <PASS\|FAIL>` |
| | `R <seq> <pred> <ferr> <hw_cycles> <cpu_cycles>` result |
| | `T <seq>` accelerator timeout; `E <seq> CRC` bad checksum (window not run); `E <seq> RX` inter-byte gap > 50 ms |

The PC must wait for the answer before sending the next window: the UART RX FIFO has depth 1.

LEDs in stream mode: LD1/LD2 keep the self-test result, LD4 = stream mode active, LD0 = heartbeat per
window, LD15 = last window AFib, LD14 = last window Normal, LD13..LD8 = windows received (mod 64).

## Reproduce
1. Copy `sw/af_v18` out of the repository and replace `rtl/neorv32/neorv32_imem_image.vhd` with the one in this folder.
2. `vivado -mode batch -source scripts/build.tcl` and `scripts/program.tcl`; btnC → self-test PASS + `HELLO afib_stream v2`.
3. `python host/afib_live.py --no-plot --order as-is --patient <id> --max-windows 100000 --csv full_<id>.csv`
   (demo: `python host/afib_live.py --patient 06995 --speed 5 --max-windows 12`). Needs wfdb, numpy, matplotlib, pyserial.

Firmware source: `~/Projetos/neorv32/sw/example/afib_cosim` (`make clean_all && make elf asm bin image`).
