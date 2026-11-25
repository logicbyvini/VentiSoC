#!/usr/bin/env python3
"""Somente leitura. Reconcilia ciclos por janela: spec (sched_model.py) x GLS do back-end (tb_gls.sv).
Carrega ml/af/target_hw/src/afib_export_ext/sched_model.py com runpy (run_name != '__main__': não executa main,
não grava bytecode do arquivo-alvo) e mede, com o mesmo modelo:
  - total (definição do spec), latência de fim de janela (definição do spec: após o processamento da última amostra);
  - 'busy' da última amostra (processamento disparado pela amostra 1500);
  - latência no ponto de medição do GLS (fim do envio do último byte -> TX_OUT) = busy_último + eow.
Contagens de ciclo independem dos valores dos pesos (escalonamento orientado a eventos)."""
import runpy, sys
from pathlib import Path
import numpy as np
sys.dont_write_bytecode = True
REPO = Path(__file__).resolve().parents[3]
M = runpy.run_path(str(REPO / "ml/af/target_hw/src/afib_export_ext/sched_model.py"), run_name="sched_model_lib")
rng = np.random.default_rng(0)
P = M["rand_params"](rng)
xq = rng.integers(-128, 128, 1500)
r, pred, acc, busy, eow = M["run_window"](xq, P)
print(f"spec_total={r.cyc} spec_eow={eow} busy_ultima_amostra={busy[-1]} "
      f"envio_spec={r.cyc - eow} latencia_no_ponto_GLS={busy[-1] + eow}")
