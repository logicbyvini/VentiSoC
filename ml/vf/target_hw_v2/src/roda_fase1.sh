#!/usr/bin/env bash
# Item 15 (E8 → E9): roda as 15 rodadas densas e depois os 105 fine-tunes da poda (regra do PROTOCOLO §12.1/§12.3:
# T105 = 6,94 h de relógio ≤ 10 h → 105). Sequencial, 8 threads por rodada (como no cronômetro).
# Retoma: pula a rodada que já tem resumo.json. Para na primeira falha. Nunca lê o teste.
# Uso (a partir de ml/vf/target_hw_v2/): nohup setsid bash src/roda_fase1.sh > logs/fase1/roda_fase1.log 2>&1 &
# (retomada da E9, 2026-11-22: log em logs/fase2/roda_fase2.log, para preservar o log da 1ª execução)
set -euo pipefail
cd "$(dirname "$0")/.."
PY=(conda run --no-capture-output -n spyder-env python -W ignore)
mkdir -p logs/fase1 logs/fase2
echo "inicio E8: $(date -Iseconds)"
for s in 0 1 2; do
  for k in 0 1 2 3 4; do
    [[ -f results/fase1/denso_f${k}_s${s}/resumo.json ]] && { echo "pula denso f$k s$s"; continue; }
    "${PY[@]}" src/train.py --val fold$k --seed $s > logs/fase1/denso_f${k}_s${s}.log 2>&1
    tail -1 logs/fase1/denso_f${k}_s${s}.log
  done
done
echo "fim E8 / inicio E9: $(date -Iseconds)"
for s in 0 1 2; do
  for k in 0 1 2 3 4; do
    # lista literal (PROTOCOLO §8, l. 138; src/prune.py:33); sem printf, que depende da locale (pt_BR: vírgula decimal)
    for rr in 1.00 0.75 0.50 0.40 0.30 0.25 0.20; do
      [[ -f results/fase2/poda_r${rr}_f${k}_s${s}/resumo.json ]] && { echo "pula poda r$rr f$k s$s"; continue; }
      "${PY[@]}" src/prune.py --val fold$k --seed $s --r $rr > logs/fase2/poda_r${rr}_f${k}_s${s}.log 2>&1
      tail -1 logs/fase2/poda_r${rr}_f${k}_s${s}.log
    done
  done
done
echo "fim E9: $(date -Iseconds)"
