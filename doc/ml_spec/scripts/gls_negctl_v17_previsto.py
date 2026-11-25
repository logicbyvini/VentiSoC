#!/usr/bin/env python3
"""Somente leitura. Prevê, pelo modelo bit-true, o controle negativo do GLS
(netlist v17 x vetores v18) e confere a previsão contra o log real.

O que confere:
  1. O hash recalculado (afib_golden.params_hash) de cada svh bate com o
     AFIB_PARAM_HASH32 declarado nele.
  2. O logit bit-true v18 de cada janela bate com o "logit" do manifest.json.
  3. Para cada uma das janelas do GLS: decisão prevista do v17 (acc_fc >= 0 com
     os parâmetros v17 sobre o in.hex v18) == "pred" esperado do v18 -> PASS
     previsto, senão FAIL previsto; compara com o PASS/FAIL do log real do
     controle negativo, janela a janela.
  4. Conta em quantas janelas o logit v17 difere do logit v18.
  Nenhuma contagem esperada é fixada aqui: todas saem do cálculo, e a única
  referência externa é o log real.

Entradas (relativas à raiz do repositório):
  doc/ml_spec/analises/v17_reexport/afib_params.svh         parâmetros v17 (772D2AC1)
  hw/af/frontend/rtl/afib_params.svh                        parâmetros v18 (4EBF3FF6)
  ml/af/target_hw/src/tb_vectors/manifest.json, win_*/in.hex vetores do GLS
  hw/af/frontend/afib_export_ext/afib_golden.py             modelo bit-true
  hw/af/frontend/tb/scripts/gen_tb_vectors.py               parse_svh
  doc/ml_spec/evidencias/backend_v18/ctrl_netlist_v17_vetores_v18_zd_sim.log  log real

Saída: stdout, determinística (sem data, sem caminho absoluto; sha256 de cada
entrada no topo). Uso, a partir da raiz do repositório:
  python3 -I doc/ml_spec/scripts/gls_negctl_v17_previsto.py \
      > doc/ml_spec/evidencias/gls_negctl_v17_previsto.txt
Sai com código 1 se qualquer conferência falhar.
"""
import hashlib
import json
import re
import sys
from pathlib import Path

sys.dont_write_bytecode = True  # não grava __pycache__ na árvore ao importar

ROOT = Path(__file__).resolve().parents[3]
SVH17 = "doc/ml_spec/analises/v17_reexport/afib_params.svh"
SVH18 = "hw/af/frontend/rtl/afib_params.svh"
VEC = "ml/af/target_hw/src/tb_vectors"
GOLDEN = "hw/af/frontend/afib_export_ext/afib_golden.py"
GEN = "hw/af/frontend/tb/scripts/gen_tb_vectors.py"
LOG = "doc/ml_spec/evidencias/backend_v18/ctrl_netlist_v17_vetores_v18_zd_sim.log"
SELF = "doc/ml_spec/scripts/gls_negctl_v17_previsto.py"

sys.path.insert(0, str(ROOT / Path(GOLDEN).parent))
sys.path.insert(0, str(ROOT / Path(GEN).parent))
import numpy as np  # noqa: E402
import afib_golden as ag  # noqa: E402
from gen_tb_vectors import parse_svh  # noqa: E402


def sha(rel):
    return hashlib.sha256((ROOT / rel).read_bytes()).hexdigest()


def read_in_hex(rel):
    vals = [int(l.split("//")[0], 16) for l in (ROOT / rel).read_text().splitlines() if l.split("//")[0].strip()]
    x = np.array(vals, dtype=np.int64)
    x[x > 127] -= 256
    return x


def main():
    errs = []
    man = json.loads((ROOT / VEC / "manifest.json").read_text())
    wins = man["windows"]
    in_files = [f"{VEC}/{w['window']}/in.hex" for w in wins]

    print("# gls_negctl_v17_previsto: previsão bit-true do controle negativo do GLS (netlist v17 x vetores v18)")
    print("# sha256 das entradas (caminhos relativos à raiz do repositório):")
    for rel in [SELF, SVH17, SVH18, GOLDEN, GEN, LOG, f"{VEC}/manifest.json"] + in_files:
        print(f"{sha(rel)}  {rel}")

    # 1. hashes dos parâmetros
    params = {}
    for tag, rel in (("v17", SVH17), ("v18", SVH18)):
        p, h_decl, _ = parse_svh(str(ROOT / rel))
        _, h_calc = ag.params_hash(p)
        ok = h_calc == h_decl
        print(f"# {tag}: AFIB_PARAM_HASH32 declarado {h_decl:08X}, recalculado {h_calc:08X} -> {'OK' if ok else 'ERRO'}")
        if not ok:
            errs.append(f"hash {tag}")
        params[tag] = p

    # 2. forward bit-true
    X = np.stack([read_in_hex(f) for f in in_files])
    a17 = ag.bit_true_forward(X, params["v17"])["acc_fc"]
    a18 = ag.bit_true_forward(X, params["v18"])["acc_fc"]

    # log real: uma janela é FAIL se tiver qualquer linha "GLS FAIL win_NNN"
    log_res, summary = {}, None
    for line in (ROOT / LOG).read_text(errors="replace").splitlines():
        m = re.match(r"GLS (PASS|FAIL) (win_\d{3})", line)
        if m:
            r, w = m.groups()
            log_res[w] = "FAIL" if (r == "FAIL" or log_res.get(w) == "FAIL") else "PASS"
        m = re.match(r"GLS SUMMARY: (\d+) windows, (\d+) PASS, (\d+) FAIL", line)
        if m:
            summary = tuple(int(g) for g in m.groups())

    print("# janela | tag | test_index | label | v18: logit pred | v17: logit pred | previsto | log | igual")
    n_pass = n_fail = n_div = n_logit_diff = n_manifest_err = 0
    for i, w in enumerate(wins):
        l17, l18 = int(a17[i]), int(a18[i])
        p17 = int(l17 >= 0)
        if l18 != w["logit"] or int(l18 >= 0) != w["pred"]:
            n_manifest_err += 1
        prev = "PASS" if p17 == w["pred"] else "FAIL"
        real = log_res.get(w["window"], "AUSENTE")
        same = prev == real
        n_pass += prev == "PASS"
        n_fail += prev == "FAIL"
        n_div += not same
        n_logit_diff += l17 != l18
        print(f"{w['window']} | {w['tag']:<8} | {w['test_index']:>5} | {w['label']:>2} | "
              f"{l18:+7d} {w['pred']} | {l17:+7d} {p17} | {prev} | {real} | {'sim' if same else 'NAO'}")

    log_pass = sum(v == "PASS" for v in log_res.values())
    log_fail = sum(v == "FAIL" for v in log_res.values())
    extra = sorted(set(log_res) - {w["window"] for w in wins})
    if n_manifest_err:
        errs.append(f"{n_manifest_err} logits v18 != manifest")
    if n_div:
        errs.append(f"{n_div} janelas previsto != log")
    if extra:
        errs.append(f"janelas no log fora do manifest: {extra}")
    if summary is None or summary != (len(log_res), log_pass, log_fail):
        errs.append(f"GLS SUMMARY do log {summary} != linhas do log {(len(log_res), log_pass, log_fail)}")

    print(f"# resumo: janelas {len(wins)}; logit v18 bit-true != manifest: {n_manifest_err}")
    print(f"# resumo: previsto {n_pass} PASS / {n_fail} FAIL; log {log_pass} PASS / {log_fail} FAIL "
          f"(GLS SUMMARY {summary}); janelas com previsto != log: {n_div}")
    print(f"# resumo: janelas com logit v17 != logit v18: {n_logit_diff}/{len(wins)}")
    print(f"# resultado: {'OK' if not errs else 'ERRO: ' + '; '.join(errs)}")
    return 1 if errs else 0


if __name__ == "__main__":
    sys.exit(main())
