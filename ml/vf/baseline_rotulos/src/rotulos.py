"""
Rótulo por janela para a revalidação de baseline e baseline_leakage (item 16 da FV).

O rótulo "corrigido" é a definição de classes do Phukan et al. (2025) aplicada às
anotações, e não o protocolo da target_hw_v2:
  classe 0 (VT/VF): janela inteira dentro da união de
      - colchetes '[' ... ']' do CUDB, e
      - trechos de ritmo anotados no aux_note como (VT, (VF, (VFL ou (VFIB,
        regra aplicada igualmente a todos os registros (CUDB e MITDB);
  classe 1 (Normal): janela inteira dentro de um trecho (N da MITDB;
  classe 2 (Ruído): registros NSTDB bw e ma (sem anotação; todas as janelas).
Janelas parciais, sem rótulo, em outro ritmo (B, T, ...) e trechos (N do CUDB ficam
fora (D16-1). Índices na frequência nativa de cada base (MITDB/NSTDB a 360 Hz não são
reamostrados nos baselines; achado A5, mantido de propósito por fidelidade).

vf_mask_colchetes() é cópia de vf_mask() de ml/vf/target_hw_v2/src/audit_old_labels.py
(sha256 ab8518c98967f24247b5c2bf619ee823a5a8148c2bf4244db60bea729cbe9f91), com o
diretório como argumento. Nada é importado de target_hw_v2.

Rótulos:
  original           rótulo constante por registro (como os scripts antigos)
  corrigido          rótulo pela regra acima; janelas sem classe saem
  original_filtrado  rótulo constante, só nas janelas que 'corrigido' mantém
"""
from pathlib import Path

import numpy as np
import wfdb

RAW = Path(__file__).resolve().parent.parent / "data" / "raw"
ROTULOS = ("original", "corrigido", "original_filtrado")
AUX_CLASSE0 = ("(VT", "(VF", "(VFL", "(VFIB")


def _aux(x):
    return x.replace("\x00", "").strip()


def vf_mask_colchetes(base, rec):
    h = wfdb.rdheader(str(RAW / base / rec))
    ann = wfdb.rdann(str(RAW / base / rec), "atr")
    m = np.zeros(h.sig_len, dtype=bool)
    start = None
    for s, sym in zip(ann.sample, ann.symbol):
        if sym == "[":
            start = s
        elif sym == "]" and start is not None:
            m[start:s] = True
            start = None
    if start is not None:
        m[start:] = True
    return m


def trechos_ritmo(base, rec):
    """Vetor de strings com o ritmo vigente por amostra ('' antes da 1a anotação).
    Só anotações '+' (mudança de ritmo); aux_note de outros símbolos ('~' no cu02)
    não define ritmo."""
    h = wfdb.rdheader(str(RAW / base / rec))
    ann = wfdb.rdann(str(RAW / base / rec), "atr")
    r = np.full(h.sig_len, "", dtype=object)
    ev = [(int(s), _aux(x)) for s, sy, x in zip(ann.sample, ann.symbol, ann.aux_note)
          if sy == "+" and _aux(x).startswith("(")]
    for i, (s, x) in enumerate(ev):
        fim = ev[i + 1][0] if i + 1 < len(ev) else h.sig_len
        r[s:fim] = x
    return r


class Rotulador:
    """rotular(start, win) -> (classe ou None, origem/motivo)."""

    def __init__(self, base, rec, rotulo_original):
        self.base, self.rec, self.orig = base, rec, rotulo_original
        if base == "nstdb":
            return
        ritmo = self.ritmo = trechos_ritmo(base, rec)
        self.aux0 = np.isin(ritmo, AUX_CLASSE0)
        self.n = ritmo == "(N"
        self.col = vf_mask_colchetes(base, rec) if base == "cudb" else np.zeros(len(ritmo), bool)
        self.rotulado = ritmo != ""

    def rotular(self, s, win):
        if self.base == "nstdb":
            return 2, "nstdb"
        sl = slice(s, s + win)
        col, aux0 = self.col[sl], self.aux0[sl]
        c0 = col | aux0
        if c0.all():
            if col.all() and not aux0.any():
                return 0, "colchete"
            if aux0.all() and not col.any():
                return 0, "aux_" + "_".join(sorted(x.strip("(") for x in set(self.ritmo[sl])))
            return 0, "colchete+aux"
        if self.base == "mitdb" and self.n[sl].all():
            return 1, "aux_N"
        if c0.any():
            return None, "parcial_classe0"
        if self.base == "cudb" and self.n[sl].all():
            return None, "cudb_N_excluido"
        if not self.rotulado[sl].all():
            return None, "sem_rotulo"
        return None, "outro_ritmo"


def carregar_sinal_local(base, rec, num_samples):
    """Equivalente local de wfdb.rdrecord(rec, pn_dir=base, sampto=min(num_samples, sig_len)):
    os arquivos em data/raw foram conferidos contra o SHA256SUMS.txt da PhysioNet."""
    h = wfdb.rdheader(str(RAW / base / rec))
    amostras = min(num_samples, h.sig_len)
    record = wfdb.rdrecord(str(RAW / base / rec), sampfrom=0, sampto=amostras)
    return np.nan_to_num(record.p_signal[:, 0], nan=0.0)


def decidir(rotulo, rotulador, s, win):
    """Classe final da janela para o rótulo pedido, e a origem/motivo do corrigido."""
    c, origem = rotulador.rotular(s, win)
    if rotulo == "original":
        return rotulador.orig, origem
    if c is None:
        return None, origem
    if rotulo == "corrigido":
        return c, origem
    return rotulador.orig, origem  # original_filtrado


def fixar_sementes(seed):
    import os
    import random
    import tensorflow as tf
    os.environ["PYTHONHASHSEED"] = str(seed)
    random.seed(seed)
    np.random.seed(seed)
    tf.random.set_seed(seed)
    tf.keras.utils.set_random_seed(seed)  # Python, NumPy, TF e o gerador do Keras (shuffle do fit)
    tf.config.experimental.enable_op_determinism()


def versoes():
    import platform
    import sys
    import tensorflow as tf
    import sklearn
    import scipy
    return {"python": sys.version.split()[0], "tensorflow": tf.__version__,
            "numpy": np.__version__, "scipy": scipy.__version__, "sklearn": sklearn.__version__,
            "wfdb": wfdb.__version__, "plataforma": platform.platform()}


def recusar_sobrescrever(*paths):
    for p in paths:
        if Path(p).exists():
            raise SystemExit(f"[ERRO] {p} já existe; os scripts não sobrescrevem saídas.")


CAMPOS_JANELA = ("conjunto", "base", "registro", "inicio", "rotulo_original", "classe", "origem")


def gravar_janelas(meta, path):
    import csv
    Path(path).parent.mkdir(parents=True, exist_ok=True)
    with open(path, "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=CAMPOS_JANELA)
        w.writeheader()
        for m in meta:
            w.writerow({k: ("" if m[k] is None else m[k]) for k in CAMPOS_JANELA})


def recall_por_registro(registros, y_true, y_pred):
    """Recall da classe verdadeira em cada registro de teste (cada registro tem uma só classe)."""
    registros = np.asarray(registros)
    out = {}
    for r in dict.fromkeys(registros):
        m = registros == r
        out[str(r)] = {"classe": int(np.bincount(y_true[m]).argmax()), "n": int(m.sum()),
                       "recall": float((y_pred[m] == y_true[m]).mean())}
    return out


def gravar_resultado(out_dir, args, y_true, y_pred, cm, history, registros_teste):
    import json
    from sklearn.metrics import accuracy_score, f1_score, recall_score, precision_score
    res = {
        "args": vars(args), "versoes": versoes(),
        "suporte": np.bincount(y_true, minlength=3).tolist(),
        "acuracia": float(accuracy_score(y_true, y_pred)),
        "f1_macro": float(f1_score(y_true, y_pred, labels=[0, 1, 2], average="macro", zero_division=0)),
        "recall": recall_score(y_true, y_pred, labels=[0, 1, 2], average=None, zero_division=0).tolist(),
        "precisao": precision_score(y_true, y_pred, labels=[0, 1, 2], average=None, zero_division=0).tolist(),
        "matriz_confusao": cm.tolist(),
        "recall_por_registro_teste": recall_por_registro(registros_teste, y_true, y_pred),
        "history": {k: [float(x) for x in v] for k, v in history.items()},
    }
    with open(Path(out_dir) / "resultado.json", "w") as f:
        json.dump(res, f, indent=1)
