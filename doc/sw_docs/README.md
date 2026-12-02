# sw_docs: software and FPGA documentation

| Document | Scope | Source | PDF |
|---|---|---|---|
| **AFIB_FPGA_SW** Rev. 1.1 | AF v18 accelerator in a NEORV32 SoC on the Basys 3. Covers the architecture, firmware v1/v2, stream protocol, host tool, methodology (verification ladder), resources, timing, latency, board results on the full test split, divergences D1–D6, limitations, reproduction and traceability | [`fpga_af/af_fpga.tex`](fpga_af/af_fpga.tex) | [`fpga_af/build/af_fpga.pdf`](fpga_af/build/af_fpga.pdf) |

**Version emulated on the FPGA:** AF **v18** (`v18_DualLead_ApplesToApples`, hash `4EBF3FF6`). The core RTL is
byte-for-byte the v18 tape-out RTL (`doc/hw_docs/rtl_tapeout_v18.sha256`). On 2026-11-28 the board ran the full
internal test split, and 6 638 of 6 638 windows gave the same decision as the bit-true INT8 model (G-Mean 89.00 %). Handoff of this front (Portuguese): [`HANDOFF_fpga_af.md`](HANDOFF_fpga_af.md).

Build: `cd fpga_af && ./compile.sh` (pdflatex, two passes; `./compile.sh clean` removes `build/`). Only the PDF in
`build/` is versioned.

Related documents: the accelerator SPEC [`doc/hw_docs/spec_af/`](../hw_docs/spec_af/af_spec.tex), the verification
plan [`doc/hw_docs/vplan_af/`](../hw_docs/vplan_af/af_vplan.tex), the ASIC back end
[`doc/hw_docs/backend_af/`](../hw_docs/backend_af/af_backend.tex) and the bundle READMEs in [`sw/`](../../sw/README.md).
