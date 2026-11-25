#!/usr/bin/env python3
"""
File: prove_acc_reach.py

Title: Reachability proofs for the cg_acc 5 % bins (vPlan Rev. 2.0 Section 7 / 8 waivers)

Topic: afib_cov bins the final 21-bit accumulator of every Conv output / the FC
    logit against the *analytic* interval bound of compute_reachable()
    (every operand independently at its extreme). Through the pins the operands
    of Conv2 / Conv3 / FC are coupled (shared upstream input, ReLU, MaxPool), so
    some 5 % bins may be structurally unreachable. vPlan 7: "bins that remain
    unreachable are excluded with a written justification"; this script is the
    evidence (static computation, vPlan 8 waiver policy).

    Method: exact mixed-integer model of the integer datapath cone of influence
    of one output (INT8 inputs, bias, floor >> as 2^s*a <= acc <= 2^s*a+2^s-1,
    clamp [0,127] and MaxPool(3) with tight big-M binaries, zero padding /
    flush as constants). A bin is PROVEN unreachable when, for every output
    channel whose interval bound crosses the bin edge and for every distinct
    cone shape (left edge, interior, right edge / flush positions), either the
    LP relaxation bound (sound: relaxation of an exact model) or a feasibility
    MILP with the constraint acc >= edge (resp. <= edge) is infeasible.

    FC LOW5: whole-window MILP is intractable; decomposition (S_c <= 6985, so the
    127 clip never applies):
        FC >= b_fc + (1/64) * sum_q m_q - (63/64) * sum_{w_c > 0} w_c,
        m_q = min over one Pool3 position q of sum_c w_c * pool3_c[q].
    A per-position edge T with 55 * T > the required sum is proven by
    infeasibility of sum_c w_c pool3_c[q] <= T - 1 for every cone shape of q.

    Conv3 (tap decomposition, budgeted infeasibility) and FC LOW5 are attempted
    with --attempt-conv3 / --attempt-fc; on the 772D2AC1 parameters they did not
    close within the time limits (review-note waivers, see tb/cov/README.md).

Usage:
    python3 tb/scripts/prove_acc_reach.py --svh rtl/afib_params.svh --out build/acc_reach.json [--jobs 8]
        [--attempt-conv3] [--attempt-fc] [--time-limit 600] [--lp-time-limit 300]
        [--waivers tb/cov/afib_cov_waivers.el] [--require-proven conv2/ACC_TOP5,...]

Exit code (verdict also in the JSON: "verdict", "failures"):
    0  every attempted bin is proven, every waiver of class PROVEN in the waiver file was attempted
       and proven, and the waiver file belongs to this parameter export (hash). Exit 0 means "the
       PROVEN waivers are proven"; it says nothing about the review-note waivers, so it does NOT
       mean that the coverage number with waivers is valid.
    1  any of the rules below fails:
       (a) an attempted bin is NOT proven;
       (b) a PROVEN waiver (header table of --waivers, or --require-proven) was not attempted;
       (c) a "hash XXXXXXXX" of the waiver file differs from AFIB_PARAM_HASH32 of the svh;
       (d) an LP relaxation did not finish optimal (status 0): that cone is OPEN, never proven
           (an MILP cone is proven only with an explicit infeasible status, 2);
       the waiver file table and its exclusion bins must match in both directions.
Requires: numpy, scipy >= 1.9 (HiGHS).
"""
import argparse, json, os, re, sys, time
import multiprocessing as mp
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gen_tb_vectors as g
P = None
LP_TL = 300.0      # time limit of every LP relaxation (--lp-time-limit; tiny values are the negative test of rule d)

import time, numpy as np
from scipy.optimize import milp, LinearConstraint, Bounds
from scipy.sparse import coo_matrix
CONVN=[1500,500,166]; POOLN=[500,166,55]
class Cone:
    def __init__(s): s.lb=[]; s.ub=[]; s.it=[]; s.rows=[]; s.cache={}
    def var(s,lb,ub,integer): s.lb.append(lb); s.ub.append(ub); s.it.append(1 if integer else 0); return len(s.lb)-1
    def cons(s,coef,lo,hi): s.rows.append((coef,lo,hi))
    def ival(s,e):
        d,c=e; lo=c; hi=c
        for v,w in d.items(): lo+=min(w*s.lb[v],w*s.ub[v]); hi+=max(w*s.lb[v],w*s.ub[v])
        return lo,hi
    def x(s,i):
        if i<0 or i>=1500: return ({},0)
        k=('x',i)
        if k not in s.cache: s.cache[k]=({s.var(-128,127,True):1},0)
        return s.cache[k]
    def acc(s,l,ch,p):
        w=P[f'w{l}']; d={}; c=int(P[f'b{l}'][ch])
        for ic in range(w.shape[1]):
            for kk in range(5):
                src = s.x(p-2+kk) if l==1 else s.pool(l-1,ic,p-2+kk)
                for v,cw in src[0].items(): d[v]=d.get(v,0)+int(w[ch,ic,kk])*cw
                c+=int(w[ch,ic,kk])*src[1]
        return (d,c)
    def act(s,l,ch,p):
        if p<0 or p>=CONVN[l-1]: return ({},0)
        k=('r',l,ch,p)
        if k in s.cache: return s.cache[k]
        e=s.acc(l,ch,p); lo,hi=s.ival(e); sh=P[f'shift{l}']; d,c=e
        alo,ahi=int(lo)>>sh, int(hi)>>sh
        a=s.var(alo,ahi,True)
        row=dict(d); row[a]=row.get(a,0)-(1<<sh); s.cons(row,-c,(1<<sh)-1-c)
        if alo>=0: u=({a:1},0); ulo,uhi=alo,ahi
        elif ahi<=0: u=({},0); ulo,uhi=0,0
        else:
            uv=s.var(0,ahi,False); dv=s.var(0,1,True)
            s.cons({uv:1,a:-1},0,np.inf)
            s.cons({uv:1,a:-1,dv:-alo},-np.inf,-alo)
            s.cons({uv:1,dv:-ahi},-np.inf,0)
            u=({uv:1},0); ulo,uhi=0,ahi
        if uhi<=127: r=u
        else:
            rv=s.var(0,127,False); ev=s.var(0,1,True); ud,uc=u
            row={rv:1}; [row.__setitem__(v,row.get(v,0)-w) for v,w in ud.items()]; s.cons(row,-np.inf,uc)
            Mu=uhi-127
            row={rv:1,ev:-Mu}; [row.__setitem__(v,row.get(v,0)-w) for v,w in ud.items()]; s.cons(row,uc-Mu,np.inf)
            s.cons({rv:1,ev:127-ulo},127,np.inf)
            r=({rv:1},0)
        s.cache[k]=r; return r
    def pool(s,l,ch,q):
        if q<0 or q>=POOLN[l-1]: return ({},0)
        k=('p',l,ch,q)
        if k in s.cache: return s.cache[k]
        rs=[s.act(l,ch,3*q+j) for j in range(3)]
        los=[s.ival(r)[0] for r in rs]; his=[s.ival(r)[1] for r in rs]
        if max(his)<=0: s.cache[k]=({},0); return s.cache[k]
        mv=s.var(max(los),max(his),False); gs=[s.var(0,1,True) for _ in range(3)]
        s.cons({g:1 for g in gs},1,1)
        for r,g,lo_r in zip(rs,gs,los):
            d,c=r; row={mv:1}; [row.__setitem__(v,row.get(v,0)-w) for v,w in d.items()]; s.cons(row,c,np.inf)
            Mg=max(his)-lo_r
            row={mv:1,g:Mg}; [row.__setitem__(v,row.get(v,0)-w) for v,w in d.items()]; s.cons(row,-np.inf,c+Mg)
        s.cache[k]=({mv:1},0); return s.cache[k]
    def solve(s,obj,sense,lp=False,tl=300,stop=None):
        """Returns (best_feasible or None, sound_bound, status). bound is an upper (max) / lower (min) bound."""
        d,c=obj; n=len(s.lb); cv=np.zeros(n)
        sg=-1.0 if sense=='max' else 1.0
        for v,w in d.items(): cv[v]=sg*w
        r=[];cc=[];vv=[];lo=[];hi=[]
        for i,(dd,a,b) in enumerate(s.rows):
            for v,w in dd.items(): r.append(i); cc.append(v); vv.append(w)
            lo.append(a); hi.append(b)
        A=coo_matrix((vv,(r,cc)),shape=(len(s.rows),n)).tocsr()
        integ=np.zeros(n) if lp else np.array(s.it)
        opts={'time_limit':(LP_TL if lp else tl),'disp':False}
        t=time.time(); res=milp(cv,constraints=LinearConstraint(A,lo,hi),bounds=Bounds(s.lb,s.ub),integrality=integ,options=opts)
        best=None if res.x is None else sg*res.fun+c
        if lp: bound=best
        else:
            db=getattr(res,'mip_dual_bound',None); bound=None if db is None or not np.isfinite(db) else sg*db+c
        s.last_x=res.x; s.last_t=time.time()-t
        return best,bound,res.status
    def witness(s):
        xs=np.zeros(1500,dtype=np.int64)
        for k,(dd,_) in s.cache.items():
            if k[0]=='x': xs[k[1]]=int(round(s.last_x[list(dd)[0]]))
        return xs

def infeasible_beyond(cone, obj, sense, edge, tl=600):
    """Adds obj >= edge (max) / obj <= edge (min) and solves the feasibility MILP.
    Returns ('PROVEN', t) if HiGHS proves infeasibility, ('WITNESS', x) if feasible, ('OPEN', t) on timeout."""
    d,c=obj
    if sense=='max': cone.cons(dict(d), edge-c, np.inf)
    else:            cone.cons(dict(d), -np.inf, edge-c)
    zero=({},0)
    best,bnd,st=cone.solve(({next(iter(d)):0},0), 'max', lp=False, tl=tl)
    if st==2: return 'PROVEN', cone.last_t        # 2 = infeasible
    if cone.last_x is not None: return 'WITNESS', cone.witness()
    return 'OPEN', cone.last_t


def read_waivers(path):
    """Header table (// AFIB-COV-Wn  layer/ACC_BIN  class ...) and exclusion bins of a URG .el file.
    Returns (classes {bin: "PROVEN" | "REVIEW"}, excluded set, hashes set, problems list)."""
    txt = open(path).read(); classes, probs = {}, []
    for m in re.finditer(r"^//\s+(AFIB-COV-W\d+)\s+(\w+/ACC_\w+)\s+(.*)$", txt, re.M):
        cl = m.group(3)
        if re.search(r"unreachable - PROVEN", cl): classes[m.group(2)] = "PROVEN"
        elif re.search(r"review note - NOT proven", cl): classes[m.group(2)] = "REVIEW"
        else: probs.append(f"{m.group(1)} {m.group(2)}: no class in the header table")
    excl = set()
    for m in re.finditer(r"^\s*bins\s+(.*)$", txt, re.M):
        for lay, bl in re.findall(r'\{\{"(\w+)"\},\s*\{([^}]*)\}\}', m.group(1)):
            excl |= {f"{lay}/{b}" for b in re.findall(r'"auto_(ACC_\w+)"', bl)}
    probs += [f"{b}: in the header table but not excluded" for b in sorted(set(classes) - excl)]
    probs += [f"{b}: excluded but not in the header table" for b in sorted(excl - set(classes))]
    if not classes: probs.append("no header table found")
    return classes, excl, set(re.findall(r"hash\s+([0-9A-Fa-f]{8})", txt)), probs


def interval_bounds():
    lo, hi = [], []
    w = P["w1"][:, 0, :]; b = P["b1"]
    lo.append(int((b + np.minimum(w * -128, w * 127).sum(1)).min()))
    hi.append(int((b + np.maximum(w * -128, w * 127).sum(1)).max()))
    for i in (2, 3):
        w = P[f"w{i}"]; b = P[f"b{i}"]
        lo.append(int((b + (np.where(w < 0, w, 0) * 127).sum((1, 2))).min()))
        hi.append(int((b + (np.where(w > 0, w, 0) * 127).sum((1, 2))).max()))
    w = P["w_fc"]
    lo.append(int(P["b_fc"] + 109 * w[w < 0].sum())); hi.append(int(P["b_fc"] + 109 * w[w > 0].sum()))
    return lo, hi


def edges(l):
    lo, hi = interval_bounds(); span = hi[l] - lo[l]
    return lo[l] + span // 20, hi[l] - span // 20          # identical to afib_cov::acc_bin


def conv_job(a):
    L, sense, edge, c, p, tl = a
    cn = Cone(); best, bnd, lp_st = cn.solve(cn.acc(L, c, p), sense, lp=True)
    if lp_st != 0:      # (d) a non-optimal LP gives no sound bound: the cone stays OPEN
        return dict(L=L, sense=sense, ch=c, pos=p, method="OPEN", lp_status=int(lp_st))
    if (bnd < edge) if sense == "max" else (bnd > edge):
        return dict(L=L, sense=sense, ch=c, pos=p, method="LP", bound=float(bnd), lp_status=0)
    cn = Cone(); r = infeasible_beyond(cn, cn.acc(L, c, p), sense, edge, tl=tl)
    return dict(L=L, sense=sense, ch=c, pos=p, method={"PROVEN": "MILP-infeasible"}.get(r[0], r[0]),
                lp_bound=float(bnd), lp_status=0)


def pool3_obj(cn, q):
    d = {}; c = 0
    for ch in range(16):
        e = cn.pool(3, ch, q)
        for v, w in e[0].items(): d[v] = d.get(v, 0) + int(P["w_fc"][ch]) * w
        c += int(P["w_fc"][ch]) * e[1]
    return (d, c)


def fc_job(a):
    q, T, tl = a
    cn = Cone(); r = infeasible_beyond(cn, pool3_obj(cn, q), "min", T - 1, tl=tl)
    return dict(L=4, sense="min", pos=q, method={"PROVEN": "MILP-infeasible"}.get(r[0], r[0]), per_pos_edge=T)


# ---- Conv3: tap decomposition -------------------------------------------------
# T_k(c, j) = sum_ic w3[c,ic,k] * pool2[ic, j] (integer). acc(c,p) = b_c + sum_k T_k(c, p-2+k), padded
# taps contribute exactly 0. Pool2 cone shapes: j = 0 (left padding) and j >= 1 (interior). If
# g*T_k <= u_k for both shapes (g = +1 max, -1 min), then g*acc <= g*b_c + sum_k max(u_k, 0) at every p.
TAP_SHAPES = (0, 60)


def tap_obj(cn, c, k, j):
    w = P["w3"]; d = {}; cc = 0
    for ic in range(8):
        e = cn.pool(2, ic, j)
        for v, wt in e[0].items(): d[v] = d.get(v, 0) + int(w[c, ic, k]) * wt
        cc += int(w[c, ic, k]) * e[1]
    return (d, cc)


def tap_stage_a(a):
    sense, c, k, j, tl = a
    cn = Cone(); best, bnd, _ = cn.solve(tap_obj(cn, c, k, j), sense, lp=False, tl=tl)
    if bnd is None:                      # no MILP dual bound in time: LP relaxation is a sound fallback
        cn = Cone(); _, bnd, st = cn.solve(tap_obj(cn, c, k, j), sense, lp=True)
        if st != 0: bnd = None           # (d) only an optimal LP is a bound
    return (sense, c, k, j), best, bnd


def tap_stage_b(a):
    sense, c, k, j, u, tl = a
    cn = Cone()
    r = infeasible_beyond(cn, tap_obj(cn, c, k, j), sense, u + 1 if sense == "max" else u - 1, tl=tl)
    return (sense, c, k, j), r[0]


def conv3_taps(pool, ta, tb):
    low, top = edges(2); w = P["w3"]; b = P["b3"]
    chmax = b + (np.where(w > 0, w, 0) * 127).sum((1, 2)); chmin = b + (np.where(w < 0, w, 0) * 127).sum((1, 2))
    pairs = [(s, c, e) for s, e, chb in (("max", top, chmax), ("min", low, chmin)) for c in range(16)
             if ((chb[c] >= e) if s == "max" else (chb[c] <= e))]
    A = {}
    for key, best, bnd in pool.imap_unordered(tap_stage_a, [(s, c, k, j, ta) for s, c, _ in pairs
                                                            for k in range(5) for j in TAP_SHAPES]):
        A[key] = (best, bnd); print("A", key, best, bnd, flush=True)
    out = []; plan = []
    for s, c, e in pairs:
        g = 1 if s == "max" else -1
        bestk = [max([g * A[(s, c, k, j)][0] for j in TAP_SHAPES if A[(s, c, k, j)][0] is not None] or [0.0])
                 for k in range(5)]
        budget = g * e - g * int(b[c]) - 1
        r = dict(sense=s, ch=c, edge=int(e), bias=int(b[c]))
        if any(A[(s, c, k, j)][1] is None for k in range(5) for j in TAP_SHAPES):
            r.update(method="no sound tap bound (LP not optimal)", proven=False); out.append(r); continue
        Dk = [max(g * A[(s, c, k, j)][1] for j in TAP_SHAPES) for k in range(5)]
        if sum(max(D, 0) for D in Dk) <= budget:
            r.update(method="tap dual bounds", proven=True); out.append(r); continue
        base = sum(max(x, 0) for x in bestk)
        if base > budget:
            r.update(method="tap split impossible (witness taps exceed budget)", proven=False); out.append(r); continue
        gaps = [max(D - x, 0) for D, x in zip(Dk, bestk)]; alpha = (budget - base) / sum(gaps)
        u = [int(np.floor(x + alpha * gp)) for x, gp in zip(bestk, gaps)]
        while sum(max(x, 0) for x in u) > budget: u[int(np.argmax(gaps))] -= 1
        r.update(method="tap budgeted infeasibility", u=u); out.append(r)
        plan += [(s, c, k, j, g * u[k], tb) for k in range(5) if Dk[k] > u[k] for j in TAP_SHAPES]
    B = {}
    for key, st in pool.imap_unordered(tap_stage_b, plan): B[key] = st; print("B", key, st, flush=True)
    for r in out:
        if "u" in r:
            r["proven"] = all(B.get((r["sense"], r["ch"], k, j), "PROVEN") == "PROVEN"
                              for k in range(5) for j in TAP_SHAPES)
            r["open_taps"] = [k for k in range(5) for j in TAP_SHAPES
                              if B.get((r["sense"], r["ch"], k, j), "PROVEN") != "PROVEN"]
        print(r, flush=True)
    return out


def main():
    global P
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--svh", required=True); ap.add_argument("--out", required=True)
    ap.add_argument("--jobs", type=int, default=max(1, os.cpu_count() // 2))
    ap.add_argument("--time-limit", type=float, default=600.0, help="per infeasibility MILP")
    ap.add_argument("--attempt-conv3", action="store_true", help="also attempt Conv3 (tap decomposition, slow)")
    ap.add_argument("--attempt-fc", action="store_true", help="also attempt FC LOW5 (per-Pool3 decomposition, slow)")
    ap.add_argument("--lp-time-limit", type=float, default=300.0, help="per LP relaxation (rule d)")
    ap.add_argument("--waivers", help="URG exclusion file: PROVEN bins from its header table (rule b), hash (rule c)")
    ap.add_argument("--require-proven", default="", help="override: comma list of bins that must be proven (rule b)")
    a = ap.parse_args()
    global LP_TL
    LP_TL = a.lp_time_limit
    P, h32, _ = g.parse_svh(a.svh)
    report = dict(param_hash32=f"{h32:08X}", bins={})
    t0 = time.time()
    # ---- Conv2: full cone of influence, every distinct cone shape ----------------
    L, n, interior = 2, 500, 100
    low, top = edges(1); w = P["w2"]; b = P["b2"]
    chmax = b + (np.where(w > 0, w, 0) * 127).sum((1, 2)); chmin = b + (np.where(w < 0, w, 0) * 127).sum((1, 2))
    poss = [0, 1, 2, 3, interior, n - 4, n - 3, n - 2, n - 1]
    jobs = [(L, s, int(e), c, p, a.time_limit) for s, e, chb in (("max", top, chmax), ("min", low, chmin))
            for c in range(len(b)) if ((chb[c] >= e) if s == "max" else (chb[c] <= e)) for p in poss]
    with mp.get_context("fork").Pool(a.jobs) as pool:
        res = []
        for r in pool.imap_unordered(conv_job, jobs): res.append(r); print(r, flush=True)
        for s, nm, e in (("max", "conv2/ACC_TOP5", top), ("min", "conv2/ACC_LOW5", low)):
            rs = [r for r in res if r["sense"] == s]
            ok = all(r["method"] in ("LP", "MILP-infeasible") for r in rs)
            report["bins"][nm] = dict(edge=int(e), method="full cone, LP / infeasibility MILP", cones=len(rs),
                                      proven=ok, results=rs)
        if a.attempt_conv3:
            out = conv3_taps(pool, min(60.0, a.time_limit), a.time_limit)
            low3, top3 = edges(2)
            for s, nm, e in (("max", "conv3/ACC_TOP5", top3), ("min", "conv3/ACC_LOW5", low3)):
                rs = [r for r in out if r["sense"] == s]
                report["bins"][nm] = dict(edge=int(e), method="tap decomposition", proven=all(r["proven"] for r in rs),
                                          results=rs)
        if a.attempt_fc:
            lo4, _ = edges(3); wfc = P["w_fc"]
            need = 64 * (lo4 - int(P["b_fc"])) + 63 * int(wfc[wfc > 0].sum())   # sum_q m_q must exceed this
            T = -((-need) // 55)
            if 55 * T <= need: T += 1
            rs = list(pool.imap_unordered(fc_job, [(q, T, a.time_limit) for q in (0, 27, 54)]))
            report["bins"]["fc/ACC_LOW5"] = dict(edge=int(lo4), method="per-Pool3 decomposition", per_pos_edge=int(T),
                                                 proven=all(r["method"] == "MILP-infeasible" for r in rs), results=rs)
    for nm, r in report["bins"].items():
        print(f"{nm:16s} edge {r['edge']:+d}: {'UNREACHABLE (proven)' if r['proven'] else 'NOT proven'} [{r['method']}]")
    report["runtime_s"] = round(time.time() - t0, 1)
    fails = [f"{nm}: NOT proven" for nm, r in report["bins"].items() if not r["proven"]]           # (a)
    req = []
    if a.waivers:
        classes, excl, hs, probs = read_waivers(a.waivers)
        report["waivers"] = dict(file=a.waivers, classes=classes, hashes=sorted(hs))
        fails += [f"waiver file: {p}" for p in probs]
        if hs != {report["param_hash32"]}:                                                          # (c)
            fails.append(f"waiver file is for {sorted(hs) or 'no hash'}, svh is {report['param_hash32']}")
        req = [b for b, cl in classes.items() if cl == "PROVEN"]
    if a.require_proven:
        req = [b for b in a.require_proven.split(",") if b]
    report["required_proven"] = req
    fails += [f"{nm}: PROVEN waiver not attempted" for nm in req if nm not in report["bins"]]       # (b)
    report["verdict"] = "FAIL" if fails else "PASS"; report["failures"] = fails
    json.dump(report, open(a.out, "w"), indent=1)
    for f in fails: print("FAIL:", f)
    print(f"prove-acc: {report['verdict']} (PASS = the PROVEN waivers are proven; not a validation of the "
          f"coverage number with waivers)")
    sys.exit(1 if fails else 0)


if __name__ == "__main__":
    main()
