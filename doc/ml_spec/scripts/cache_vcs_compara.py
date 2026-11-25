#!/usr/bin/env python3
"""
Pendencia 1 do handoff_cap7 §8 (bug de cache do VCS, corrigido em 6a1de59).

Compara as rodadas limpas no HEAD (evidencias/cache_vcs/{fe_rerun,soc_rerun}) com os
logs citados na documentacao e confere as previsoes dos testes negativos
(evidencias/cache_vcs/{n1,n2,n0,n0c}). Cada numero sai com arquivo:linha.

Uso (da raiz do repo):  python3 -I -B doc/ml_spec/scripts/cache_vcs_compara.py
Saida: doc/ml_spec/dados/cache_vcs_compara.txt; codigo 0 so se todas as conferencias passarem.
"""
import os
import re
import sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
ML = os.path.join(ROOT, "doc", "ml_spec")
EV = os.path.join(ML, "evidencias")
CV = os.path.join(EV, "cache_vcs")
OUT = os.path.join(ML, "dados", "cache_vcs_compara.txt")
PHASE2 = os.path.join(ROOT, "sw", "af_v18", "reports", "local_logs", "phase2_uvm_regress_stdout.log")

TESTS = ["static_param_check", "param_consistency", "afib_smoke_byte", "afib_deser_patterns",
         "afib_smoke_zero_window", "afib_smoke_ecg_window", "afib_golden_ecg", "afib_random_window",
         "afib_extreme_window", "afib_pad_flush_impulse", "afib_pool_remainder", "afib_inter_byte_gap",
         "afib_valid_in_while_busy", "afib_en_ctrl", "afib_reset_any_state", "afib_multi_window",
         "afib_clock_gating", "afib_latency_budget", "afib_logit_boundary"]
CLIN = {"afib_smoke_ecg_window", "afib_golden_ecg", "afib_logit_boundary"}
NO_WINDOW = {"static_param_check", "param_consistency", "afib_smoke_byte", "afib_deser_patterns"}
SEEDS = ["1", "2", "3"]

lines_out = []
fails = []


def rel(p):
    return os.path.relpath(p, ROOT)


def out(s=""):
    lines_out.append(s)


def check(ok, msg):
    out(("  OK    " if ok else "  FALHA ") + msg)
    if not ok:
        fails.append(msg)


def grep1(path, pat):
    """Primeira linha que casa: (n_linha 1-based, match) ou (None, None)."""
    rx = re.compile(pat)
    with open(path, errors="replace") as f:
        for i, ln in enumerate(f, 1):
            m = rx.search(ln)
            if m:
                return i, m
    return None, None


def read_regress(path):
    """{(teste, semente): (resultado, vec, linha)} e a linha 'passed:' se houver."""
    res, passed = {}, None
    rx = re.compile(r"^(PASS|FAIL|INFRA) (\S+) seed=(\d+) vec=(\S+)")
    with open(path, errors="replace") as f:
        for i, ln in enumerate(f, 1):
            m = rx.match(ln)
            if m:
                res[(m.group(2), m.group(3))] = (m.group(1), m.group(4), i)
            m = re.match(r"^passed: (\d+) / (\d+)", ln)
            if m:
                passed = (int(m.group(1)), int(m.group(2)), i)
    return res, passed


def sim_summary(path):
    """Contadores do relatorio UVM e do placar do scoreboard de um sim.log."""
    d = {}
    for key, pat in (("err", r"^UVM_ERROR :\s+(\d+)"), ("fatal", r"^UVM_FATAL :\s+(\d+)"),
                     ("win", r"windows pass / fail\s*:\s*(\d+) / (\d+)\s+\(file (\d+), dpi (\d+)\)")):
        n, m = grep1(path, pat)
        d[key] = (m.groups() if m else None, n)
    return d


def urg_total(path):
    n, _ = grep1(path, r"^Total Coverage Summary")
    with open(path) as f:
        ls = f.read().splitlines()
    return (ls[n + 1].strip(), n + 2) if n else (None, None)


def runs_dir(name):
    return os.path.join(CV, name, "runs")


# ----------------------------------------------------------------------------- fe_rerun
def sec_fe():
    out("== fe_rerun (hw/af/frontend, build limpo no HEAD) x evidencias/regress_v18 ==")
    o_path = os.path.join(EV, "regress_v18", "regress.log")
    n_path = os.path.join(CV, "fe_rerun", "regress.log")
    o, _ = read_regress(o_path)
    n, _ = read_regress(n_path)
    nst = os.path.join(CV, "fe_rerun", "make_stdout.log")
    _, npass = read_regress(nst)
    head = open(os.path.join(CV, "fe_rerun", "HEAD.txt")).read().strip()
    out(f"  HEAD da copia: {head} ({rel(os.path.join(CV, 'fe_rerun', 'HEAD.txt'))}:1)")
    no = sum(v[0] == "PASS" for v in o.values())
    nn = sum(v[0] == "PASS" for v in n.values())
    out(f"  original: {no}/{len(o)} PASS ({rel(o_path)}, 57 linhas)")
    out(f"  re-rodada: {nn}/{len(n)} PASS ({rel(n_path)}; 'passed:' em {rel(nst)}:{npass[2]})")
    check(set(o) == set(n) and len(n) == 57, "mesmos 57 pares teste x semente")
    check(all(o[k][0] == n[k][0] for k in o if k in n), "mesmo resultado em cada par")
    clin_vec = {n[k][1] for k in n if k[0] in CLIN}
    check(len(clin_vec) == 1 and next(iter(clin_vec)).endswith("ml/af/target_hw/src/tb_vectors"),
          f"9 runs ECG com CLIN_VEC_DIR absoluto: {sorted(clin_vec)}")
    diffs = []
    for t in TESTS:
        for s in SEEDS:
            po = os.path.join(EV, "regress_v18", "runs", f"{t}_{s}.sim.log")
            pn = os.path.join(runs_dir("fe_rerun"), f"{t}_{s}.sim.log")
            a, b = sim_summary(po), sim_summary(pn)
            if any(a[k][0] != b[k][0] for k in a):
                diffs.append(f"{t}_{s}: {a} x {b}")
    check(not diffs, "UVM_ERROR, UVM_FATAL e placar (pass/fail, file, dpi) iguais nos 57 sim.log"
          + ("" if not diffs else ": " + "; ".join(diffs[:5])))
    for kind, fo, fn in (("bruto", "urg_dashboard_raw.txt", "urg_dashboard_raw.txt"),
                         ("waived", "urg_dashboard_waived.txt", "urg_dashboard_waived.txt")):
        po, pn = os.path.join(EV, "regress_v18", fo), os.path.join(CV, "fe_rerun", fn)
        (lo, no_), (ln, nn_) = urg_total(po), urg_total(pn)
        out(f"  urg {kind}: original '{lo}' ({rel(po)}:{no_}); re-rodada '{ln}' ({rel(pn)}:{nn_})")
        check(lo == ln and lo is not None, f"linha Total Coverage Summary ({kind}) identica; GROUP = {ln.split()[-1] if ln else None}")


# ----------------------------------------------------------------------------- soc_rerun
def sec_soc():
    out("== soc_rerun (hw/af_soc_v18, build limpo no HEAD) x phase2_uvm_regress_stdout.log ==")
    o, opass = read_regress(PHASE2)
    n_path = os.path.join(CV, "soc_rerun", "regress.log")
    n, _ = read_regress(n_path)
    nst = os.path.join(CV, "soc_rerun", "make_stdout.log")
    _, npass = read_regress(nst)
    out(f"  original: passed {opass[0]}/{opass[1]} ({rel(PHASE2)}:{opass[2]})")
    out(f"  re-rodada: passed {npass[0]}/{npass[1]} ({rel(nst)}:{npass[2]})")
    check(set(o) == set(n) and len(n) == 57, "mesmos 57 pares teste x semente")
    check(all(o[k][0] == n[k][0] for k in o if k in n), "mesmo resultado em cada par")
    out("  vetores ECG: original em staging/v18/tb_vectors, re-rodada em src/tb_vectors (byte-identicos, diff -rq)")
    for pat in (r"FC extreme: .*", r"hash32=\S+ ok \| \d+ windows"):
        i, m = grep1(PHASE2, pat)
        j, k = grep1(nst, pat)
        check(m and k and m.group(0) == k.group(0),
              f"gerador: '{m.group(0) if m else None}' ({rel(PHASE2)}:{i}) = ({rel(nst)}:{j})")
    diffs = []
    for t in TESTS:
        for s in SEEDS:
            b = sim_summary(os.path.join(runs_dir("soc_rerun"), f"{t}_{s}.sim.log"))
            if b["err"][0] != ("0",) or b["fatal"][0] != ("0",):
                diffs.append(f"{t}_{s}")
    check(not diffs, "UVM_ERROR 0 e UVM_FATAL 0 nos 57 sim.log" + (f": {diffs}" if diffs else ""))


# ----------------------------------------------------------------------------- negativos
def tp23_fatal_all(name, h_dpi, h_rtl):
    bad = []
    for t in TESTS:
        for s in SEEDS:
            p = os.path.join(runs_dir(name), f"{t}_{s}.sim.log")
            i, m = grep1(p, rf"UVM_FATAL .*\[TP23\] afib_params.h hash {h_dpi} != RTL AFIB_PARAM_HASH32 {h_rtl}")
            if not i or sim_summary(p)["fatal"][0] != ("1",):
                bad.append(f"{t}_{s}")
    return bad


def sec_n1():
    out("== n1: RTL v18 + afib_params.h v17b no DPI (Makefile do HEAD) ==")
    p = os.path.join(CV, "n1", "regress.log")
    n, _ = read_regress(p)
    nf = sum(v[0] == "FAIL" for v in n.values())
    out(f"  {nf}/{len(n)} FAIL ({rel(p)})")
    check(len(n) == 57 and nf == 57, "previsto 57 FAIL, 0 PASS, 0 INFRA")
    bad = tp23_fatal_all("n1", "942d22c3", "4ebf3ff6")
    ex = os.path.join(runs_dir("n1"), "afib_golden_ecg_1.sim.log")
    i, m = grep1(ex, r"\[TP23\].*")
    out(f"  exemplo: {rel(ex)}:{i}: {m.group(0) if m else None}")
    check(not bad, "TP23 uvm_fatal 942d22c3 != 4ebf3ff6 e UVM_FATAL 1 nos 57" + (f": {bad[:5]}" if bad else ""))


def sec_n2():
    out("== n2: afib_params.h com AFIB_B_FC -1991 -> -1990, hash mantido ==")
    p = os.path.join(CV, "n2", "regress.log")
    n, _ = read_regress(p)
    exp_pass = {(t, s) for t in NO_WINDOW for s in SEEDS}
    got_pass = {k for k, v in n.items() if v[0] == "PASS"}
    nf = sum(v[0] == "FAIL" for v in n.values())
    out(f"  {len(got_pass)} PASS / {nf} FAIL ({rel(p)})")
    check(got_pass == exp_pass and nf == 45, "previsto 12 PASS (4 testes sem janela x 3) e 45 FAIL")
    rx_cp = re.compile(r"UVM_ERROR .*\[(SB_MISMATCH|SB_M1M2)\].*")
    rx_cp8 = re.compile(r"CP8 L4 pos=0 ch=0: expected (-?\d+) actual (-?\d+)")
    rx_m12 = re.compile(r"M1 != M2 at CP8 logit: (-?\d+) vs (-?\d+)")
    rx_early = re.compile(r"\bCP[1-7]\b")
    bad, n8, n12, example = [], 0, 0, None
    for t in TESTS:
        if t in NO_WINDOW:
            continue
        for s in SEEDS:
            f = os.path.join(runs_dir("n2"), f"{t}_{s}.sim.log")
            if grep1(f, r"\[TP23\].*!=")[0]:
                bad.append(f"{t}_{s}: TP23")
            seen = False
            with open(f, errors="replace") as fh:
                for i, ln in enumerate(fh, 1):
                    m = rx_cp.search(ln)
                    if not m:
                        continue
                    if rx_early.search(ln):
                        bad.append(f"{t}_{s}:{i}: erro antes do CP8")
                    a = rx_cp8.search(ln)
                    b = rx_m12.search(ln)
                    if a:   # modo DPI: esperado = M2 = RTL + 1
                        n8 += 1; seen = True
                        if int(a.group(1)) - int(a.group(2)) != 1:
                            bad.append(f"{t}_{s}:{i}: delta != +1")
                    if b:   # modo arquivo: M1 (= RTL) vs M2 = M1 + 1
                        n12 += 1; seen = True
                        if int(b.group(2)) - int(b.group(1)) != 1:
                            bad.append(f"{t}_{s}:{i}: delta != +1")
                    if example is None and (a or b):
                        example = f"{rel(f)}:{i}: {m.group(0)}"
            if not seen:
                bad.append(f"{t}_{s}: sem erro de CP8")
    out(f"  exemplo: {example}")
    out(f"  mensagens CP8 RTL x M2 (modo DPI): {n8}; M1 x M2 no CP8 (modo arquivo): {n12}")
    check(not bad, "nos 45 FAIL: erro no CP8 com delta exato +1, nenhum erro em CP1-CP7, TP23 sem erro"
          + (f": {bad[:6]}" if bad else ""))


def sec_n0(name, expect_pass):
    lab = "Makefile pre-fix (6a1de59^)" if name == "n0" else "Makefile do HEAD (controle)"
    out(f"== {name}: {lab}; build com svh v17b, troca para v18, regress ==")
    p = os.path.join(CV, name, "regress.log")
    n, _ = read_regress(p)
    npass = sum(v[0] == "PASS" for v in n.values())
    out(f"  {npass}/{len(n)} PASS ({rel(p)})")
    comp = os.path.join(CV, name, "comp.log")
    i, _ = grep1(comp, r"\s-c \S*afib_ref_model\.c")   # linha de continuacao do gcc no comp.log
    out(f"  comp.log da 2a compilacao (v18): afib_ref_model.c recompilado: "
        f"{'sim, ' + rel(comp) + ':' + str(i) if i else 'nao (objeto reaproveitado)'}")
    if expect_pass:
        check(npass == 57 and len(n) == 57, "previsto 57/57")
        check(i is not None, "o DPI e recompilado depois da troca de params")
    else:
        check(npass == 0 and len(n) == 57 and all(v[0] == "FAIL" for v in n.values()),
              "previsto 0/57, todos FAIL (reproduz o 0/57 historico)")
        check(i is None, "o DPI NAO e recompilado depois da troca de params (mecanismo do bug)")
        bad = tp23_fatal_all(name, "942d22c3", "4ebf3ff6")
        check(not bad, "TP23 uvm_fatal 942d22c3 != 4ebf3ff6 nos 57" + (f": {bad[:5]}" if bad else ""))


def main():
    out("# cache_vcs_compara.py: pendencia 1 do handoff_cap7 §8 (gerado; nao editar)")
    out()
    for f in (sec_fe, sec_soc, sec_n1, sec_n2, lambda: sec_n0("n0", False), lambda: sec_n0("n0c", True)):
        f()
        out()
    out(f"RESULTADO: {'TODAS AS CONFERENCIAS PASSARAM' if not fails else str(len(fails)) + ' FALHA(S)'}")
    with open(OUT, "w") as fh:
        fh.write("\n".join(lines_out) + "\n")
    print("\n".join(lines_out))
    return 0 if not fails else 1


if __name__ == "__main__":
    sys.exit(main())
