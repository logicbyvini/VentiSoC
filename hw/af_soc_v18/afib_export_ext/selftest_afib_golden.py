"""
File: selftest_afib_golden.py

Title: Cross-Model Self-Test of the Verification Artifacts

Topic: Runs without PyTorch. For random parameter sets that satisfy the 21-bit
    adversarial bound, checks that four independent implementations agree
    bit-exactly on every checkpoint, and that the files on disk match them:
        1. afib_golden.bit_true_forward      (vectorized NumPy, used by the exporter)
        2. sched_model.golden                (per-window NumPy port of simulate_asic_bit_true)
        3. sched_model.Rtl                   (cycle-accurate model of Spec Rev. 1.2)
        4. afib_ref_model.c                  (DPI-C reference model, via ctypes)
    plus: parameter hash identical in .svh, .h, manifest and the compiled library.

Usage:
    python3 selftest_afib_golden.py [--sets 4] [--windows 24]
"""
import argparse
import ctypes
import json
import os
import re
import subprocess
import sys
import tempfile

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import afib_golden as ag          # noqa: E402
import sched_model as sm          # noqa: E402


def to_export_params(P):
    p = {}
    for l in range(3):
        p[f"w{l+1}"] = np.asarray(P["w"][l], dtype=np.int8)
        p[f"b{l+1}"] = np.asarray(P["b"][l], dtype=np.int32)
        p[f"shift{l+1}"] = int(P["s"][l])
    p["w_fc"] = np.asarray(P["wfc"], dtype=np.int8)
    p["b_fc"] = int(P["bfc"])
    return p


def build_c_model(workdir):
    lib = os.path.join(workdir, "libafib_ref.so")
    subprocess.run(["gcc", "-O2", "-std=c99", "-Wall", "-Wextra", "-Werror", "-fPIC", "-shared",
                    f"-I{workdir}", os.path.join(HERE, "afib_ref_model.c"), "-o", lib], check=True)
    c = ctypes.CDLL(lib)
    c.afib_dpi_run_window.argtypes = [ctypes.c_char_p]
    for fn in ("afib_dpi_conv", "afib_dpi_pool"):
        getattr(c, fn).argtypes = [ctypes.c_int] * 3
    return c


def c_checkpoints(c, xw):
    buf = (np.asarray(xw, dtype=np.int64) & 0xFF).astype(np.uint8).tobytes()
    pred = c.afib_dpi_run_window(buf)
    assert pred in (0, 1), f"C model error {pred}"
    out = {"pred": pred, "acc_fc": c.afib_dpi_logit(),
           "gap_sum": np.array([c.afib_dpi_gap_sum(j) for j in range(16)])}
    for l in range(3):
        nch, nconv, npool = c.afib_dpi_num_ch(l), c.afib_dpi_conv_len(l), c.afib_dpi_pool_len(l)
        out[f"conv{l+1}"] = np.array([[c.afib_dpi_conv(l, ch, p) for p in range(nconv)] for ch in range(nch)])
        out[f"pool{l+1}"] = np.array([[c.afib_dpi_pool(l, ch, p) for p in range(npool)] for ch in range(nch)])
    return out


def read_hex(path, bits=None):
    vals = []
    with open(path) as f:
        for line in f:
            line = line.split("//")[0].strip()
            if line:
                v = int(line, 16)
                if bits and v >= 1 << (bits - 1):
                    v -= 1 << bits
                vals.append(v)
    return np.array(vals)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--sets", type=int, default=4)
    ap.add_argument("--windows", type=int, default=24, help="random windows per set (plus directed ones)")
    args = ap.parse_args()

    rng = np.random.default_rng(1234)
    n_checked = 0
    for s in range(args.sets):
        params = to_export_params(sm.rand_params(rng))
        ag.check_param_ranges(params)
        P_sm = {"w": [params[f"w{l+1}"].astype(np.int64) for l in range(3)],
                "b": [params[f"b{l+1}"].astype(np.int64) for l in range(3)],
                "s": [params[f"shift{l+1}"] for l in range(3)],
                "wfc": params["w_fc"].astype(np.int64), "bfc": params["b_fc"]}

        with tempfile.TemporaryDirectory() as tmp:
            tag = f"selftest_set{s}"
            sha_sv, h_sv = ag.write_svh_header(os.path.join(tmp, "afib_params.svh"), params, tag, 0.0123, 3.21, 0.2697)
            sha_c, h_c = ag.write_c_header(os.path.join(tmp, "afib_params.h"), params, tag)
            assert (sha_sv, h_sv) == (sha_c, h_c)
            svh = open(os.path.join(tmp, "afib_params.svh")).read()
            m = re.search(r"AFIB_PARAM_HASH32 = 32'h([0-9A-F]{8});", svh)
            assert m and int(m.group(1), 16) == h_sv
            c = build_c_model(tmp)
            assert (c.afib_dpi_param_hash32() & 0xFFFFFFFF) == h_sv, "hash mismatch .svh vs compiled C"

            # stimulus set: directed + random
            X = [x for _, x in sm.stimuli(rng)]
            X += [rng.integers(-128, 128, size=1500) for _ in range(args.windows)]
            X = np.array(X, dtype=np.int64)
            y = rng.integers(0, 2, size=len(X))

            vec = ag.bit_true_forward(X, params, keep_checkpoints=True)
            for k in range(len(X)):
                pred_g, acc_g, cps_g, gsum_g = sm.golden(X[k], P_sm)
                r, pred_r, acc_r, _, _ = sm.run_window(X[k], P_sm)
                cc = c_checkpoints(c, X[k])
                assert vec["acc_fc"][k] == acc_g == acc_r == cc["acc_fc"], f"logit set {s} win {k}"
                assert vec["pred"][k] == pred_g == pred_r == cc["pred"]
                assert np.array_equal(vec["gap_sum"][k], gsum_g) and np.array_equal(gsum_g, cc["gap_sum"])
                for l in range(3):
                    conv_v = vec[f"conv{l+1}"][k]
                    assert np.array_equal(conv_v, cps_g[f"conv{l+1}"][:, : conv_v.shape[1]])
                    assert np.array_equal(conv_v, np.array(r.log[f"conv{l+1}"]))
                    assert np.array_equal(conv_v, cc[f"conv{l+1}"])
                    assert np.array_equal(vec[f"pool{l+1}"][k], cps_g[f"pool{l+1}"])
                    assert np.array_equal(vec[f"pool{l+1}"][k], cc[f"pool{l+1}"])
                n_checked += 1

            # files on disk vs C model
            sel = ag.select_windows(y, vec["acc_fc"], n_balanced=8, n_boundary=4)
            man = ag.write_test_vectors(os.path.join(tmp, "tb_vectors"), X, y, sel, params, tag, scale_x=0.0123)
            assert man["param_hash32"] == f"{h_sv:08X}"
            assert man["num_boundary"] == 4
            for meta in man["windows"]:
                wdir = os.path.join(tmp, "tb_vectors", meta["window"])
                xw = read_hex(os.path.join(wdir, "in.hex"), bits=8)
                assert np.array_equal(xw, X[meta["test_index"]])
                cc = c_checkpoints(c, xw)
                for l, (a, b) in enumerate(((1, 2), (3, 4), (5, 6))):
                    conv = read_hex(os.path.join(wdir, f"cp{a}_conv{l+1}.hex"))
                    pool = read_hex(os.path.join(wdir, f"cp{b}_pool{l+1}.hex"))
                    assert np.array_equal(conv, cc[f"conv{l+1}"].T.reshape(-1)), "position-major order"
                    assert np.array_equal(pool, cc[f"pool{l+1}"].T.reshape(-1))
                assert np.array_equal(read_hex(os.path.join(wdir, "cp7_gap_sum.hex")), cc["gap_sum"])
                assert read_hex(os.path.join(wdir, "cp8_logit.hex"), bits=21)[0] == cc["acc_fc"] == meta["logit"]
                assert read_hex(os.path.join(wdir, "cp9_pred.hex"))[0] == cc["pred"] == meta["pred"]
                with open(os.path.join(wdir, "meta.json")) as fm:
                    assert json.load(fm)["param_hash32"] == f"{h_sv:08X}"
            boundary = [abs(w["logit"]) for w in man["windows"] if w["tag"] == "boundary"]
            print(f"set {s}: hash32={h_sv:08X} shifts={[params[f'shift{l+1}'] for l in range(3)]} "
                  f"windows={len(X)} | exported={man['num_windows']} boundary |logit|={boundary}")

    print(f"PASS: {n_checked} windows bit-exact across 4 models, files and hashes consistent")


if __name__ == "__main__":
    main()
