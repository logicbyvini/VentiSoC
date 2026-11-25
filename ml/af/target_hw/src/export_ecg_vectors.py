r"""
File: export_ecg_vectors.py

Title: ECG Window Exporter for the NEORV32 + AFib Accelerator FPGA Co-Simulation

Topic: HW/SW co-design (firmware test vectors)
    Exports N balanced windows of the inter-patient TEST split, already in the
    accelerator input format (INT8, Spec 1.1 step 4), as a C header
    `ecg_vectors.h` for the bare-metal firmware `afib_cosim` (NEORV32).

    - Preprocessing is *reused* unchanged: `dsp_pipeline.fetch_inter_patient_data`
      (same filters, resampling, z-score, inter-patient split).
    - Input quantization is the one of `export_weights.simulate_asic_bit_true`:
      `scale_x = P99.95(|X_train|) / 127`, `x_q = clip(round(x / scale_x), -128, 127)`.
    - Expected logit / class come from the bit-exact INT8 model
      `afib_golden.bit_true_forward`, run with the parameters parsed from the
      exported `afib_params.svh` (its AFIB_PARAM_HASH32 is re-checked).
    - Consistency check: every selected window that also appears in the UVM
      vectors (`tb_vectors/`) must have identical stimulus and logit.

    Selection: N/2 AFib + N/2 Normal, round-robin over the test patients that
    have windows of that class (random window per patient, fixed seed), with
    patient 06995 forced into both classes. The first `n_sim` windows (default
    4) are the co-simulation subset: 06995 AFib, 06995 Normal, then one AFib and
    one Normal of other patients.

Usage:
    python export_ecg_vectors.py --svh ../staging/v18/afib_params.svh \
        --tb-vectors ../staging/v18/tb_vectors --out ../staging/v18/ecg_vectors.h -n 32
"""

import os
import re
import sys
import json
import argparse
import numpy as np

from dsp_pipeline import fetch_inter_patient_data
import afib_golden as ag

TARGET_FS = 60
WINDOW_SEC = 25
N_SAMPLES = TARGET_FS * WINDOW_SEC
FORCED_PATIENT = "06995"


def parse_svh(path):
    """Returns (params, hash32, version_tag) from a generated afib_params.svh."""
    txt = open(path).read()
    tag = re.search(r'AFIB_VERSION_TAG\s*=\s*"([^"]+)"', txt).group(1)
    nc = re.sub(r"//[^\n]*", "", txt)

    def lits(body):
        return [(-1 if m.group(1) == "-" else 1) * int(m.group(2))
                for m in re.finditer(r"(-?)\s*\d+'s?[dD]\s*(\d+)", body)]

    def arr(name):
        return lits(re.search(rf"\b{name}\b[^=]*=\s*'\{{(.*?)\}};", nc, re.S).group(1))

    def sc(name):
        return int(re.search(rf"\b{name}\s*=\s*(\d+)\s*;", nc).group(1))

    shapes = {1: (4, 1, 5), 2: (8, 4, 5), 3: (16, 8, 5)}
    p = {}
    for i, s in shapes.items():
        p[f"w{i}"] = np.array(arr(f"W_CONV{i}"), dtype=np.int64).reshape(s)
        p[f"b{i}"] = np.array(arr(f"B_CONV{i}"), dtype=np.int64)
        p[f"shift{i}"] = sc(f"SHIFT_CONV{i}")
    p["w_fc"] = np.array(arr("W_FC"), dtype=np.int64)
    p["b_fc"] = lits(re.search(r"\bB_FC\s*=\s*([^;]+);", nc).group(1))[0]
    assert sc("SHIFT_GAP") == 6
    h32 = int(re.search(r"AFIB_PARAM_HASH32\s*=\s*32'h([0-9A-Fa-f_]+)", nc).group(1).replace("_", ""), 16)
    return p, h32, tag


def select(y, pid, n, seed):
    rng = np.random.default_rng(seed)
    patients = sorted(set(pid.tolist()))
    chosen = {}
    for cls in (1, 0):
        pool = {p: list(rng.permutation(np.where((pid == p) & (y == cls))[0])) for p in patients}
        order = [FORCED_PATIENT] + [p for p in patients if p != FORCED_PATIENT]
        sel = []
        while len(sel) < n // 2 and any(pool[p] for p in order):
            for p in order:
                if pool[p] and len(sel) < n // 2:
                    sel.append(int(pool[p].pop(0)))
        assert len(sel) == n // 2, f"not enough windows of class {cls}"
        chosen[cls] = sel
    # interleave AFib/Normal: [06995 AFib, 06995 Normal, other AFib, other Normal, ...]
    out = []
    for a, b in zip(chosen[1], chosen[0]):
        out += [a, b]
    return out


def main():
    ap = argparse.ArgumentParser(description="Export ECG test windows as ecg_vectors.h for NEORV32")
    ap.add_argument("--svh", required=True, help="exported afib_params.svh (defines the INT8 model)")
    ap.add_argument("--tb-vectors", default=None, help="tb_vectors/ of the same export (consistency check)")
    ap.add_argument("--out", required=True, help="output header path (ecg_vectors.h)")
    ap.add_argument("-n", "--num-windows", type=int, default=32)
    ap.add_argument("--n-sim", type=int, default=4, help="windows of the co-simulation subset")
    ap.add_argument("--seed", type=int, default=2026)
    a = ap.parse_args()
    assert a.num_windows % 2 == 0 and a.n_sim <= a.num_windows

    params, h32_svh, tag = parse_svh(a.svh)
    _, h32 = ag.params_hash(params)
    assert h32 == h32_svh, f"parameter hash mismatch: svh {h32_svh:08X} vs parsed {h32:08X}"

    X_train, _, _, _, X_test, y_test, (_, _, id_test) = fetch_inter_patient_data(
        target_fs=TARGET_FS, window_sec=WINDOW_SEC, return_patient_ids=True)
    scale_x = float(np.percentile(np.abs(X_train), 99.95)) / 127.0
    x_q = np.clip(np.round(X_test / scale_x), -128, 127).astype(np.int64)
    y = y_test.astype(int)

    ref = ag.bit_true_forward(x_q, params)
    logit_all, pred_all = np.asarray(ref["acc_fc"], dtype=np.int64), np.asarray(ref["pred"], dtype=np.int64)

    idx = select(y, id_test, a.num_windows, a.seed)

    # Consistency with the UVM vectors of the same export (stimulus + logit, bit-exact).
    n_cross = 0
    if a.tb_vectors:
        man = json.load(open(os.path.join(a.tb_vectors, "manifest.json")))
        assert man["param_hash32"].upper() == f"{h32:08X}", "tb_vectors come from another parameter set"
        stim = [int(l, 16) for l in open(os.path.join(a.tb_vectors, "stimulus_ecg_int8.hex"))
                if l.strip() and not l.startswith("//")]
        for k, w in enumerate(man["windows"]):
            ti = w["test_index"]
            s = np.array(stim[k * N_SAMPLES:(k + 1) * N_SAMPLES], dtype=np.int64)
            s = np.where(s > 127, s - 256, s)
            assert np.array_equal(s, x_q[ti]), f"stimulus mismatch on test window {ti}"
            assert int(w["logit"]) == int(logit_all[ti]), f"logit mismatch on test window {ti}"
            n_cross += 1

    os.makedirs(os.path.dirname(os.path.abspath(a.out)), exist_ok=True)
    n = len(idx)
    with open(a.out, "w") as f:
        f.write("// =============================================================================\n")
        f.write("// ecg_vectors.h - GENERATED by ml/af/target_hw/src/export_ecg_vectors.py, DO NOT EDIT\n")
        f.write(f"// Version tag     : {tag}\n")
        f.write(f"// Parameter hash  : {h32:08X}\n")
        f.write(f"// Input scale_x   : {scale_x:.10f} (x_q = clip(round(x_zscore/scale_x),-128,127))\n")
        f.write(f"// Windows         : {n} test windows ({n//2} AFib + {n//2} Normal), {N_SAMPLES} INT8 each\n")
        f.write("// Expected values : bit-exact INT8 model (afib_golden.bit_true_forward)\n")
        f.write("// Sample packing  : word w of a window = samples 4w..4w+3, little endian (AXIS beat)\n")
        f.write("// =============================================================================\n")
        f.write("#ifndef ECG_VECTORS_H\n#define ECG_VECTORS_H\n\n#include <stdint.h>\n\n")
        f.write(f"#define ECG_PARAM_HASH32 0x{h32:08X}u\n")
        f.write(f'#define ECG_VERSION_TAG  "{tag}"\n')
        f.write(f"#define ECG_N_WIN        {n}\n")
        f.write(f"#define ECG_N_SIM        {a.n_sim}\n")
        f.write(f"#define ECG_N_SAMPLES    {N_SAMPLES}\n")
        f.write(f"#define ECG_N_WORDS      {N_SAMPLES // 4}\n\n")
        f.write("typedef struct {\n  uint32_t test_idx;\n  int32_t  exp_logit;\n  uint8_t  label;\n"
                "  uint8_t  exp_pred;\n  char     patient[6];\n} ecg_meta_t;\n\n")
        f.write("static const ecg_meta_t ecg_meta[ECG_N_WIN] = {\n")
        for i in idx:
            f.write(f'  {{{i:5d}u, {int(logit_all[i]):+7d}, {y[i]}, {int(pred_all[i])}, "{id_test[i]}"}},\n')
        f.write("};\n\n")
        f.write("static const uint32_t ecg_samples[ECG_N_WIN][ECG_N_WORDS] = {\n")
        for i in idx:
            b = (x_q[i] & 0xFF).astype(np.uint32)
            words = b[0::4] | (b[1::4] << 8) | (b[2::4] << 16) | (b[3::4] << 24)
            f.write(f"  {{ // test_idx {i}, patient {id_test[i]}, label {y[i]}\n")
            for r in range(0, len(words), 8):
                f.write("    " + ", ".join(f"0x{int(v):08X}u" for v in words[r:r + 8]) + ",\n")
            f.write("  },\n")
        f.write("};\n\n#endif /* ECG_VECTORS_H */\n")

    data_bytes = n * N_SAMPLES + n * 16
    print(f"[ecg_vectors] {a.out}: {n} windows, tag {tag}, hash {h32:08X}, scale_x {scale_x:.8f}")
    print(f"[ecg_vectors] data size ~{data_bytes} bytes ({data_bytes/1024:.1f} KiB), "
          f"cross-checked against {n_cross} UVM windows")
    for k, i in enumerate(idx):
        print(f"   {k:2d} test_idx {i:5d} patient {id_test[i]} label {y[i]} exp_pred {int(pred_all[i])} "
              f"logit {int(logit_all[i]):+7d}{'  [sim]' if k < a.n_sim else ''}")
    acc = np.mean([pred_all[i] == y[i] for i in idx]) * 100
    print(f"[ecg_vectors] INT8 model vs label on the selection: {acc:.1f}%")


if __name__ == "__main__":
    sys.exit(main())
