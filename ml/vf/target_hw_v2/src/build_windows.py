#!/usr/bin/env python3
"""Item 15 (E5): constrói as janelas do split_v2 (PROTOCOLO §4, §4.3 e §12.1).

Por grupo (teste, fold0..fold4) e passo (500 e 1000 nas dobras; 1000 no teste):
  - posições de window_counts_v2.posicoes() (guarda de 2 s, 10 s de histórico, D1, D2);
  - sinal: canal 0, registro inteiro; MITDB/NSTDB 360 → 250 Hz com resample_poly(25, 36);
  - trecho [s − 2500, s + 1000) → (classe 2: + ruído) → Butterworth 0,5–25 Hz causal (sosfilt) →
    últimas 1000 → (x − mediana)/IQR → 5·tanh(x/5); IQR < 1e-4 ou NaN → descartada (contada);
  - classe 2: 25 % das posições não-FV de cada sujeito, sorteadas por (grupo, passo, sujeito); tipo
    U{bw, em, ma, gauss}; trecho de 14 s sorteado no bloco NSTDB do grupo (6 blocos contíguos por
    registro, ordem teste, fold0..fold4); SNR U[−6, 0] dB medida no sinal filtrado (4 s finais);
  - VT (D1): só no grupo de teste, passo 1000, rótulo 3 (nunca entra no treino nem na seleção).
Rótulos: 0 não-FV, 1 FV, 2 ruído, 3 VT.
Saída: data/cache/windows_split_v2_<grupo>_p<passo>.npz (não sobrescreve), MANIFEST.sha256 (acrescenta),
       results/contagens_v2.json (contagens e hash do conteúdo de cada arquivo).
Uso: python src/build_windows.py            (constrói tudo)
     python src/build_windows.py --determinismo test 1000   (reconstrói em memória e compara o hash)
"""
import hashlib
import json
import sys
import zlib
from collections import Counter
from pathlib import Path

import numpy as np
import wfdb
from scipy.signal import butter, resample_poly, sosfilt

sys.path.insert(0, str(Path(__file__).resolve().parent))
from window_counts_v2 import FS, HIST, RAW, WIN, posicoes  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
CACHE = ROOT / "data" / "cache"
MANIFEST = ROOT / "MANIFEST.sha256"
COUNTS = ROOT / "results" / "contagens_v2.json"
SEED = 20261121
GROUPS = ["test", "fold0", "fold1", "fold2", "fold3", "fold4"]
NOISE_TYPES = ["bw", "em", "ma", "gauss"]
SOS = butter(4, [0.5, 25], btype="bandpass", fs=FS, output="sos")
SEGLEN = HIST + WIN  # 3500 amostras = 14 s


def ler_sinal(db, rec):
    x = wfdb.rdrecord(str(RAW / db / rec), channels=[0]).p_signal[:, 0].astype(np.float64)
    if db in ("mitdb", "nstdb"):
        x = resample_poly(x, 25, 36)
    return x


def blocos_nstdb():
    out = {}
    for r in ("bw", "em", "ma"):
        x = ler_sinal("nstdb", r)
        n = len(x) // len(GROUPS)
        out[r] = [x[i * n:(i + 1) * n] for i in range(len(GROUPS))]
    return out


def normaliza(xf):
    if not np.all(np.isfinite(xf)):
        return None, "nan"
    q1, med, q3 = np.percentile(xf, [25, 50, 75])
    iqr = q3 - q1
    if not np.isfinite(iqr) or iqr < 1e-4:
        return None, "iqr"
    return (5.0 * np.tanh(((xf - med) / iqr) / 5.0)).astype(np.float32), None


def conteudo_sha(d):
    h = hashlib.sha256()
    for k in sorted(d):
        a = np.ascontiguousarray(d[k])
        h.update(k.encode()); h.update(str(a.dtype).encode()); h.update(str(a.shape).encode()); h.update(a.tobytes())
    return h.hexdigest()


def constroi(split, gi, passo, nst):
    g = GROUPS[gi]
    grp = split["test"] if g == "test" else next(f for f in split["folds"] if f["name"] == g)
    por_sujeito = {}
    for r in grp["records"]:
        db, rec = r.split("/")
        subj = "mitdb_201_202" if (db == "mitdb" and rec in ("201", "202")) else f"{db}_{rec}"
        por_sujeito.setdefault(subj, []).append((db, rec))
    X, y, S, D, R, P, NT, SNR = [], [], [], [], [], [], [], []
    desc = Counter()
    for subj in sorted(por_sujeito):
        rng = np.random.default_rng([SEED, gi, passo, zlib.crc32(subj.encode())])
        itens = []
        for db, rec in por_sujeito[subj]:
            pos = posicoes(db, rec, passo)
            itens += [(db, rec, s, 1) for s in pos["vf"]]
            itens += [(db, rec, s, 0) for s in pos["nonvf"]]
            if g == "test" and passo == 1000:
                itens += [(db, rec, s, 3) for s in pos["vt"]]
        idx0 = [i for i, it in enumerate(itens) if it[3] == 0]
        n_ruido = int(round(0.25 * len(idx0)))
        ruido = set(rng.choice(idx0, size=n_ruido, replace=False).tolist()) if n_ruido else set()
        sinais = {}
        for i, (db, rec, s, lab) in enumerate(itens):
            if (db, rec) not in sinais:
                sinais[(db, rec)] = ler_sinal(db, rec)
            seg = sinais[(db, rec)][s - HIST:s + WIN]
            assert len(seg) == SEGLEN, (db, rec, s)
            nt, snr = "", np.nan
            if i in ruido:
                lab = 2
                nt = NOISE_TYPES[rng.integers(len(NOISE_TYPES))]
                snr = float(rng.uniform(-6.0, 0.0))
                if nt == "gauss":
                    nz = rng.standard_normal(SEGLEN)
                else:
                    bl = nst[nt][gi]
                    off = int(rng.integers(0, len(bl) - SEGLEN + 1))
                    nz = bl[off:off + SEGLEN]
                cf, nf = sosfilt(SOS, seg)[-WIN:], sosfilt(SOS, nz)[-WIN:]
                pc, pn = np.mean(cf ** 2), np.mean(nf ** 2)
                if not (np.isfinite(pc) and np.isfinite(pn) and pn > 0):
                    desc[("ruido_invalido", lab)] += 1
                    continue
                seg = seg + np.sqrt(pc / (pn * 10 ** (snr / 10))) * nz
            xn, motivo = normaliza(sosfilt(SOS, seg)[-WIN:])
            if xn is None:
                desc[(motivo, lab)] += 1
                continue
            X.append(xn); y.append(lab); S.append(subj); D.append(db); R.append(rec); P.append(s)
            NT.append(nt); SNR.append(snr)
    d = {"X": np.stack(X) if X else np.zeros((0, WIN), np.float32), "y": np.array(y, np.int8),
         "subject": np.array(S), "db": np.array(D), "record": np.array(R), "start": np.array(P, np.int32),
         "noise_type": np.array(NT), "snr_db": np.array(SNR, np.float32)}
    return d, desc


def resumo(d, desc):
    out = {"n": int(len(d["y"])), "por_classe": {}, "por_classe_base": {}, "descartes": {}}
    for c in (0, 1, 2, 3):
        out["por_classe"][str(c)] = int((d["y"] == c).sum())
        out["por_classe_base"][str(c)] = {db: int(((d["y"] == c) & (d["db"] == db)).sum()) for db in ("vfdb", "cudb", "mitdb")}
    out["sujeitos_com_FV"] = sorted(set(d["subject"][d["y"] == 1].tolist()))
    m2 = d["y"] == 2
    out["ruido_tipo"] = dict(Counter(d["noise_type"][m2].tolist()))
    out["snr_db_min_max"] = [float(d["snr_db"][m2].min()), float(d["snr_db"][m2].max())] if m2.any() else []
    out["descartes"] = {f"{k[0]}_classe{k[1]}": v for k, v in sorted(desc.items())}
    return out


def main():
    split = json.load(open(ROOT / "data" / "split_v2.json"))
    nst = blocos_nstdb()
    if len(sys.argv) == 4 and sys.argv[1] == "--determinismo":
        g, passo = sys.argv[2], int(sys.argv[3])
        d, _ = constroi(split, GROUPS.index(g), passo, nst)
        ref = json.load(open(COUNTS))[f"{g}_p{passo}"]["conteudo_sha256"]
        novo = conteudo_sha(d)
        print(f"{g} p{passo}: gravado {ref}\n{'':>{len(g) + 6}}reconstruído {novo}\nresultado: {'IGUAL' if novo == ref else 'DIFERENTE'}")
        sys.exit(0 if novo == ref else 1)
    if COUNTS.exists():
        sys.exit(f"{COUNTS} já existe; não sobrescrevo.")
    CACHE.mkdir(parents=True, exist_ok=True)
    counts = {"split": "split_v2", "seed": SEED, "nstdb_bloco_amostras": len(nst["bw"][0])}
    for gi, g in enumerate(GROUPS):
        for passo in ((1000,) if g == "test" else (500, 1000)):
            f = CACHE / f"windows_split_v2_{g}_p{passo}.npz"
            if f.exists():
                sys.exit(f"{f} já existe; não sobrescrevo.")
            d, desc = constroi(split, gi, passo, nst)
            np.savez(f, **d)
            sha = hashlib.sha256(f.read_bytes()).hexdigest()
            with open(MANIFEST, "a") as m:
                m.write(f"{sha}  {f.relative_to(ROOT)}\n")
            counts[f"{g}_p{passo}"] = resumo(d, desc) | {"conteudo_sha256": conteudo_sha(d)}
            print(g, passo, counts[f"{g}_p{passo}"]["por_classe"], counts[f"{g}_p{passo}"]["descartes"], flush=True)
    COUNTS.parent.mkdir(parents=True, exist_ok=True)
    json.dump(counts, open(COUNTS, "w"), indent=1, ensure_ascii=False)


if __name__ == "__main__":
    main()
