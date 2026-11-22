#!/usr/bin/env bash
# Uso: src/roda_treinos.sh <rotulo>   (5 sementes x 2 modos; logs em logs/train/)
set -u
R=$1; PY=${PY:-$HOME/.conda/envs/spyder-env/bin/python}
cd "$(dirname "$0")/.."; mkdir -p logs/train
for s in 0 1 2 3 4; do
  $PY src/train.py --rotulo "$R" --seed $s > logs/train/strict_${R}_s$s.log 2>&1; echo "strict $R s$s rc=$?"
  $PY src/model_replicated.py --mode leakage --rotulo "$R" --seed $s > logs/train/leakage_${R}_s$s.log 2>&1; echo "leakage $R s$s rc=$?"
done
