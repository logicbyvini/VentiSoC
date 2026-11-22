#!/usr/bin/env python3
"""Pendencia 3, item 2: res.status (scipy.optimize.milp/HiGHS) de cada cone fechado por LP.
Uso: python3 -B lp_status.py <dir do frontend/af_soc_v18 da copia> <acc_reach.json> <saida.json>
status: 0 = otimo, 1 = limite de iteracao/tempo, 2 = infactivel, 3 = ilimitado, 4 = outro."""
import json, os, sys
D, REACH, OUT = sys.argv[1:4]
sys.path.insert(0, os.path.join(D, "tb", "scripts"))
import prove_acc_reach as pr
P, h32, _ = pr.g.parse_svh(os.path.join(D, "rtl", "afib_params.svh")); pr.P = P
low, top = pr.edges(1)
rep = json.load(open(REACH)); out = []
for nm, b in rep["bins"].items():
    for r in b["results"]:
        if r["method"] != "LP":
            continue
        cn = pr.Cone(); best, bnd, st = cn.solve(cn.acc(2, r["ch"], r["pos"]), r["sense"], lp=True)
        e = top if r["sense"] == "max" else low
        ok = st == 0 and ((bnd < e) if r["sense"] == "max" else (bnd > e))
        out.append(dict(bin=nm, sense=r["sense"], ch=r["ch"], pos=r["pos"], status=int(st), bound=float(bnd),
                        bound_json=r["bound"], edge=int(e), sound_and_closes=bool(ok)))
        print(out[-1], flush=True)
print(f"hash {h32:08X}: {len(out)} cones LP, status otimo em {sum(o['status']==0 for o in out)}, "
      f"fecham com status otimo {sum(o['sound_and_closes'] for o in out)}")
json.dump(dict(param_hash32=f"{h32:08X}", results=out), open(OUT, "w"), indent=1)
