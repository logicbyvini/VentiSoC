#!/usr/bin/env python3
"""Item 18: parâmetros e MACs por janela dos modelos de FV.

Modelos: baseline e baseline_leakage (Keras, .h5), target_hw antigo do TCC1
(denso 16/32/48 e podado 6/12/19, PyTorch) e target_hw_v2 (denso e podado,
referência). Os parâmetros são lidos dos pesos salvos; os MACs são calculados
das formas lidas e do comprimento de janela de cada modelo.

Convenções (as mesmas de ml/vf/target_hw_v2/src/train.py, função custo):
- parâmetros = treináveis: pesos e vieses de conv/densa + gamma e beta da BN
  (média e variância móveis da BN não contam);
- MACs = multiplicações de conv e densa por janela; BN, ativação e pooling
  não contam; conv com padding "same", MAC por posição de saída.

Uso (precisa de torch e h5py; o ambiente do projeto é o conda spyder-env):
    conda run -n spyder-env python -I doc/ml_spec/scripts/fv_parametros_macs.py
Saída: doc/ml_spec/dados/fv_parametros_macs.txt e .csv
"""
import csv
import hashlib
import sys
from pathlib import Path

import h5py
import torch

RAIZ = Path(__file__).resolve().parents[3]
VF = RAIZ / "ml" / "vf"
SAIDA = RAIZ / "doc" / "ml_spec" / "dados"
REF_V2 = (1875, 212457)  # mapa do TCC2: v2 podada

linhas = []      # (modelo, arquivo, sha256[:8], janela, canais, params, macs, nota)
log = []


def sha8(p):
    return hashlib.sha256(Path(p).read_bytes()).hexdigest()[:8]


# --------------------------------------------------------------- Keras (.h5)
def keras_h5(nome, arq, janela, nota):
    """Lê as formas dos kernels do .h5 e reconstrói os MACs de Conv1D(same)+MaxPool(3)."""
    camadas = []  # (tipo, forma do kernel, n params)
    with h5py.File(arq, "r") as f:
        g = f["model_weights"]
        ordem = [n.decode() if isinstance(n, bytes) else n for n in g.attrs["layer_names"]]
        for n in ordem:
            ds = []
            g[n].visititems(lambda k, o: ds.append((k, o.shape)) if isinstance(o, h5py.Dataset) else None)
            if not ds:
                continue
            kern = [s for k, s in ds if k.endswith("kernel") or k.endswith("kernel:0")]
            npar = sum(int(torch.tensor(s).prod()) if len(s) else 1 for _, s in ds)
            camadas.append((n, kern[0] if kern else None, npar))
    params, macs, L = 0, 0, janela
    for n, k, npar in camadas:
        params += npar
        if len(k) == 3:                      # Conv1D: (k, cin, cout)
            macs += L * k[0] * k[1] * k[2]
            L //= 3                          # MaxPooling1D(3), padding valid
        else:                                # Dense: (in, out)
            macs += k[0] * k[1]
        log.append(f"  {nome}: {n} kernel {tuple(k)} params {npar}")
    flat = [k for _, k, _ in camadas if len(k) == 2][0][0]
    convs = [k for _, k, _ in camadas if len(k) == 3]
    assert flat == L * convs[-1][2], f"{nome}: Flatten {flat} != {L}x{convs[-1][2]}"
    canais = "/".join(str(k[2]) for k in convs)
    linhas.append((nome, arq.relative_to(RAIZ), sha8(arq), janela, canais, params, macs, nota))


# ------------------------------------------------------------- PyTorch (.pt)
def carrega_sd(arq):
    o = torch.load(arq, map_location="cpu", weights_only=False)
    if hasattr(o, "state_dict"):
        o = o.state_dict()
    if isinstance(o, dict) and "model" in o and isinstance(o["model"], dict):
        o = o["model"]
    if isinstance(o, dict) and "state_dict" in o:
        o = o["state_dict"]
    return {k: v for k, v in o.items() if hasattr(v, "shape")}


def cnn3(nome, arq, janela, pools, nota):
    """CNN de 3 convs (k 11/7/5, padding same) + BN + pooling + GAP + Linear(c3, 3)."""
    sd = carrega_sd(arq)
    treinaveis = {k: v for k, v in sd.items()
                  if not k.endswith(("running_mean", "running_var", "num_batches_tracked"))}
    params = sum(v.numel() for v in treinaveis.values())
    convs = [v.shape for k, v in sd.items() if v.dim() == 3]
    fc = [v.shape for k, v in sd.items() if v.dim() == 2]
    assert len(convs) == 3 and len(fc) == 1, f"{nome}: formas inesperadas"
    macs, L = 0, janela
    for (cout, cin, k), p in zip(convs, pools):
        macs += L * cout * cin * k
        L //= p
    macs += fc[0][0] * fc[0][1]
    canais = "/".join(str(c[0]) for c in convs)
    for k, v in treinaveis.items():
        log.append(f"  {nome}: {k} {tuple(v.shape)}")
    linhas.append((nome, arq.relative_to(RAIZ), sha8(arq), janela, canais, params, macs, nota))
    return params, macs


def cnn3_analitico(nome, canais, janela, pools, bias_conv, nota):
    """Mesmo modelo, sem pesos: contagem a partir dos canais declarados no código."""
    c = (1,) + tuple(canais)
    ks = (11, 7, 5)
    params = macs = 0
    L = janela
    for i in range(3):
        params += c[i + 1] * c[i] * ks[i] + (c[i + 1] if bias_conv[i] else 0) + 2 * c[i + 1]
        macs += L * c[i + 1] * c[i] * ks[i]
        L //= pools[i]
    params += 3 * c[3] + 3
    macs += 3 * c[3]
    linhas.append((nome, "(sem pesos; canais do código)", "-", janela,
                   "/".join(map(str, canais)), params, macs, nota))


def denso_disco_antigo(nome, arq, janela, nota):
    """Checkpoint do disco com chaves conv1/conv2/fc (arquitetura sem definição no repo)."""
    sd = carrega_sd(arq)
    params = sum(v.numel() for v in sd.values())
    for k, v in sd.items():
        log.append(f"  {nome}: {k} {tuple(v.shape)}")
    canais = f"{sd['conv1.weight'].shape[0]}/{sd['conv2.weight'].shape[0]} + FC {sd['fc.weight'].shape[1]}"
    linhas.append((nome, arq.relative_to(RAIZ), sha8(arq), janela, canais, params, None, nota))


# ------------------------------------------------------------------ modelos
keras_h5("baseline", VF / "baseline/models/baseline_paper_exact_model.h5", 1250,
         "Keras; 5 Conv1D(k3)+MaxPool(3), Dense 32/16/8/3")
keras_h5("baseline_leakage", VF / "baseline_leakage/models/phukan_2025_leakage.h5", 1250,
         "Keras; mesma topologia do baseline")

TH = VF / "target_hw/weights"
cnn3_analitico("target_hw TCC1, denso", (16, 32, 48), 1250, (5, 5, 50), (False, False, False),
               "canais de prune_cnn_vf.py; nenhum checkpoint com essa forma no repo")
denso_disco_antigo("target_hw TCC1, checkpoint 'denso' do disco", TH / "cnn_fv_pytorch_melhor_3classes.pt", 1250,
                   "forma incompatível com prune_cnn_vf.py (conv1/conv2/fc); MACs não calculados: "
                   "arquitetura não definida no repo")
cnn3("target_hw TCC1, podado (inicial)", TH / "cnn_fv_podada_30.pt", 1250, (5, 5, 50),
     "saída de prune_cnn_vf.py (retém 40 %)")
cnn3("target_hw TCC1, podado (ajustado)", TH / "cnn_fv_pytorch_melhor_3classes_PODADA.pt", 1250, (5, 5, 50),
     "após fine-tune em model.py")
cnn3("target_hw TCC1, golden (TorchScript)", TH / "cnn_fv_golden.pt", 1250, (5, 5, 50),
     "modelo exportado para o HLS")

V2 = VF / "target_hw_v2/weights"
cnn3("target_hw_v2, denso (final)", V2 / "denso_c16-32-48_f4_s0_20261122.pt", 1000, (5, 5, 40),
     "denso_final do teste (fold4, semente 0)")
pv2 = cnn3("target_hw_v2, podado (final)", V2 / "poda_r0.40_f4_s0_20261122.pt", 1000, (5, 5, 40),
           "podado_final do teste; r = 0,40")

# ------------------------------------------------------------------ saída
ok = pv2 == REF_V2
fmt = lambda x: "-" if x is None else f"{x:,}".replace(",", " ")
cab = ("modelo", "janela", "canais", "parâmetros", "MACs/janela", "arquivo (sha256[:8])", "nota")
txt = ["Item 18: parâmetros e MACs por janela dos modelos de FV",
       "gerado por doc/ml_spec/scripts/fv_parametros_macs.py",
       "parâmetros = treináveis (BN: gamma+beta); MACs = conv + densa, padding same; BN/ativação/pooling fora",
       ""]
w = [44, 6, 22, 10, 12]
txt.append(" | ".join(c.ljust(n) for c, n in zip(cab[:5], w)) + " | " + cab[5] + " | " + cab[6])
for nome, arq, h, jan, can, p, m, nota in linhas:
    txt.append(" | ".join(s.ljust(n) for s, n in zip((nome, str(jan), can, fmt(p), fmt(m)), w))
               + f" | {arq} ({h}) | {nota}")
txt += ["", f"[{'OK' if ok else 'FALHA'}] v2 podada = referência do mapa {REF_V2}: obtido {pv2}", "",
        "Formas lidas:"] + log
(SAIDA / "fv_parametros_macs.txt").write_text("\n".join(txt) + "\n", encoding="utf-8")
with open(SAIDA / "fv_parametros_macs.csv", "w", newline="", encoding="utf-8") as f:
    wr = csv.writer(f)
    wr.writerow(["modelo", "janela", "canais", "parametros", "macs", "arquivo", "sha256_8", "nota"])
    for nome, arq, h, jan, can, p, m, nota in linhas:
        wr.writerow([nome, jan, can, p, "" if m is None else m, arq, h, nota])
print("\n".join(txt[:len(linhas) + 7]))
sys.exit(0 if ok else 1)
