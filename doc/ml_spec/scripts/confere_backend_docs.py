#!/usr/bin/env python3
"""Somente leitura. Confere os números do back-end v18 em três documentos contra os relatórios da ferramenta.

Fontes (relidas aqui, sem passar pelo collect_results.py):
  hw/af/backend_v18/reports/...          (versionados)
  doc/ml_spec/evidencias/backend_v18/... (cópias versionadas dos logs de work/logs)
Documentos conferidos:
  1. doc/hw_docs/backend_af/results.tex   (macros \\res... usadas pelo af_backend.tex rev. 2.0)
  2. doc/hw_docs/spec_af/af_spec.tex      (Seção 11, números escritos à mão)
  3. doc/ml_spec/capitulos/07_matriz.tex  (Tab. ml:tab:mat_backend, coluna v18)
Sai com código 1 se algum valor divergir ou não for encontrado.
"""
import re
import sys
from pathlib import Path

R = Path(__file__).resolve().parents[3]
BE = R / "hw/af/backend_v18"
EV = R / "doc/ml_spec/evidencias/backend_v18"
fails = []


def rd(p):
    return Path(p).read_text(errors="replace")


def g(txt, pat, cast=float):
    m = re.search(pat, txt, re.M)
    if not m:
        raise SystemExit(f"padrão não encontrado: {pat}")
    return cast(m.group(1))


# ---- valores dos relatórios --------------------------------------------------------
qor = rd(BE / "reports/sta/qor.rpt")
util = rd(BE / "reports/finish/utilization.rpt")
cr = rd(BE / "reports/finish/check_routes.rpt")
pt = rd(EV / "pt_signoff.log")
pw = rd(BE / "reports/power/power.window.rpt")
cq = rd(BE / "reports/cts/clock_qor.rpt")
cg = rd(BE / "reports/syn/clock_gating.rpt")
gls = rd(EV / "gls_sim.log")
V = {
    "area_pt": g(qor, r"Total cell area:\s+([\d.]+)"),
    "area_fc": g(util, r"Total Area of cells:\s+([\d.]+)"),
    "core": g(util, r"^Total Area:\s+([\d.]+)"),
    "util": g(util, r"Utilization Ratio:\s+([\d.]+)"),
    "cells": g(qor, r"Leaf Cell Count:\s+(\d+)", int),
    "setup": g(pt, r"PT_SIGNOFF setup_wns=([-\d.]+)"),
    "hold": g(pt, r"hold_wns=([-\d.]+)"),
    "rec": min(map(float, re.findall(r"slack \(MET\)\s+([-\d.]+)", rd(BE / "reports/sta/timing.recovery.rpt")))),
    "rem": min(map(float, re.findall(r"slack \(MET\)\s+([-\d.]+)", rd(BE / "reports/sta/timing.removal.rpt")))),
    "out": min(map(float, re.findall(r"slack \(MET\)\s+([-\d.]+)", rd(BE / "reports/sta/timing.outputs.rpt")))),
    "r2r": min(map(float, re.findall(r"slack \(MET\)\s+([-\d.]+)", rd(BE / "reports/sta/timing.reg2reg.rpt")))),
    "drc_hard": g(cr, r"TOTAL VIOLATIONS =\s*(\d+)", int),
    "drc_soft": g(cr, r"TOTAL SOFT VIOLATIONS =\s*(\d+)", int),
    "nets": g(cr, r"Total number of nets = (\d+)", int),
    "p_win": g(pw, r"Total Power\s*=\s*([\d.e+-]+)") * 1e6,
    "p_leak": g(pw, r"Cell Leakage Power\s*=\s*([\d.e+-]+)") * 1e6,
    "cycles": g(gls, r"window=(\d+) cycles", int),
    "fm_syn": g(rd(EV / "fm_syn.log"), r"^\s*(\d+) Passing compare points", int),
    "fm_pnr": g(rd(EV / "fm_pnr.log"), r"^\s*(\d+) Passing compare points", int),
    "regs": g(cg, r"Total number of registers\s*\|\s*(\d+)", int),
    "icg": g(cg, r"Number of Clock gating elements\s*\|\s*(\d+)", int),
    "gated": g(cg, r"Number of Gated registers\s*\|\s*(\d+)", int),
}
m = re.search(r"^clk\s+M,D\s+(\d+)\s+(\d+)\s+(\d+)\s+[\d.]+\s+[\d.]+\s+([\d.]+)\s+([\d.]+)", cq, re.M)
V["cts_lv"], V["cts_rep"], V["cts_lat"], V["cts_skew"] = int(m.group(2)), int(m.group(3)), float(m.group(4)), float(m.group(5))
for k, f in (("zd", "gls_zd_sim.log"), ("max", "gls_sim.log"), ("min", "gls_min_sim.log")):
    s = re.search(r"GLS SUMMARY: (\d+) windows, (\d+) PASS, (\d+) FAIL", rd(EV / f))
    V[f"gls_{k}"] = (int(s.group(2)), int(s.group(1)), int(s.group(3)))
V["energy"] = V["p_win"] * V["cycles"] * 100e-9  # uJ (p em uW)
fp = rd(BE / "reports/floorplan/floorplan.rpt")
V["core_fp"] = g(fp, r"Core Area is :\s+([\d.]+)")


def check(doc, label, expected, text):
    if expected in text:
        print(f"  ok    [{doc}] {label}: {expected}")
    else:
        print(f"  FALHA [{doc}] {label}: esperado '{expected}' não encontrado")
        fails.append((doc, label, expected))


def th(x):
    """milhar com \\, (LaTeX), sem decimais."""
    return f"{x:,.0f}".replace(",", "\\,")


# ---- 1. results.tex -------------------------------------------------------------
res = rd(R / "doc/hw_docs/backend_af/results.tex")
M = dict(re.findall(r"\\newcommand\{\\res(\w+)\}\{(.*)\}", res))
print("results.tex (af_backend.tex rev. 2.0)")
for lab, mac, exp in (
        ("área PT", "FinalArea", f"{V['area_pt']:.3f}"), ("área FC", "FinalAreaFC", f"{V['area_fc']:.4f}"),
        ("núcleo", "CoreArea", f"{V['core_fp']:.3f}"), ("utilização", "Util", f"{V['util']:.4f}"),
        ("setup", "StaSetup", f"{V['setup']:.6f}"), ("hold", "StaHold", f"{V['hold']:.6f}"),
        ("recovery", "StaRec", f"{V['rec']:.3f}"), ("removal", "StaRem", f"{V['rem']:.3f}"),
        ("saída", "StaOut", f"{V['out']:.3f}"), ("reg2reg", "StaRtoR", f"{V['r2r']:.3f}"),
        ("DRC hard", "RouteDRC", str(V["drc_hard"])), ("DRC soft", "RouteSoftDRC", str(V["drc_soft"])),
        ("nets", "Nets", str(V["nets"])), ("FM syn", "FmSynPass", str(V["fm_syn"])), ("FM pnr", "FmPnrPass", str(V["fm_pnr"])),
        ("potência janela", "PowerWin", f"{V['p_win']:.3g}\\,$\\mu$W"), ("vazamento", "PowerLeak", f"{V['p_leak']:.3g}\\,$\\mu$W"),
        ("energia", "Energy", f"{V['energy']:.3g}\\,$\\mu$J"), ("ciclos", "WinCycles", th(V["cycles"])),
        ("GLS zd", "GlsZd", "{} / {} windows PASS, {} FAIL".format(*V["gls_zd"])),
        ("GLS max", "Gls", "{} / {} windows PASS, {} FAIL".format(*V["gls_max"])),
        ("GLS min", "GlsMin", "{} / {} windows PASS, {} FAIL".format(*V["gls_min"])),
        ("CTS níveis", "CtsLevels", str(V["cts_lv"])), ("CTS repetidores", "CtsRep", str(V["cts_rep"])),
        ("registradores", "SynRegs", str(V["regs"]))):
    check("results.tex", lab, exp, M.get(mac, "<ausente>"))
if "4EBF3FF6" not in res:
    fails.append(("results.tex", "hash", "4EBF3FF6"))
    print("  FALHA [results.tex] hash 4EBF3FF6 ausente")

# ---- 2. af_spec.tex, Seção 11 (à mão) ---------------------------------------------
sp = rd(R / "doc/hw_docs/spec_af/af_spec.tex")
i, j = sp.index(r"\section{Physical Implementation"), sp.index(r"\subsection{Tape-out Checklist")
s11 = sp[i:j]
print("af_spec.tex, Seção 11")
for lab, exp in (
        ("núcleo", f"{th(V['core_fp'])}\\,$\\mu$m$^2$"), ("área PT", f"{th(V['area_pt'])}\\,$\\mu$m$^2$"),
        ("utilização", f"{100 * V['util']:.1f}\\,\\%"), ("registradores", f"Registers & {V['regs']} "),
        ("clock gates", f"Clock gates & {V['icg']} "), ("gated", f"{V['gated']} of {V['regs']} registers"),
        ("CTS", f"{V['cts_lv']} levels, {V['cts_rep']} repeaters"),
        ("CTS lat/skew", f"Max latency {V['cts_lat']:.2f}\\,ns, global skew {V['cts_skew']:.2f}\\,ns"),
        ("nets", f"Nets & {th(V['nets'])}"), ("setup", f"+{V['setup']:.3f}\\,ns"), ("reg2reg", f"+{V['r2r']:.3f}\\,ns"),
        ("hold", f"+{V['hold']:.6f}\\,ns"), ("rec/rem", f"+{V['rec']:.3f} / +{V['rem']:.3f}\\,ns"),
        ("saída", f"+{V['out']:.3f}\\,ns"), ("FM", f"{V['fm_pnr']} compare points"),
        ("DRC", f"{V['drc_hard']} hard, {V['drc_soft']} soft / 0"),
        ("GLS zd", "{}/{} windows PASS & No SDF".format(V["gls_zd"][0], V["gls_zd"][1])),
        ("GLS max", "{}/{} windows PASS & \\texttt{{pred\\_out}}".format(V["gls_max"][0], V["gls_max"][1])),
        ("GLS min", "{}/{} windows PASS & Hold corner".format(V["gls_min"][0], V["gls_min"][1])),
        ("potência", f"{V['p_win']:.0f}\\,$\\mu$W (leakage {V['p_leak']:.0f}\\,$\\mu$W)"),
        ("energia (tabela)", f"{V['energy']:.2f}\\,$\\mu$J per inference"),
        ("energia (texto)", f"{V['energy']:.2f}\\,$\\mu$J per 25\\,s window"),
        ("ciclos", f"measured {th(V['cycles'])}"), ("hash", "4EBF3FF6")):
    check("§11", lab, exp, s11)
for bad in ("772D2AC1", "+39.378", "4.77", "198\\,$\\mu$W", "polling"):
    if bad in s11:
        fails.append(("§11", "resíduo v17", bad))
        print(f"  FALHA [§11] resíduo do v17: '{bad}'")

# ---- 3. Tab. 7.3 do ml_spec (coluna v18) -------------------------------------------
c7 = rd(R / "doc/ml_spec/capitulos/07_matriz.tex")
i = c7.index(r"\label{ml:tab:mat_backend}")
t73 = c7[i:c7.index(r"\end{table}", i)]
br = lambda x, d: f"{x:.{d}f}".replace(".", ",")
brm = lambda x, d: f"{x:.{d}f}".replace(".", "{,}")   # vírgula decimal em modo matemático
print("ml_spec Tab. 7.3 (v18)")
for lab, exp in (
        ("área PT", f"& {br(V['area_pt'], 2)} &"), ("células", f"& {V['cells']} &"),
        ("núcleo", f"& 15\\,{br(V['core'] - 15000, 2)} &"), ("utilização", f"& {br(V['util'], 4)} &"),
        ("área FC", br(V["area_fc"], 3)), ("setup", f"$+{brm(V['setup'], 3)}$"), ("hold", f"$+{brm(V['hold'], 6)}$"),
        ("removal", f"$+{brm(V['rem'], 3)}$"), ("DRC", f"& 0 / {V['drc_soft']} &"),
        ("potência", f"& {br(V['p_win'], 1)} &"), ("vazamento", f"& {br(V['p_leak'], 1)} &"),
        ("ciclos", f"& {th(V['cycles'])} &"), ("energia", f"& {br(V['energy'], 2)} &"),
        ("GLS zd", "& 48/48 & E \\nolinkurl{gls_zd_sim.log:341}")):
    check("Tab. 7.3", lab, exp, t73)

print(f"\n{len(fails)} divergência(s)")
sys.exit(1 if fails else 0)
