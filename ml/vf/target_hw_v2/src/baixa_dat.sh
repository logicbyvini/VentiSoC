#!/usr/bin/env bash
# Item 15 (E2): baixa os .dat dos registros que já têm .hea em data/raw/<base>/ e confere cada um
# contra o SHA256SUMS.txt da PhysioNet já presente na pasta (baixado na Fase 0).
# Uso: bash src/baixa_dat.sh   (a partir de ml/vf/target_hw_v2/)
# Saída: data/raw/<base>/*.dat (fora do git); log em logs/fase0b/baixa_dat.log.
# Não sobrescreve um .dat que já confere; um .dat que não confere é apagado e o script sai com 1.
set -euo pipefail
cd "$(dirname "$0")/.."
LOG=logs/fase0b/baixa_dat.log
mkdir -p logs/fase0b
exec > >(tee "$LOG") 2>&1
echo "inicio: $(date -Iseconds)"
falhas=0; n=0
for db in vfdb cudb mitdb nstdb; do
  dir=data/raw/$db
  for hea in "$dir"/*.hea; do
    rec=$(basename "$hea" .hea)
    dat="$dir/$rec.dat"
    esperado=$(awk -v f="$rec.dat" '$2==f{print $1}' "$dir/SHA256SUMS.txt")
    if [[ -z "$esperado" ]]; then echo "SEM HASH: $db/$rec.dat"; falhas=$((falhas+1)); continue; fi
    if [[ ! -s "$dat" ]]; then
      # -L: /files/ responde 302 para S3 (sem -L grava arquivo vazio)
      curl -sS -L --fail --retry 3 -o "$dat" "https://physionet.org/files/$db/1.0.0/$rec.dat"
    fi
    obtido=$(sha256sum "$dat" | awk '{print $1}')
    n=$((n+1))
    if [[ "$obtido" == "$esperado" ]]; then
      echo "OK   $db/$rec.dat $obtido"
    else
      echo "FALHA $db/$rec.dat obtido=$obtido esperado=$esperado"; rm -f "$dat"; falhas=$((falhas+1))
    fi
  done
done
echo "conferidos: $n; falhas: $falhas"
echo "fim: $(date -Iseconds)"
[[ $falhas -eq 0 ]]
