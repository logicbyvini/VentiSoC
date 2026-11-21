# AFIB_ASIC accelerator - backend (RTL-to-GDSII)

Physical implementation of `afib_target_top` (1D-CNN AFib accelerator, spec
`doc/hw_docs/spec_af/af_spec.tex`) with the Synopsys tool chain, at **10 MHz**.

Full documentation (flow, results, issues and resolutions):
`doc/hw_docs/backend_af/af_backend.tex` (`./compile.sh` → `build/af_backend.pdf`).
Raw engineering log of the bring-up: [`doc/ISSUE_LOG.md`](doc/ISSUE_LOG.md).

> **Technology note.** The spec targets TSMC 65 nm LP. No foundry PDK is
> installed, so the flow runs on the open **Nangate45 Open Cell Library
> (FreePDK45)** as a generic stand-in. The scripts are technology-parametrised
> (`scripts/common/setup.tcl`); porting to TSMC 65LP means swapping
> `tech/` and the few layer names listed in the documentation.

## Tool chain

| Step | Tool (X-2025.06-SP2) | Script |
|------|----------------------|--------|
| NDM reference library | Library Manager `icc2_lm_shell` | `scripts/lib/build_ndm.tcl` |
| RTL synthesis | Fusion Compiler `fc_shell` (`compile_fusion`) | `scripts/syn/syn.tcl` |
| Logic equivalence (RTL vs synth / vs P&R) | Formality `fm_shell` | `scripts/fm/fm.tcl` |
| Floorplan, I/O, power grid | Fusion Compiler | `scripts/pnr/01_floorplan.tcl` |
| Placement / physical optimisation | Fusion Compiler | `scripts/pnr/02_place.tcl` |
| Clock tree synthesis | Fusion Compiler (`clock_opt`) | `scripts/pnr/03_cts.tcl` |
| Routing / post-route optimisation | Fusion Compiler (`route_auto`, `route_opt`) | `scripts/pnr/04_route.tcl` |
| Fillers, DRC/LVS checks, GDSII/DEF/SPEF | Fusion Compiler | `scripts/pnr/05_finish.tcl` |
| Signoff STA, SDF | PrimeTime `pt_shell` | `scripts/sta/pt_signoff.tcl` |
| Post-layout gate-level simulation (SDF) | VCS | `scripts/gls/tb_gls.sv` |
| Activity-based power (SAIF) | PrimeTime / PrimePower | `scripts/sta/pt_power.tcl` |

## Usage

```sh
cd hw/af/backend
make all            # ndm syn fm_syn pnr fm_pnr sta gls power summary
make summary        # signoff summary from the reports
make syn | pnr | sta | gls ...   # individual steps (see Makefile header)
make gls GLS_NWIN=4 # fewer GLS windows (default: 48 clinical windows)
make clean
```

Each step runs in batch (stdin from `/dev/null`, wall-clock `timeout`); a step
fails the make if its log contains `Error` / `stopped at` or if the expected
result line (Formality `SUCCEEDED`, `GLS RESULT: PASSED`) is missing.

## Directory layout

```
backend/
├── Makefile
├── constraints/afib_target_top.sdc   timing constraints (10 MHz, half-cycle I/O)
├── rtl/afib_clock_gate_ng45.sv       technology view of the ICG (CLKGATETST_X1)
├── scripts/
│   ├── common/   setup.tcl (paths, knobs), fc_tech_setup.tcl (MCMM, TLU+, PG nets),
│   │             gds_layers.py (stdlib GDSII summary)
│   ├── lib/      build_ndm.tcl
│   ├── syn/      syn.tcl
│   ├── fm/       fm.tcl (FM_IMPL=syn|pnr)
│   ├── pnr/      01_floorplan … 05_finish, pnr_common.tcl, snapshot.tcl
│   ├── sta/      pt_signoff.tcl, pt_power.tcl
│   └── gls/      tb_gls.sv
├── tech/nangate45/                   library views (see tech/nangate45 licenses)
├── doc/          ISSUE_LOG.md, img/ (layout snapshots)
├── outputs/      (generated) netlists, SDC, DEF, SPEF, SDF, LEF, GDSII
├── reports/      (generated) per-stage reports
└── work/         (generated) NDM, design library, run directories, logs
```

## Inputs and outputs

* **RTL:** `hw/af/frontend/rtl/*.sv` (golden, unchanged). Only
  `afib_clock_gate.sv` is replaced in the implementation file list by
  `rtl/afib_clock_gate_ng45.sv` (same module, Nangate ICG cell).
* **Deliverables** (`outputs/pnr`, `outputs/sta`): `afib_target_top.gds`
  (merged with the cell GDS), `.def`, `.lef` (abstract), `.pnr.v` (logical
  netlist), `.pnr.pg.v` (with PG/fillers), `.sdc`, `.nominal_25.spef`,
  `afib_target_top.sdf`.

## Third-party library data

`tech/nangate45/` contains the Nangate45 Open Cell Library (Apache-2.0, Si2 /
NCSU FreePDK45) as packaged by
[ABKGroup/NanGate45-Synopsys-Enablement](https://github.com/ABKGroup/NanGate45-Synopsys-Enablement)
(`.db`, `.tf`, TLU+, nxtgrd) and
[OpenROAD-flow-scripts](https://github.com/The-OpenROAD-Project/OpenROAD-flow-scripts)
(cell GDS, CDL, KLayout tech), and the Nangate Verilog models. Backend-local
fixes: `*.tiefix.lef`, `*.tiefix.v` (BE-05), `gds/stream_out.map` (BE-07).

## Results of the reference run (Nangate45, 10 MHz, typical)

| Check | Result |
|-------|--------|
| Die / cell area / utilisation | 136.83 x 136.60 um / 8 642 um^2 / 55.6 % |
| Registers / clock gates | 942 / 57 (932 registers gated) |
| Formality RTL vs synth, RTL vs P&R | SUCCEEDED, 945 points, 0 failing |
| Route DRC / opens, LVS shorts / opens | 0 / 0, 0 / 0 |
| PrimeTime setup / hold WNS | +39.378 ns / +0.001 ns (after 50 ps uncertainty) |
| Recovery / removal | +98.721 / +0.002 ns |
| GLS with SDF max / min | 48/48 / 4/4 windows PASS, 0 timing violations |
| Power (SAIF, inference window) | 198 uW (leakage 167 uW), 4.77 uJ per inference |

Issues met and resolved: BE-01 … BE-19 (`doc/ISSUE_LOG.md`).
