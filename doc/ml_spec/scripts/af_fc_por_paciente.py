"""Frequência cardíaca (FC) por paciente e por classe nas janelas da FA (somente leitura).

Reproduz a seleção de janelas de ml/af/target_hw/src/dsp_pipeline.py
(`extract_windows_from_records`: janelas de 25 s sem sobreposição, 100 % `(AFIB` ou
100 % `(N`, limite por `np.linspace` de 800 por classe e paciente; 1000 no teste) e
conta, em cada janela, os batimentos da anotação QRS de referência da AFDB
(`.qrs`, lida da PhysioNet via `pn_dir='afdb'`, sem gravar em disco).
FC da janela = nº de QRS × 60 / 25 (bpm). Saída: mediana e quartis por paciente e classe.
Não aplica o filtro de NaN/std do pipeline (só afeta poucas janelas).
Uso: python doc/ml_spec/scripts/af_fc_por_paciente.py > doc/ml_spec/dados/af_fc_por_paciente.csv
"""
import os, sys
import numpy as np
import wfdb

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
sys.path.insert(0, os.path.join(ROOT, "ml", "af", "target_hw", "src"))
import dsp_pipeline as dp  # noqa: E402  (só constantes de divisão)

BASE = os.path.join(ROOT, "ml", "af", "target_hw", "data", "afdb-1.0.0")
WIN_SEC = 25


def windows(rec, cap):
    hdr = wfdb.rdheader(os.path.join(BASE, rec))
    ann = wfdb.rdann(os.path.join(BASE, rec), "atr")
    n, fs = hdr.sig_len, hdr.fs
    step = int(WIN_SEC * fs)
    rm = np.full(n, -1, np.int8)
    cur, last = -1, 0
    for s, note in zip(ann.sample, ann.aux_note):
        note = note.strip("\x00").strip()
        if note:
            rm[last:s] = cur
            cur = 1 if note.startswith("(AFIB") else (0 if note.startswith("(N") else -1)
            last = s
    rm[last:] = cur
    st = {0: [], 1: []}
    for i in range(0, n - step, step):
        w = rm[i:i + step]
        if np.all(w == 1):
            st[1].append(i)
        elif np.all(w == 0):
            st[0].append(i)
    for c in (0, 1):
        if len(st[c]) > cap:
            idx = np.linspace(0, len(st[c]) - 1, cap, dtype=int)
            st[c] = [st[c][k] for k in idx]
    return st, step


def main():
    print("registro,conjunto,classe,n_janelas,fc_mediana,fc_q1,fc_q3")
    for rec in dp.VALID_AFDB_RECORDS:
        grp = "teste" if rec in dp.TEST_RECORDS else ("validacao" if rec in dp.VAL_RECORDS else "treino")
        cap = 1000 if grp == "teste" else 800
        st, step = windows(rec, cap)
        q = wfdb.rdann(rec, "qrs", pn_dir="afdb").sample
        for c, nome in ((0, "Normal"), (1, "FA")):
            if not st[c]:
                print(f"{rec},{grp},{nome},0,,,")
                continue
            hr = np.array([((q >= i) & (q < i + step)).sum() * 60 / WIN_SEC for i in st[c]])
            print(f"{rec},{grp},{nome},{len(hr)},{np.median(hr):.0f},{np.percentile(hr,25):.0f},{np.percentile(hr,75):.0f}")
        sys.stdout.flush()


if __name__ == "__main__":
    main()
