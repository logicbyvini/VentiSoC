#!/usr/bin/env python3
"""
File: gen_tb_vectors.py

Title: TB Artifact Generator (C header + M1 vector set) from afib_params.svh

Topic: AFIB_ASIC_VERIF_PLAN Rev. 2.0 - Sections 2.2 (reference models), TP23, App. A
    The PTQ exporter (`afib_export_ext/export_weights.py`) is the single source
    of truth for the parameters, but it needs PyTorch and the clinical dataset.
    This script lets the UVM environment be built anywhere from the *RTL* header
    alone, without weakening the single-source rule:

    1. Parse `afib_params.svh` (shifts, weights, biases, hash).
    2. Re-compute the canonical SHA-256 with `afib_golden.params_hash` and abort
       unless it reproduces `AFIB_PARAM_HASH32` bit-exactly (TP23 at generation
       time: the parse is proven lossless, nothing is "edited by hand").
    3. Write `afib_params.h` for the DPI-C model M2 (`afib_golden.write_c_header`).
    4. Write an M1 vector set (`afib_golden.write_test_vectors`, same format as
       the exporter's `tb_vectors/`) with synthetic windows:
         zero      - TP02 (bias-only path)
         impulse   - TP08 (padding / flush)
         balanced  - synthetic ECG-like windows, both predictions (TP03, TP14)
         boundary  - smallest |logit| mined from random candidates (TP17)
         extreme   - FC accumulator driven into the top 5 % of its analytic
                     reachable range (TP07, cg_acc fc/ACC_TOP5). Mined with a
                     seeded coordinate search over a 27-sample periodic tile
                     (one Pool3 position = 27 input samples), so the window
                     follows the weights whenever the parameters change.
       Synthetic windows carry `label = -1`: they are *not* clinical data. The
       clinical test split (TP05) must come from the exporter (+AFIB_VEC_DIR).

Usage:
    python3 gen_tb_vectors.py --svh rtl/afib_params.svh \
        --golden afib_export_ext --out build/gen [--seed 1]
"""
import argparse
import os
import re
import sys

import numpy as np


def parse_svh(path):
    """Returns (params, hash32, version_tag) parsed from afib_params.svh."""
    txt = open(path).read()
    txt_nc = re.sub(r"//[^\n]*", "", txt)

    def lit_list(body):
        vals = []
        for m in re.finditer(r"(-?)\s*\d+'s?[dD]\s*(\d+)", body):
            v = int(m.group(2))
            vals.append(-v if m.group(1) == "-" else v)
        return vals

    def array(name):
        m = re.search(rf"\b{name}\b[^=]*=\s*'\{{(.*?)\}};", txt_nc, re.S)
        if not m:
            raise ValueError(f"{name} not found in {path}")
        return lit_list(m.group(1))

    def scalar_int(name):
        m = re.search(rf"\b{name}\s*=\s*(\d+)\s*;", txt_nc)
        if not m:
            raise ValueError(f"{name} not found in {path}")
        return int(m.group(1))

    shapes = {1: (4, 1, 5), 2: (8, 4, 5), 3: (16, 8, 5)}
    params = {}
    for idx, shp in shapes.items():
        params[f"w{idx}"] = np.array(array(f"W_CONV{idx}"), dtype=np.int64).reshape(shp)
        params[f"b{idx}"] = np.array(array(f"B_CONV{idx}"), dtype=np.int64)
        params[f"shift{idx}"] = scalar_int(f"SHIFT_CONV{idx}")
    params["w_fc"] = np.array(array("W_FC"), dtype=np.int64)
    m = re.search(r"\bB_FC\s*=\s*([^;]+);", txt_nc)
    params["b_fc"] = lit_list(m.group(1))[0]
    if scalar_int("SHIFT_GAP") != 6:
        raise ValueError("SHIFT_GAP != 6 is not supported by afib_golden")
    h = re.search(r"AFIB_PARAM_HASH32\s*=\s*32'h([0-9A-Fa-f_]+)", txt_nc)
    hash32 = int(h.group(1).replace("_", ""), 16)
    t = re.search(r'AFIB_VERSION_TAG\s*=\s*"([^"]*)"', txt_nc)
    tag = t.group(1) if t else "unknown"
    return params, hash32, tag


def ecg_like(rng, regular, n=1500, fs=60):
    """Very coarse synthetic ECG at 60 Hz: regular sinus or irregular RR, INT8."""
    x = np.zeros(n)
    t = 0.0
    while t < n:
        rr = rng.uniform(0.75, 0.95) * fs if regular else rng.uniform(0.35, 1.4) * fs
        c = int(t)
        idx = np.arange(n)
        x += rng.uniform(80, 120) * np.exp(-0.5 * ((idx - c) / 1.2) ** 2)          # QRS
        x -= rng.uniform(10, 25) * np.exp(-0.5 * ((idx - c - 2) / 1.0) ** 2)       # S
        x += rng.uniform(15, 30) * np.exp(-0.5 * ((idx - c - 0.3 * fs) / 4.0) ** 2)  # T
        if regular:
            x += rng.uniform(8, 15) * np.exp(-0.5 * ((idx - c + 0.15 * fs) / 2.0) ** 2)  # P
        t += rr
    if not regular:
        x += 8 * np.sin(2 * np.pi * rng.uniform(5, 8) * np.arange(n) / fs + rng.uniform(0, 6.28))
    x += rng.normal(0, 4, n)
    x -= x.mean()
    return np.clip(np.round(x), -128, 127).astype(np.int64)


def fc_bin_edges(params):
    """Analytic reachable FC accumulator range and its 5 % bin edges, identical to
    afib_cov::compute_reachable / acc_bin (GAP input in [0, 109])."""
    w = np.asarray(params["w_fc"], dtype=np.int64)
    lo = int(params["b_fc"]) + 109 * int(w[w < 0].sum())
    hi = int(params["b_fc"]) + 109 * int(w[w > 0].sum())
    span = hi - lo
    return lo, hi, lo + span // 20, hi - span // 20


def mine_fc_extreme(ag, params, rng, sign, target, period=27, restarts=3, sweeps=8):
    """Coordinate search on a periodic INT8 tile maximising sign * acc_fc.
    Stops as soon as sign * acc_fc reaches sign * target. Returns (window, acc_fc)."""
    vals = np.arange(-128, 128, dtype=np.int64)
    reps = 1500 // period + 1

    def f(tiles):
        return sign * ag.bit_true_forward(np.tile(tiles, (1, reps))[:, :1500], params)["acc_fc"]

    best_x, best_v = None, None
    for _ in range(restarts):
        tile = rng.integers(-128, 128, period)
        v = f(tile[None])[0]
        for _ in range(sweeps):
            improved = False
            for i in rng.permutation(period):
                cand = np.repeat(tile[None], 256, 0)
                cand[:, i] = vals
                r = f(cand)
                j = int(np.argmax(r))
                if r[j] > v:
                    v, tile[i], improved = r[j], vals[j], True
                if v >= sign * target:
                    break
            if not improved or v >= sign * target:
                break
        if best_v is None or v > best_v:
            best_v, best_x = v, np.tile(tile, reps)[:1500].copy()
        if best_v >= sign * target:
            break
    return best_x, int(sign * best_v)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--svh", required=True)
    ap.add_argument("--golden", required=True, help="directory of afib_golden.py")
    ap.add_argument("--out", required=True)
    ap.add_argument("--seed", type=int, default=1)
    ap.add_argument("--num-balanced", type=int, default=8)
    ap.add_argument("--num-boundary", type=int, default=8)
    ap.add_argument("--num-candidates", type=int, default=4000)
    ap.add_argument("--no-extreme", action="store_true", help="skip the cg_acc FC extreme window (faster)")
    a = ap.parse_args()

    sys.path.insert(0, os.path.abspath(a.golden))
    import afib_golden as ag  # noqa: E402

    params, hash32, tag = parse_svh(a.svh)
    _, h32 = ag.params_hash(params)
    if h32 != hash32:
        sys.exit(f"[gen_tb_vectors] FATAL: parsed parameters hash to {h32:08X}, "
                 f"svh declares {hash32:08X} (TP23). Re-run the exporter.")
    ag.check_param_ranges(params)
    os.makedirs(a.out, exist_ok=True)
    ag.write_c_header(os.path.join(a.out, "afib_params.h"), params, tag)

    rng = np.random.default_rng(a.seed)
    fixed = []
    fixed.append(("zero", np.zeros(1500, dtype=np.int64)))
    imp = np.zeros(1500, dtype=np.int64)
    imp[[0, 1, 1498, 1499]] = [127, -128, 127, -128]
    fixed.append(("impulse", imp))
    imp2 = np.zeros(1500, dtype=np.int64)
    imp2[[0, 1, 1498, 1499]] = 127
    fixed.append(("impulse", imp2))

    # Candidate pool: ECG-like (both rhythms) and scaled noise, for class balance and boundary mining.
    cand = []
    for i in range(a.num_candidates):
        kind = i % 3
        if kind == 0:
            x = ecg_like(rng, True)
        elif kind == 1:
            x = ecg_like(rng, False)
        else:
            x = np.clip(np.round(rng.normal(0, rng.uniform(5, 60), 1500)), -128, 127).astype(np.int64)
        cand.append(x)
    cand = np.stack(cand)
    acc = ag.bit_true_forward(cand, params)["acc_fc"]
    pred = (acc >= 0).astype(int)

    chosen = []
    for p in (1, 0):
        pool = [i for i in range(len(cand)) if pred[i] == p and i % 3 != 2]
        if not pool:
            pool = [i for i in range(len(cand)) if pred[i] == p]
        if not pool:
            print(f"[gen_tb_vectors] WARNING: no candidate with pred={p}")
        chosen += [(i, "balanced") for i in pool[: a.num_balanced // 2]]
    taken = {i for i, _ in chosen}
    order = np.argsort(np.abs(acc), kind="stable")
    sides = [[int(i) for i in order if acc[i] < 0 and int(i) not in taken],
             [int(i) for i in order if acc[i] >= 0 and int(i) not in taken]]
    nb = 0
    while nb < a.num_boundary and (sides[0] or sides[1]):
        for s in (1, 0):
            if sides[s] and nb < a.num_boundary:
                chosen.append((sides[s].pop(0), "boundary"))
                nb += 1

    # Accumulator-extreme windows (separate RNG stream: the windows above do not change).
    extreme = []
    if not a.no_extreme:
        _, _, _, top5 = fc_bin_edges(params)
        x_ext, acc_ext = mine_fc_extreme(ag, params, np.random.default_rng(a.seed + 1000), +1, top5)
        if acc_ext >= top5:
            extreme.append(x_ext)
        print(f"[gen_tb_vectors] FC extreme: acc_fc={acc_ext:+d}, top-5% edge {top5:+d}"
              f" -> {'written' if acc_ext >= top5 else 'NOT reached, window skipped'}")

    x_all = np.concatenate([np.stack([x for _, x in fixed]), cand[[i for i, _ in chosen]]]
                           + ([np.stack(extreme)] if extreme else []))
    sel = [(k, t) for k, (t, _) in enumerate(fixed)]
    sel += [(len(fixed) + k, t) for k, (_, t) in enumerate(chosen)]
    sel += [(len(fixed) + len(chosen) + k, "extreme") for k in range(len(extreme))]
    y = -np.ones(len(x_all), dtype=int)
    vec_dir = os.path.join(a.out, "tb_vectors")
    man = ag.write_test_vectors(vec_dir, x_all, y, sel, params, tag + "+synthetic")
    print(f"[gen_tb_vectors] hash32={h32:08X} ok | {man['num_windows']} windows -> {vec_dir}")
    for w in man["windows"]:
        print(f"    {w['window']}  tag={w['tag']:<9} pred={w['pred']} logit={w['logit']:+d}")


if __name__ == "__main__":
    main()
