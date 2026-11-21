#!/usr/bin/env bash
# Pendencia 1 do handoff_cap7 §8: bug de cache do VCS (corrigido em 6a1de59).
# Rodadas limpas e testes negativos, sempre em copias do HEAD (git archive) fora do repo.
# Nada versionado e escrito: os builds nascem em $S/<etapa>/hw/.../build.
#
# Uso:  S=<dir de trabalho fora do repo> bash cache_vcs_rodadas.sh <etapa>
#   etapas: fe_rerun soc_rerun n1 n2 n0 n0c
#   fe_rerun  regressao + cobertura limpas de hw/af/frontend no HEAD
#   soc_rerun regressao limpa de hw/af_soc_v18 no HEAD
#   n1        RTL v18 + afib_params.h v17b (942D22C3) no DPI: espera 0/57 por TP23
#   n2        afib_params.h com AFIB_B_FC -1991 -> -1990, hash mantido: espera 12 PASS / 45 FAIL (CP8)
#   n0        Makefile pre-fix (6a1de59^): build v17b, troca para svh v18, regress: espera 0/57 (TP23)
#   n0c       controle do n0 com o Makefile do HEAD: espera 57/57
# Nunca usa `make clean` (Makefile:128 apaga *.log no diretorio-fonte).
set -u -o pipefail

R=${R:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}
S=${S:?defina S (diretorio de trabalho fora do repo)}
PY=${PY:-$HOME/.conda/envs/spyder-env/bin/python}
CV=$R/ml/af/target_hw/src/tb_vectors
V17B=$R/doc/ml_spec/analises/v17b_reexport
JOBS=${JOBS:-8}

copia() {  # copia limpa do HEAD (sem build/ nem ignorados) em $S/$1
  rm -rf "$S/$1"; mkdir -p "$S/$1"
  git -C "$R" archive HEAD hw/af/frontend hw/af_soc_v18 | tar -x -C "$S/$1"
  git -C "$R" rev-parse HEAD > "$S/$1/HEAD.txt"
}

etapa=${1:?etapa}
case "$etapa" in
  fe_rerun)
    copia fe_rerun; cd "$S/fe_rerun/hw/af/frontend"
    make regress cov PYTHON="$PY" CLIN_VEC_DIR="$CV" JOBS="$JOBS" ;;
  soc_rerun)
    copia soc_rerun; cd "$S/soc_rerun/hw/af_soc_v18"
    make regress PYTHON="$PY" CLIN_VEC_DIR="$CV" JOBS="$JOBS" ;;
  n1)
    copia n1; cd "$S/n1/hw/af/frontend"
    make vectors PYTHON="$PY"
    cp "$V17B/afib_params.h" build/gen/afib_params.h    # mais novo que o svh: o make nao regenera
    grep -n AFIB_PARAM_HASH32 build/gen/afib_params.h
    make regress COV=0 PYTHON="$PY" CLIN_VEC_DIR="$CV" JOBS="$JOBS" ;;
  n2)
    copia n2; cd "$S/n2/hw/af/frontend"
    make vectors PYTHON="$PY"
    sed -i 's/^static const int32_t AFIB_B_FC = -1991;$/static const int32_t AFIB_B_FC = -1990;/' build/gen/afib_params.h
    [ "$(grep -c '^static const int32_t AFIB_B_FC = -1990;$' build/gen/afib_params.h)" = 1 ] || { echo "n2: sed falhou"; exit 2; }
    grep -n 'AFIB_B_FC\|AFIB_PARAM_HASH32' build/gen/afib_params.h
    make regress COV=0 PYTHON="$PY" CLIN_VEC_DIR="$CV" JOBS="$JOBS" ;;
  n0|n0c)
    copia "$etapa"; cd "$S/$etapa/hw/af/frontend"
    [ "$etapa" = n0 ] && git -C "$R" show 6a1de59^:hw/af/frontend/Makefile > Makefile
    grep -c 'rm -rf $(BUILD)/csrc' Makefile || true
    cp "$V17B/afib_params.svh" rtl/afib_params.svh
    make comp COV=0 PYTHON="$PY"
    grep -n AFIB_PARAM_HASH32 build/gen/afib_params.h
    sleep 2
    git -C "$R" show HEAD:hw/af/frontend/rtl/afib_params.svh > rtl/afib_params.svh   # v18, mtime novo
    make regress COV=0 PYTHON="$PY" CLIN_VEC_DIR="$CV" JOBS="$JOBS"
    grep -n AFIB_PARAM_HASH32 build/gen/afib_params.h ;;
  *) echo "etapa desconhecida: $etapa"; exit 2 ;;
esac
