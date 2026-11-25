#!/usr/bin/env bash
# Teste dirigido afib_acc_witness (pendencia 3 do handoff_cap7 §8): as 9 testemunhas conv2 TOP5/LOW5 do v18
# no RTL, em copia git archive do HEAD fora do repo, com build e banco de cobertura proprios
# (nada entra na regressao de 57 nem no numero de 95,25 %).
# Uso: S=<dir fora do repo> [OVERLAY=1] bash acc_witness_rodada.sh <frontend|af_soc_v18>
#   OVERLAY=1 copia por cima afib_tests.sv e gen_acc_witness_vectors.py da arvore de trabalho (antes do commit).
set -u -o pipefail
R=${R:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}
S=${S:?defina S}
PY=${PY:-$HOME/.conda/envs/spyder-env/bin/python}
WIT=$R/doc/ml_spec/evidencias/prove_acc/v18_4EBF3FF6_witness.json
case "${1:?arvore}" in frontend) T=hw/af/frontend ;; af_soc_v18) T=hw/af_soc_v18 ;; *) exit 2 ;; esac
D=$S/$1; rm -rf "$D"; mkdir -p "$D"
git -C "$R" archive HEAD "$T" | tar -x -C "$D"; git -C "$R" rev-parse HEAD > "$D/HEAD.txt"
if [ "${OVERLAY:-0}" = 1 ]; then
  cp "$R/$T/tb/test/afib_tests.sv" "$D/$T/tb/test/"; cp "$R/$T/tb/scripts/gen_acc_witness_vectors.py" "$D/$T/tb/scripts/"
fi
cd "$D/$T"
make vectors comp PYTHON="$PY" > "$D/comp_stdout.log" 2>&1 || { echo "comp falhou"; exit 1; }
"$PY" -B tb/scripts/gen_acc_witness_vectors.py --svh rtl/afib_params.svh --golden afib_export_ext \
  --witness "$WIT" --out "$PWD/build/acc_witness_vectors" | tee "$D/gen_witness.log"; [ "${PIPESTATUS[0]}" = 0 ] || exit 1
make sim TEST=afib_acc_witness SEED=1 VEC_DIR="$PWD/build/acc_witness_vectors" > "$D/sim_stdout.log" 2>&1
make cov PYTHON="$PY" > "$D/cov_stdout.log" 2>&1
S_LOG=build/run/afib_acc_witness_1/sim.log
echo "== $1 ($(cat "$D/HEAD.txt"))"
grep -E "TP23|ACCW|TEST PASSED|TEST FAILED|windows pass|CP[0-9] compared|UVM_(ERROR|FATAL) :" "$S_LOG"
grep -E "^conv2 +auto_ACC_(LOW5|TOP5)|^conv2 +auto_ACC" build/urgReport_raw/grpinfo.txt | sort -u
grep -A2 "Total Groups Coverage Summary" build/urgReport_raw/dashboard.txt | tail -1
grep "WAIVERS GUARD" "$D/cov_stdout.log"
