#!/usr/bin/env python3
"""Recupera as testemunhas (WITNESS) do prove-acc v18 e confere no modelo bit-true (afib_golden).
Uso: python3 -B witness_check.py <dir hw/af_soc_v18 da copia> <acc_reach.json> <saida.json>"""
import json, os, sys
import numpy as np
HW, REACH, OUT = sys.argv[1:4]
sys.path.insert(0, os.path.join(HW, "tb", "scripts")); sys.path.insert(0, os.path.join(HW, "afib_export_ext"))
import prove_acc_reach as pr
import afib_golden as gold
P, h32, _ = pr.g.parse_svh(os.path.join(HW, "rtl", "afib_params.svh")); pr.P = P
low, top = pr.edges(1)
rep = json.load(open(REACH))
res = []
for nm, b in rep["bins"].items():
    for r in b["results"]:
        if r["method"] != "WITNESS":
            continue
        cn = pr.Cone(); obj = cn.acc(2, r["ch"], r["pos"])
        st, x = pr.infeasible_beyond(cn, obj, r["sense"], top if r["sense"] == "max" else low, tl=600)
        if st != "WITNESS":
            res.append(dict(r, recheck=st)); print(nm, r["ch"], r["pos"], st, flush=True); continue
        out = gold.bit_true_forward(x[None, :], P, keep_checkpoints=True)
        pool1 = out["pool1"].astype(np.int64)                     # [1, 4, 500]
        acc2 = gold._conv1d_pad2(pool1, np.asarray(P["w2"])) + np.asarray(P["b2"]).reshape(1, -1, 1)
        v = int(acc2[0, r["ch"], r["pos"]])
        hit = v >= top if r["sense"] == "max" else v <= low
        lay_min, lay_max = int(acc2.min()), int(acc2.max())
        res.append(dict(bin=nm, ch=r["ch"], pos=r["pos"], acc2_bit_true=v, edge=top if r["sense"] == "max" else low, reaches_bin=bool(hit),
                        acc2_window_min=lay_min, acc2_window_max=lay_max, x=x.tolist()))
        print(nm, "ch", r["ch"], "pos", r["pos"], "acc2 bit-true", v, "edge", res[-1]["edge"], "HIT" if hit else "MISS", flush=True)
json.dump(dict(param_hash32=f"{h32:08X}", low_edge=int(low), top_edge=int(top), results=res), open(OUT, "w"), indent=1)
