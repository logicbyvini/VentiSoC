"""
File: afib_golden.py

Title: Bit-True Golden Model, Parameter Hash & Verification Artifact Writers

Author: Vinícius Eduardo Lopes da Silva

Topic: Single Source of Truth for RTL, DPI-C Reference Model and UVM Vectors
    NumPy-only (no PyTorch) companion of `export_weights.py`. Everything the
    verification environment consumes is generated here, from one `params`
    dictionary, so that RTL (`afib_params.svh`), the DPI-C reference model
    (`afib_params.h`) and the test vectors can never drift apart silently.

    - *Bit-true forward pass with checkpoints*: reproduces
      `export_weights.simulate_asic_bit_true` exactly and additionally returns
      every architectural checkpoint of `AFIB_ASIC_MICRO_SPEC` Rev. 1.2
      (CP0..CP9): Conv1/2/3 activations (consumed positions only), Pool1/2/3,
      GAP sums, GAP operands, 21-bit logit and decision.
    - *Parameter hash*: SHA-256 over a canonical integer serialization of all
      shifts, weights and biases. The 32-bit prefix (`AFIB_PARAM_HASH32`) is
      emitted in the SV header, the C header and every vector manifest.
    - *Writers*: `afib_params.svh`, `afib_params.h`, per-window `$readmemh`
      checkpoint files, `manifest.json` and `windows.list`.

    Hex conventions (all files, `$readmemh` compatible, `//` comments allowed):
        - INT8 inputs:            2 hex digits, two's complement.
        - UINT7 activations:      2 hex digits.
        - GAP sums (UINT13):      4 hex digits.
        - Logit (INT21):          6 hex digits, 21-bit two's complement
                                  (load into `logic signed [20:0]`).
        - Conv/Pool order:        position-major, channel-minor, i.e. the order
                                  in which the RTL produces them (Spec Rev. 1.2 §6.4).

See Also:
    - `export_weights.py`: PTQ export flow that calls this module.
    - `afib_ref_model.c`: C reference model (M2) compiled against `afib_params.h`.
    - `sched_model.py`: cycle-accurate model of the RTL schedule.
"""

import hashlib
import json
import os

import numpy as np

"""
Group: Architecture Constants (AFIB_ASIC_MICRO_SPEC Rev. 1.2)
"""
N_SAMPLES = 1500
KERNEL = 5
C_IN = (1, 4, 8)
C_OUT = (4, 8, 16)
CONSUMED_CONV = (1500, 498, 165)    # conv positions consumed by MaxPool(3,3), Spec §6.4
POOL_LEN = (500, 166, 55)
SHIFT_GAP = 6
ACC_MIN_21B = -(1 << 20)
ACC_MAX_21B = (1 << 20) - 1
VECTOR_FORMAT_VERSION = 1


# =============================================================================
# Bit-true model
# =============================================================================
def _conv1d_pad2(h, w):
    """
    Function: _conv1d_pad2

    Exact integer equivalent of PyTorch `Conv1d(padding=2)` (cross-correlation,
    no kernel flip) without bias.

    Parameters:
        h (np.ndarray): Activations `[N, C_in, L]` (int64).
        w (np.ndarray): Weights `[C_out, C_in, K]`.

    Returns:
        np.ndarray: `[N, C_out, L]` int64 MAC sums.
    """
    hp = np.pad(h, ((0, 0), (0, 0), (2, 2)))
    win = np.lib.stride_tricks.sliding_window_view(hp, KERNEL, axis=2)   # [N, C_in, L, K]
    return np.einsum("nilk,oik->nol", win, w.astype(np.int64), optimize=True)


def _maxpool3(h):
    """MaxPool1d(kernel_size=3, stride=3, ceil_mode=False) on `[N, C, L]`."""
    n_out = h.shape[-1] // 3
    return h[..., : 3 * n_out].reshape(h.shape[0], h.shape[1], n_out, 3).max(axis=-1)


def bit_true_forward(x_q, params, keep_checkpoints=False, chunk=256):
    """
    Function: bit_true_forward

    Bit-true integer inference identical to `simulate_asic_bit_true`, with
    optional extraction of all architectural checkpoints.

    Parameters:
        x_q (np.ndarray): Quantized INT8 windows `[N, 1500]` (or `[1500]`).
        params (dict): Keys `w1..w3`, `b1..b3`, `shift1..shift3`, `w_fc`, `b_fc`.
        keep_checkpoints (bool, optional): Return CP1..CP7 arrays (memory grows
            with N; use only for the windows that will be exported).
        chunk (int, optional): Windows processed per batch. Defaults to `256`.

    Returns:
        dict: Always `"acc_fc"` `[N]` int64 and `"pred"` `[N]` uint8. With
            checkpoints also `"conv1".."conv3"` `[N, C, consumed]`,
            `"pool1".."pool3"` `[N, C, L]`, `"gap_sum"` and `"gap_int8"` `[N, 16]`
            (all uint8 except `gap_sum` int32).
    """
    x_q = np.atleast_2d(np.asarray(x_q, dtype=np.int64))
    assert x_q.shape[1] == N_SAMPLES, f"Expected windows of {N_SAMPLES} samples, got {x_q.shape}"
    assert x_q.min() >= -128 and x_q.max() <= 127, "Input outside INT8 range"

    out = {"acc_fc": [], "pred": []}
    if keep_checkpoints:
        for key in ("conv1", "conv2", "conv3", "pool1", "pool2", "pool3", "gap_sum", "gap_int8"):
            out[key] = []

    w_fc = np.asarray(params["w_fc"], dtype=np.int64).reshape(1, 16)
    b_fc = int(params["b_fc"])

    for start in range(0, x_q.shape[0], chunk):
        h = x_q[start:start + chunk, None, :]
        for idx in (1, 2, 3):
            b = np.asarray(params[f"b{idx}"], dtype=np.int64).reshape(1, -1, 1)
            acc = _conv1d_pad2(h, np.asarray(params[f"w{idx}"])) + b
            if acc.min() < ACC_MIN_21B or acc.max() > ACC_MAX_21B:
                raise OverflowError(f"21-bit overflow in Conv{idx}")
            act = np.clip(acc >> int(params[f"shift{idx}"]), 0, 127)      # floor shift + single clamp
            h = _maxpool3(act)
            if keep_checkpoints:
                out[f"conv{idx}"].append(act[..., : CONSUMED_CONV[idx - 1]].astype(np.uint8))
                out[f"pool{idx}"].append(h.astype(np.uint8))
        assert h.shape[-1] == POOL_LEN[2]
        gap_sum = h.sum(axis=-1)
        gap_int8 = np.clip(gap_sum >> SHIFT_GAP, 0, 127)
        acc_fc = (gap_int8 * w_fc).sum(axis=-1) + b_fc
        if acc_fc.min() < ACC_MIN_21B or acc_fc.max() > ACC_MAX_21B:
            raise OverflowError("21-bit overflow in FC")
        out["acc_fc"].append(acc_fc)
        out["pred"].append((acc_fc >= 0).astype(np.uint8))
        if keep_checkpoints:
            out["gap_sum"].append(gap_sum.astype(np.int32))
            out["gap_int8"].append(gap_int8.astype(np.uint8))

    return {k: np.concatenate(v, axis=0) for k, v in out.items()}


# =============================================================================
# Parameter hash
# =============================================================================
def canonical_params(params):
    """
    Function: canonical_params

    Canonical integer serialization of the hardwired parameters (fixed key
    order, plain Python ints) used for hashing and for the JSON manifest.
    """
    canon = {
        "format": VECTOR_FORMAT_VERSION,
        "shift": [int(params["shift1"]), int(params["shift2"]), int(params["shift3"]), SHIFT_GAP],
    }
    for idx in (1, 2, 3):
        canon[f"w{idx}"] = np.asarray(params[f"w{idx}"], dtype=np.int64).reshape(-1).tolist()
        canon[f"b{idx}"] = np.asarray(params[f"b{idx}"], dtype=np.int64).reshape(-1).tolist()
    canon["w_fc"] = np.asarray(params["w_fc"], dtype=np.int64).reshape(-1).tolist()
    canon["b_fc"] = int(params["b_fc"])
    return canon


def params_hash(params):
    """
    Function: params_hash

    Returns:
        tuple[str, int]: `(sha256_hex, hash32)` where `hash32` is the first 32
            bits of the digest, used as `AFIB_PARAM_HASH32` in SV and C.
    """
    blob = json.dumps(canonical_params(params), sort_keys=True, separators=(",", ":")).encode()
    digest = hashlib.sha256(blob).hexdigest()
    return digest, int(digest[:8], 16)


def check_param_ranges(params):
    """
    Function: check_param_ranges

    Static checks of Spec Rev. 1.2 Table 8 / vPlan TP21 on the exported values.
    Raises `ValueError` on violation.
    """
    for idx in (1, 2, 3):
        w = np.asarray(params[f"w{idx}"])
        b = np.asarray(params[f"b{idx}"])
        if w.shape != (C_OUT[idx - 1], C_IN[idx - 1], KERNEL):
            raise ValueError(f"W_CONV{idx} shape {w.shape}")
        if w.min() < -127 or w.max() > 127:
            raise ValueError(f"W_CONV{idx} outside [-127, 127]")
        if b.min() < ACC_MIN_21B or b.max() > ACC_MAX_21B:
            raise ValueError(f"B_CONV{idx} outside 21 bits")
        if not 0 <= int(params[f"shift{idx}"]) <= 15:
            raise ValueError(f"SHIFT_CONV{idx} outside [0, 15]")
        x_min = -128 if idx == 1 else 0
        p1, p2 = w.astype(np.int64) * x_min, w.astype(np.int64) * 127
        lo = b + np.minimum(p1, p2).sum(axis=(1, 2))
        hi = b + np.maximum(p1, p2).sum(axis=(1, 2))
        if lo.min() < ACC_MIN_21B or hi.max() > ACC_MAX_21B:
            raise ValueError(f"Conv{idx} adversarial bound exceeds 21 bits")
    w_fc = np.asarray(params["w_fc"], dtype=np.int64)
    if w_fc.shape != (16,) or w_fc.min() < -127 or w_fc.max() > 127:
        raise ValueError("W_FC shape/range")
    b_fc = int(params["b_fc"])
    if b_fc + 109 * int(w_fc[w_fc < 0].sum()) < ACC_MIN_21B or b_fc + 109 * int(w_fc[w_fc > 0].sum()) > ACC_MAX_21B:
        raise ValueError("FC adversarial bound exceeds 21 bits")


# =============================================================================
# SystemVerilog header
# =============================================================================
def sv_lit(val, bits):
    """Signed SV literal, e.g. `8'sd12`, `-21'sd345`."""
    v = int(val)
    return f"{bits}'sd{v}" if v >= 0 else f"-{bits}'sd{abs(v)}"


def format_3d_sv_array(arr, bits=8):
    """Nested SV unpacked-array literal body for `[C_out, C_in, K]`."""
    cout_dim, cin_dim, _ = arr.shape
    lines = []
    for cout in range(cout_dim):
        cin_strs = []
        for cin in range(cin_dim):
            vals = ", ".join(sv_lit(v, bits) for v in arr[cout, cin, :])
            cin_strs.append(f"'{{{vals}}}")
        comma_out = "," if cout < cout_dim - 1 else ""
        lines.append(f"    '{{ {', '.join(cin_strs)} }}{comma_out}")
    return "\n".join(lines)


def write_svh_header(filepath, params, version_tag, scale_x=None, max_val_x=None, hw_logit_offset=None):
    """
    Function: write_svh_header

    Generates `afib_params.svh` (same layout as the original exporter) plus
    `AFIB_PARAM_HASH32` and, outside synthesis, `AFIB_VERSION_TAG` /
    `AFIB_PARAM_SHA256` for simulation-time consistency checks (vPlan TP23).
    """
    sha, h32 = params_hash(params)
    with open(filepath, "w") as f:
        f.write("// =============================================================================\n")
        f.write(f"// AFib_ASIC Hardwired Parameters - {version_tag}\n")
        f.write("// Target: TSMC 65nm LP | Folded MAC (8x8 -> 21-bit) | Symmetric INT8 PTQ\n")
        if scale_x is not None:
            f.write(f"// Input Quantization: x_int8 = clip(round(x_zscore / {scale_x:.8f}), -128, 127)\n")
        if max_val_x is not None and hw_logit_offset is not None:
            f.write(f"// Input Clip Range: +/-{max_val_x:.4f} | Clinical Logit Offset (tau): {hw_logit_offset:+.4f}\n")
        f.write("// Note: Half-LSB rounding (+2^(SHIFT-1)) & Bias Correction pre-absorbed in Biases\n")
        f.write(f"// Parameter SHA-256: {sha}\n")
        f.write("// GENERATED FILE - DO NOT EDIT (afib_golden.write_svh_header)\n")
        f.write("// =============================================================================\n\n")
        f.write("`ifndef AFIB_PARAMS_SVH\n")
        f.write("`define AFIB_PARAMS_SVH\n\n")

        f.write("// --- Parameter identity (compare with afib_dpi_param_hash32() at time 0) ---\n")
        f.write(f"localparam logic [31:0] AFIB_PARAM_HASH32 = 32'h{h32:08X};\n")
        f.write("`ifndef SYNTHESIS\n")
        f.write(f"localparam string AFIB_VERSION_TAG  = \"{version_tag}\";\n")
        f.write(f"localparam string AFIB_PARAM_SHA256 = \"{sha}\";\n")
        f.write("`endif\n\n")

        f.write("// --- Requantization Arithmetic Right Shifts (>>>) ---\n")
        for idx in (1, 2, 3):
            f.write(f"localparam int unsigned SHIFT_CONV{idx} = {int(params[f'shift{idx}'])};\n")
        f.write(f"localparam int unsigned SHIFT_GAP   = {SHIFT_GAP};\n\n")

        for idx in (1, 2, 3):
            w = np.asarray(params[f"w{idx}"])
            b = np.asarray(params[f"b{idx}"])
            co, ci, k = w.shape
            f.write(f"// --- Block {idx}: Folded Conv{idx} + BN{idx} ---\n")
            f.write(f"localparam logic signed [7:0] W_CONV{idx} [0:{co-1}][0:{ci-1}][0:{k-1}] = '{{\n")
            f.write(format_3d_sv_array(w, bits=8) + "\n};\n\n")
            b_vals = ", ".join(sv_lit(v, 21) for v in b)
            f.write(f"localparam logic signed [20:0] B_CONV{idx} [0:{co-1}] = '{{\n    {b_vals}\n}};\n\n")

        w_fc_vals = ", ".join(sv_lit(v, 8) for v in np.asarray(params["w_fc"]))
        f.write("// --- Final Classifier: Fused GAP (N=55, >>6) + FC + Clinical Threshold ---\n")
        f.write("localparam logic signed [7:0] W_FC [0:15] = '{\n")
        f.write(f"    {w_fc_vals}\n}};\n\n")
        f.write(f"localparam logic signed [20:0] B_FC = {sv_lit(params['b_fc'], 21)};\n\n")
        f.write("`endif // AFIB_PARAMS_SVH\n")
    return sha, h32


# =============================================================================
# C header (DPI-C reference model M2)
# =============================================================================
def _c_array(values):
    return ", ".join(str(int(v)) for v in values)


def write_c_header(filepath, params, version_tag):
    """
    Function: write_c_header

    Generates `afib_params.h` for `afib_ref_model.c` with the same values and
    hash as `afib_params.svh`.
    """
    sha, h32 = params_hash(params)
    with open(filepath, "w") as f:
        f.write("/* GENERATED FILE - DO NOT EDIT (afib_golden.write_c_header) */\n")
        f.write(f"/* {version_tag} | SHA-256 {sha} */\n")
        f.write("#ifndef AFIB_PARAMS_H\n#define AFIB_PARAMS_H\n\n#include <stdint.h>\n\n")
        f.write(f"#define AFIB_VERSION_TAG  \"{version_tag}\"\n")
        f.write(f"#define AFIB_PARAM_SHA256 \"{sha}\"\n")
        f.write(f"#define AFIB_PARAM_HASH32 0x{h32:08X}u\n\n")
        for idx in (1, 2, 3):
            f.write(f"#define AFIB_SHIFT_CONV{idx} {int(params[f'shift{idx}'])}\n")
        f.write(f"#define AFIB_SHIFT_GAP {SHIFT_GAP}\n\n")
        for idx in (1, 2, 3):
            w = np.asarray(params[f"w{idx}"])
            co, ci, k = w.shape
            body = ",\n    ".join(
                "{" + ", ".join("{" + _c_array(w[o, i, :]) + "}" for i in range(ci)) + "}" for o in range(co)
            )
            f.write(f"static const int8_t AFIB_W_CONV{idx}[{co}][{ci}][{k}] = {{\n    {body}\n}};\n")
            f.write(f"static const int32_t AFIB_B_CONV{idx}[{co}] = {{{_c_array(params[f'b{idx}'])}}};\n\n")
        f.write(f"static const int8_t AFIB_W_FC[16] = {{{_c_array(params['w_fc'])}}};\n")
        f.write(f"static const int32_t AFIB_B_FC = {int(params['b_fc'])};\n\n")
        f.write("#endif /* AFIB_PARAMS_H */\n")
    return sha, h32


# =============================================================================
# Test vectors
# =============================================================================
def _write_hex(path, header, values, digits, bits=None):
    mask = (1 << bits) - 1 if bits else (1 << (4 * digits)) - 1
    with open(path, "w") as f:
        f.write(f"// {header}\n")
        f.write("\n".join(f"{(int(v) & mask):0{digits}X}" for v in values) + "\n")


def select_windows(y, acc_fc, n_balanced=32, n_boundary=16):
    """
    Function: select_windows

    Selects exported windows: the first `n_balanced/2` of each class (same rule
    as the original exporter) plus the `n_boundary` windows with the smallest
    |logit| not yet selected (vPlan TP17, decision-boundary mining).

    Returns:
        list[tuple[int, str]]: `(test_index, tag)` with tag `"balanced"` or `"boundary"`.
    """
    y = np.asarray(y).astype(int).reshape(-1)
    acc_fc = np.asarray(acc_fc).reshape(-1)
    pos = np.where(y == 1)[0][: n_balanced // 2]
    neg = np.where(y == 0)[0][: n_balanced // 2]
    chosen = [(int(i), "balanced") for i in np.concatenate([pos, neg])]
    taken = {i for i, _ in chosen}
    # Interleave the closest windows on each side of the threshold (logit < 0 and logit >= 0),
    # so both decisions are exercised near the boundary even if one side is sparse.
    order = np.argsort(np.abs(acc_fc), kind="stable")
    sides = [[int(i) for i in order if acc_fc[i] < 0 and int(i) not in taken],
             [int(i) for i in order if acc_fc[i] >= 0 and int(i) not in taken]]
    target = len(chosen) + n_boundary
    while len(chosen) < target and (sides[0] or sides[1]):
        for side in (1, 0):
            if sides[side] and len(chosen) < target:
                chosen.append((sides[side].pop(0), "boundary"))
    return chosen


def write_test_vectors(tb_dir, x_q, y, selection, params, version_tag, scale_x=None):
    """
    Function: write_test_vectors

    Writes, for every selected window, a directory `win_NNN/` with CP0..CP9
    files plus `meta.json`, and at top level `manifest.json`, `windows.list`
    and the legacy combined files (`stimulus_ecg_int8.hex`,
    `expected_outputs.hex`) for backward compatibility.

    Parameters:
        tb_dir (str): Output directory.
        x_q (np.ndarray): Quantized INT8 windows `[N, 1500]` (full test set).
        y (np.ndarray): Labels `[N]`.
        selection (list[tuple[int, str]]): Output of `select_windows`.
        params (dict): Hardwired parameters.
        version_tag (str): Experiment tag.
        scale_x (float, optional): Input scale (recorded in the manifest).

    Returns:
        dict: The manifest written to disk.
    """
    os.makedirs(tb_dir, exist_ok=True)
    sha, h32 = params_hash(params)
    idx = np.array([i for i, _ in selection], dtype=np.int64)
    y = np.asarray(y).astype(int).reshape(-1)
    cps = bit_true_forward(np.asarray(x_q)[idx], params, keep_checkpoints=True)

    windows = []
    stim_path = os.path.join(tb_dir, "stimulus_ecg_int8.hex")
    exp_path = os.path.join(tb_dir, "expected_outputs.hex")
    with open(stim_path, "w") as fs, open(exp_path, "w") as fe:
        fe.write("// Format: [1-bit pred_out] // Golden_Label | Signed_21b_Acc_FC\n")
        for k, (test_idx, tag) in enumerate(selection):
            name = f"win_{k:03d}"
            wdir = os.path.join(tb_dir, name)
            os.makedirs(wdir, exist_ok=True)
            xw = np.asarray(x_q)[test_idx]
            logit = int(cps["acc_fc"][k])
            pred = int(cps["pred"][k])
            label = int(y[test_idx])

            _write_hex(os.path.join(wdir, "in.hex"), "CP-in: INT8 input samples, 1500 lines", xw, 2)
            for li, (cp_c, cp_p) in enumerate(((1, 2), (3, 4), (5, 6))):
                conv = cps[f"conv{li+1}"][k]                  # [C, consumed]
                pool = cps[f"pool{li+1}"][k]                  # [C, L]
                _write_hex(os.path.join(wdir, f"cp{cp_c}_conv{li+1}.hex"),
                           f"CP{cp_c}: Conv{li+1} activations UINT7, position-major [pos][ch], "
                           f"{conv.shape[1]}x{conv.shape[0]}", conv.T.reshape(-1), 2)
                _write_hex(os.path.join(wdir, f"cp{cp_p}_pool{li+1}.hex"),
                           f"CP{cp_p}: Pool{li+1} outputs UINT7, position-major [pos][ch], "
                           f"{pool.shape[1]}x{pool.shape[0]}", pool.T.reshape(-1), 2)
            _write_hex(os.path.join(wdir, "cp7_gap_sum.hex"), "CP7: GAP sums UINT13, 16 channels",
                       cps["gap_sum"][k], 4)
            _write_hex(os.path.join(wdir, "cp7_gap_int8.hex"), "CP7: GAP operands (sum >> 6), 16 channels",
                       cps["gap_int8"][k], 2)
            _write_hex(os.path.join(wdir, "cp8_logit.hex"), "CP8: FC accumulator INT21 two's complement",
                       [logit], 6, bits=21)
            _write_hex(os.path.join(wdir, "cp9_pred.hex"), "CP9: pred_out", [pred], 1)
            meta = {"window": name, "test_index": test_idx, "tag": tag, "label": label,
                    "pred": pred, "logit": logit, "param_hash32": f"{h32:08X}", "version_tag": version_tag}
            with open(os.path.join(wdir, "meta.json"), "w") as fm:
                json.dump(meta, fm, indent=2)
            windows.append(meta)

            fs.write(f"// Window {k:02d} (Test_Idx={test_idx}, True_Label={label}, Expected_Pred={pred}, Tag={tag})\n")
            fs.write("\n".join(f"{(int(v) & 0xFF):02X}" for v in xw) + "\n")
            fe.write(f"{pred:01X} // True={label} | Acc_FC={logit:+d}\n")

    with open(os.path.join(tb_dir, "windows.list"), "w") as fl:
        fl.write("\n".join(w["window"] for w in windows) + "\n")

    manifest = {
        "format_version": VECTOR_FORMAT_VERSION,
        "version_tag": version_tag,
        "param_sha256": sha,
        "param_hash32": f"{h32:08X}",
        "scale_x": scale_x,
        "shifts": canonical_params(params)["shift"],
        "consumed_conv_positions": list(CONSUMED_CONV),
        "pool_lengths": list(POOL_LEN),
        "order": "position-major, channel-minor",
        "files": ["in.hex", "cp1_conv1.hex", "cp2_pool1.hex", "cp3_conv2.hex", "cp4_pool2.hex",
                  "cp5_conv3.hex", "cp6_pool3.hex", "cp7_gap_sum.hex", "cp7_gap_int8.hex",
                  "cp8_logit.hex", "cp9_pred.hex", "meta.json"],
        "num_windows": len(windows),
        "num_boundary": sum(1 for w in windows if w["tag"] == "boundary"),
        "windows": windows,
    }
    with open(os.path.join(tb_dir, "manifest.json"), "w") as fm:
        json.dump(manifest, fm, indent=2)
    return manifest
