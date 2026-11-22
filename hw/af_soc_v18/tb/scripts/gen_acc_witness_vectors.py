#!/usr/bin/env python3
"""
File: gen_acc_witness_vectors.py

Title: M1 vector set of the cg_acc conv2 witnesses (directed test afib_acc_witness)

Topic: prove_acc_reach.py found, for AFIB_PARAM_HASH32 = 4EBF3FF6, INT8 windows whose Conv2
    accumulator reaches the 5 % bins ACC_TOP5 / ACC_LOW5 (doc/ml_spec/evidencias/prove_acc/
    v18_4EBF3FF6_witness.json, field "x"). This script re-checks every window on the bit-true model
    (afib_golden) and writes them, tag "acc_witness", as a SEPARATE M1 vector set (never into
    src/tb_vectors or build/gen/tb_vectors: afib_golden_ecg and param_consistency take every window of
    their VEC_DIR). The set is run only by the directed test afib_acc_witness, outside the regression.

Usage:
    python3 tb/scripts/gen_acc_witness_vectors.py --svh rtl/afib_params.svh --golden afib_export_ext \\
        --witness ../../doc/ml_spec/evidencias/prove_acc/v18_4EBF3FF6_witness.json --out build/acc_witness_vectors
Exit 1 if the hash differs, a window does not reach its bin, or the count is not N_EXPECTED.
"""
import argparse, json, os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_tb_vectors as g

N_EXPECTED = 9          # 5 conv2/ACC_TOP5 + 4 conv2/ACC_LOW5 witnesses of the v18 run


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--svh", required=True); ap.add_argument("--witness", required=True)
    ap.add_argument("--out", required=True)
    ap.add_argument("--golden", default="afib_export_ext", help="directory of afib_golden.py")
    a = ap.parse_args()
    P, h32, tag = g.parse_svh(a.svh)
    sys.path.insert(0, os.path.abspath(a.golden))
    import afib_golden as gold  # noqa: E402
    w = json.load(open(a.witness))
    if w["param_hash32"] != f"{h32:08X}":
        sys.exit(f"witness file is for {w['param_hash32']}, svh is {h32:08X}")
    rs = w["results"]
    if len(rs) != N_EXPECTED:
        sys.exit(f"{len(rs)} witnesses, expected {N_EXPECTED}")
    x = np.array([r["x"] for r in rs], dtype=np.int64)
    cps = gold.bit_true_forward(x, P, keep_checkpoints=True)
    acc2 = gold._conv1d_pad2(cps["pool1"].astype(np.int64), np.asarray(P["w2"])) + \
        np.asarray(P["b2"]).reshape(1, -1, 1)
    for k, r in enumerate(rs):
        v = int(acc2[k, r["ch"], r["pos"]])
        ok = v >= w["top_edge"] if r["bin"].endswith("TOP5") else v <= w["low_edge"]
        print(f"  win_{k:03d}  {r['bin']:15s} ch {r['ch']} pos {r['pos']:3d}  acc2 {v:+d}  "
              f"edge {w['top_edge'] if r['bin'].endswith('TOP5') else w['low_edge']:+d}  {'OK' if ok else 'MISS'}")
        if not ok or v != r["acc2_bit_true"]:
            sys.exit(f"win_{k:03d}: acc2 {v} does not reach {r['bin']} (json {r['acc2_bit_true']})")
    if os.path.abspath(a.out).rstrip("/").endswith("tb_vectors"):
        sys.exit("refusing to write into a tb_vectors directory: the witness set must stay separate")
    man = gold.write_test_vectors(a.out, x, -np.ones(len(x), dtype=int), [(k, "acc_witness") for k in range(len(x))],
                                  P, tag + "+acc_witness")
    print(f"[gen_acc_witness_vectors] hash32={h32:08X} | {man['num_windows']} windows -> {a.out}")


if __name__ == "__main__":
    main()
