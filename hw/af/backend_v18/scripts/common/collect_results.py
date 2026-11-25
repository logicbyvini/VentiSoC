#!/usr/bin/env python3
"""collect_results.py - extract the signoff numbers of a backend run into LaTeX macros.

Reads <backend_root>/{reports,work/logs,outputs} (here hw/af/backend_v18) and writes
doc/hw_docs/backend_af/results.tex (\\res... macros used by af_backend.tex) and
prints a plain summary. Every value comes from a tool report; missing values
are written as '??' so that they are visible in the PDF.

usage: collect_results.py <backend_root> <out.tex>
"""
import json
import os
import re
import subprocess
import sys

BE = os.path.abspath(sys.argv[1])
OUT = sys.argv[2]
R = {}


def rd(rel):
    p = os.path.join(BE, rel)
    return open(p, errors="replace").read() if os.path.exists(p) else ""


def grab(txt, pat, grp=1, flags=re.M):
    m = re.search(pat, txt, flags)
    return m.group(grp) if m else "??"


def tex(s):
    return str(s).replace("_", r"\_").replace("%", r"\%")


# ---- synthesis -------------------------------------------------------------
q = rd("reports/syn/qor.rpt")
R["SynArea"] = grab(q, r"Cell Area \(netlist\):\s+([\d.]+)")
R["SynWNS"] = grab(q, r"^Design\s+\(Setup\)\s+([-\d.]+)")
cg = rd("reports/syn/clock_gating.rpt")
R["SynICG"] = grab(cg, r"Number of Clock gating elements\s*\|\s*(\d+)")
R["SynGated"] = grab(cg, r"Number of Gated registers\s*\|\s*(\d+)") + " of " + \
    grab(cg, r"Total number of registers\s*\|\s*(\d+)")
R["SynRegs"] = grab(cg, r"Total number of registers\s*\|\s*(\d+)")

# ---- formality ---------------------------------------------------------------
for tag, log in (("Syn", "work/logs/fm_syn.log"), ("Pnr", "work/logs/fm_pnr.log")):
    t = rd(log)
    R[f"Fm{tag}Verdict"] = "SUCCEEDED" if "Verification SUCCEEDED" in t else "FAILED/absent"
    R[f"Fm{tag}Pass"] = grab(t, r"^Passing \(equivalent\)\s+(?:\d+\s+){7}(\d+)")
    m = re.search(r"^Passing \(equivalent\)\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)\s+(\d+)", t, re.M)
    R[f"Fm{tag}Points"] = f"{m.group(6)} DFF, {m.group(5)} ports" if m else "??"
    el = grab(t, r"Elapsed time: (\d+) seconds")
    R[f"Fm{tag}Time"] = f"{int(el)//60}\\,min" if el != "??" else "??"

# ---- floorplan ---------------------------------------------------------------
fp = rd("reports/floorplan/floorplan.rpt")
R["CoreArea"] = grab(fp, r"Core Area is :\s+([\d.]+)")
R["Rows"] = grab(fp, r"^unit\s+[\d.]+\s+[\d.]+\s+(\d+)")
d = rd("outputs/pnr/afib_target_top.def")
pts = re.search(r"DIEAREA ((?:\( -?\d+ -?\d+ \) )+);", d)
u = grab(d, r"UNITS DISTANCE MICRONS (\d+)")
if pts and u != "??":
    xy = [tuple(map(int, t)) for t in re.findall(r"\( (-?\d+) (-?\d+) \)", pts.group(1))]
    xs, ys = [p[0] for p in xy], [p[1] for p in xy]
    R["DieW"] = f"{(max(xs) - min(xs)) / int(u):.2f}"
    R["DieH"] = f"{(max(ys) - min(ys)) / int(u):.2f}"
else:
    R["DieW"] = R["DieH"] = "??"

# ---- place / cts / route / finish -------------------------------------------------
R["PlaceWNS"] = grab(rd("reports/place/qor.rpt"), r"^Design\s+\(Setup\)\s+([-\d.]+)")
cq = rd("reports/cts/clock_qor.rpt")
m = re.search(r"^clk\s+M,D\s+(\d+)\s+(\d+)\s+(\d+)\s+([\d.]+)\s+([\d.]+)\s+([\d.]+)\s+([\d.]+)", cq, re.M)
if m:
    R["CtsSinks"], R["CtsLevels"], R["CtsRep"] = m.group(1), m.group(2), m.group(3)
    R["CtsLat"], R["CtsSkew"] = m.group(6), m.group(7)
else:
    for k in ("CtsSinks", "CtsLevels", "CtsRep", "CtsLat", "CtsSkew"):
        R[k] = "??"
cr = rd("reports/finish/check_routes.rpt")
# [v18] hard and soft route DRCs separately (the tool total mixes both).
R["RouteDRC"] = grab(cr, r"TOTAL VIOLATIONS =\s*(\d+)")
R["RouteSoftDRC"] = grab(cr, r"TOTAL SOFT VIOLATIONS =\s*(\d+)")
m = re.search(r"TOTAL SOFT VIOLATIONS =\s*\d+\s*\n\s*([A-Za-z][^:\n]*?)\s*:\s*(\d+)", cr)
R["RouteSoftType"] = m.group(1) if m else "none"
R["RouteOpens"] = grab(cr, r"Total number of open nets = (\d+)")
R["Nets"] = grab(cr, r"Total number of nets = (\d+)")
lv = rd("reports/finish/check_lvs.rpt")
R["LvsShorts"] = grab(lv, r"Total number of short violations is (\d+)")
R["LvsOpens"] = grab(lv, r"Total number of open nets is (\d+)")
R["Util"] = grab(rd("reports/finish/utilization.rpt"), r"Utilization Ratio:\s+([\d.]+)")
# [v18] final cell area from the PrimeTime signoff report (same netlist/SPEF as timing and power);
# the FC area used by the utilization ratio is kept separately.
R["FinalArea"] = grab(rd("reports/sta/qor.rpt"), r"Total cell area:\s+([\d.]+)")
R["FinalAreaFC"] = grab(rd("reports/finish/utilization.rpt"), r"Total Area of cells:\s+([\d.]+)")
R["CoreAreaFC"] = grab(rd("reports/finish/utilization.rpt"), r"^Total Area:\s+([\d.]+)")

# ---- STA -----------------------------------------------------------------------
pt = rd("work/logs/pt_signoff.log")
R["StaSetup"] = grab(pt, r"PT_SIGNOFF setup_wns=([-\d.]+)")
R["StaHold"] = grab(pt, r"hold_wns=([-\d.]+)")


def worst_slack(rel):
    v = re.findall(r"slack \((?:MET|VIOLATED)[^)]*\)\s+([-\d.]+)", rd(rel))
    return min(v, key=float) if v else "??"


R["StaRec"] = worst_slack("reports/sta/timing.recovery.rpt")
R["StaRem"] = worst_slack("reports/sta/timing.removal.rpt")
R["StaIn"] = worst_slack("reports/sta/timing.inputs.rpt")
R["StaOut"] = worst_slack("reports/sta/timing.outputs.rpt")
R["StaRtoR"] = worst_slack("reports/sta/timing.reg2reg.rpt")


def pwr(txt):
    m = re.search(r"Total Power\s+=\s+([\d.e+-]+)", txt)
    return float(m.group(1)) if m else None


def fmt_w(w):
    if w is None:
        return "??"
    for unit, f in (("W", 1), ("mW", 1e-3), ("$\\mu$W", 1e-6), ("nW", 1e-9)):
        if w >= f:
            return f"{w / f:.3g}\\,{unit}"
    return f"{w:.3g}\\,W"


R["PowerVL"] = fmt_w(pwr(rd("reports/sta/power.summary.rpt")))
pw = rd("work/logs/pt_power.log")
wt = grab(pw, r"PT_POWER window_avg_total_W=([\d.e+-]+)")
lk = grab(pw, r"leakage_W=([\d.e+-]+)")
R["PowerWin"] = fmt_w(float(wt)) if wt != "??" else "??"
R["PowerLeak"] = fmt_w(float(lk)) if lk != "??" else "??"

# ---- GLS -------------------------------------------------------------------------
g = rd("work/logs/gls_sim.log")
s = re.search(r"GLS SUMMARY: (\d+) windows, (\d+) PASS, (\d+) FAIL", g)
R["Gls"] = f"{s.group(2)} / {s.group(1)} windows PASS, {s.group(3)} FAIL" if s else "??"
R["GlsTviol"] = str(len(re.findall(r"Timing violation", g)))
cyc = re.findall(r"window=(\d+) cycles", g)
R["WinCycles"] = f"{int(cyc[0]):,}".replace(",", "\\,") if cyc else "??"
if cyc and wt != "??":
    e = float(wt) * int(cyc[0]) * 100e-9
    R["Energy"] = (f"{e*1e6:.3g}\\,$\\mu$J" if e >= 1e-6 else f"{e*1e9:.3g}\\,nJ")
else:
    R["Energy"] = "??"
gz = rd("work/logs/gls_zd_sim.log")   # [v18] zero-delay GLS
s3 = re.search(r"GLS SUMMARY: (\d+) windows, (\d+) PASS, (\d+) FAIL", gz)
R["GlsZd"] = f"{s3.group(2)} / {s3.group(1)} windows PASS, {s3.group(3)} FAIL" if s3 else "??"
gc = rd("work/ctrl_v17/ctrl_zd_sim.log")   # [v18] negative control: v17 netlist x v18 vectors
s4 = re.search(r"GLS SUMMARY: (\d+) windows, (\d+) PASS, (\d+) FAIL", gc)
R["GlsCtrl"] = f"{s4.group(2)} / {s4.group(1)} windows PASS, {s4.group(3)} FAIL" if s4 else "??"
gm = rd("work/logs/gls_min_sim.log")
s2 = re.search(r"GLS SUMMARY: (\d+) windows, (\d+) PASS, (\d+) FAIL", gm)
R["GlsMin"] = f"{s2.group(2)} / {s2.group(1)} windows PASS, {s2.group(3)} FAIL" if s2 else "??"
R["GlsMinTviol"] = str(len(re.findall(r"Timing violation", gm)))
sd = rd("work/run_gls/sdfAnnotateInfo")
R["SdfInst"] = grab(sd, r"Annotated instances\s*=\s*(\d+)")
R["SdfTot"] = grab(sd, r"Total instances\s*=\s*(\d+)")

# ---- GDS -------------------------------------------------------------------------
gds = os.path.join(BE, "outputs/pnr/afib_target_top.gds")
if os.path.exists(gds):
    o = subprocess.run([sys.executable, "-I", os.path.join(BE, "scripts/common/gds_layers.py"), gds,
                        "afib_target_top"], capture_output=True, text=True).stdout
    R["GdsStructs"] = grab(o, r"structures: (\d+)")
else:
    R["GdsStructs"] = "??"

# ---- run ---------------------------------------------------------------------------
# [v18] Run time per stage as printed by each tool in its own log: elapsed seconds for
# Library Manager / Fusion Compiler / Formality / PrimeTime; VCS prints only CPU time.
EL = {}
for st, log, pat in (("Ndm", "build_ndm", r"Elapsed time for this session:\s+(\d+) seconds"),
                     ("Syn", "syn", r"Elapsed time for this session:\s+(\d+) seconds"),
                     ("FmSyn", "fm_syn", r"Elapsed time: (\d+) seconds"),
                     ("Fp", "01_floorplan", r"Elapsed time for this session:\s+(\d+) seconds"),
                     ("Place", "02_place", r"Elapsed time for this session:\s+(\d+) seconds"),
                     ("Cts", "03_cts", r"Elapsed time for this session:\s+(\d+) seconds"),
                     ("Route", "04_route", r"Elapsed time for this session:\s+(\d+) seconds"),
                     ("Finish", "05_finish", r"Elapsed time for this session:\s+(\d+) seconds"),
                     ("FmPnr", "fm_pnr", r"Elapsed time: (\d+) seconds"),
                     ("Sta", "pt_signoff", r"Elapsed time for this session: (\d+) seconds"),
                     ("Pwr", "pt_power", r"Elapsed time for this session: (\d+) seconds")):
    EL[st] = grab(rd(f"work/logs/{log}.log"), pat)
    R[f"Rt{st}"] = EL[st]
CPU = {}
for st, log in (("GlsZd", "gls_zd_sim"), ("Gls", "gls_sim"), ("GlsMin", "gls_min_sim")):
    v = grab(rd(f"work/logs/{log}.log"), r"CPU Time:\s+([\d.]+) seconds")
    CPU[st] = v
    R[f"RtCpu{st}"] = f"{float(v):.0f}" if v != "??" else "??"
el_ok = [int(v) for v in EL.values() if v != "??"]
cpu_ok = [float(v) for v in CPU.values() if v != "??"]
R["RunTime"] = (f"{sum(el_ok) // 60}\\,min elapsed (LM/FC/Formality/PrimeTime, sum of {len(el_ok)} tool sessions); "
                f"GLS: {sum(cpu_ok) / 60:.0f}\\,min CPU (VCS prints CPU time only)")
R["RunDate"] = os.environ.get("RUN_DATE", "??")

with open(OUT, "w") as f:
    f.write("% Generated by hw/af/backend_v18/scripts/common/collect_results.py - do not edit\n")
    # [v18] version tag and parameter hash read from the GLS vector manifest (no hard-coded tag).
    try:
        man = json.load(open(os.path.join(BE, "../../../ml/af/target_hw/src/tb_vectors/manifest.json")))
        vt, ph = man["version_tag"], man["param_hash32"]
    except (OSError, KeyError, ValueError):
        vt, ph = "??", "??"
    f.write(f"\\newcommand{{\\versiontagnote}}{{\\texttt{{{tex(vt)}}}}}\n")
    f.write(f"\\newcommand{{\\resParamHash}}{{{tex(ph)}}}\n")
    for k, v in R.items():
        val = v if ("\\" in str(v) or "$" in str(v)) else tex(v)
        f.write(f"\\newcommand{{\\res{k}}}{{{val}}}\n")
for k, v in R.items():
    print(f"{k:12s} {v}")
