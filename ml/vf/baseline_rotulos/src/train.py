"""
Auditoria Científica - TCC
Implementação do artigo (Phukan et al., 2025) sem o Data Leakage.
Objetivo: Provar a queda drástica de acurácia quando pacientes são isolados corretamente.
"""

import os
import json
import argparse
import numpy as np
from pathlib import Path

import matplotlib
matplotlib.use('Agg') 
import matplotlib.pyplot as plt
import seaborn as sns

import tensorflow as tf
from tensorflow.keras.models import Sequential
from tensorflow.keras.layers import Conv1D, MaxPooling1D, Flatten, Dense, Dropout, LeakyReLU, Input
from tensorflow.keras.optimizers import Adam				# Otimizador que implementa o algoritmo de Adam
from sklearn.utils.class_weight import compute_class_weight		# Estima pesos das classes para classes desbalanceadas
from sklearn.metrics import classification_report, confusion_matrix	# Biblioteca usada para exibição das principais métricas

import wfdb
from scipy.signal import butter, filtfilt

import rotulos  # [baseline_rotulos]

os.environ['TF_CPP_MIN_LOG_LEVEL'] = '2'

# Organização dos diretórios para o armazenamento dos arquivos referentes aos resultados de treinamento,
# bem como pesos na pasta "\modelos". Além disso, com mkdir, cria esses repositórios caso não existam
BASE_DIR = Path(__file__).resolve().parent.parent
RESULTS_DIR = BASE_DIR / "results"
RESULTS_DIR.mkdir(parents=True, exist_ok=True)


# Etapas de pré-processamento implementadas em conformidade com o artigo do Phunkan
# Filtro com corte em 1Hz para remoção da linha de base foi aplicada via butterworth passa-alta de ordem 4 (conforme o artigo)
# Recebe como argumento de entrada, o sinal de ECG, a frequência de amostragem, frequência de corte e ordem do filtro
# Frequência normalizada pela frequência de Nyquist
def apply_high_pass_filter(data, fs=250.0, cutoff=1.0, order=4):
    """Butterworth high pass filter with cutoff frequency 1Hz"""
    nyq = 0.5 * fs
    normal_cutoff = cutoff / nyq
    b, a = butter(order, normal_cutoff, btype="highpass") 
    return filtfilt(b, a, data) 

# Função de normalização da janela e recebe a janela como argumento 
# Subtraindo da média e normalizando a amplitude pelo valor máximo resultante dessa subtração
# Evita a divisão por zero na última condicional
def normalize_window_paper(window):
    """Mean subtraction e Amplitude normalization"""
    window = np.asarray(window, dtype=np.float32)
    mu = np.mean(window)
    window_mean_subtracted = window - mu
    max_val = np.max(np.abs(window_mean_subtracted))
    if max_val < 1e-6:
        return None 
    normalized = window_mean_subtracted / max_val
    return normalized

# [baseline_rotulos] leitura local (data/raw, conferido contra SHA256SUMS.txt da PhysioNet)
# no lugar do streaming via pn_dir; mesmo canal 0, mesmo sampto, mesmo filtro.
def load_physionet_signal(record_name, pn_dir, num_samples, target_fs=250):
    try:
        signal = rotulos.carregar_sinal_local(pn_dir, record_name, num_samples)
        return apply_high_pass_filter(signal, fs=target_fs) 
    except Exception as e:
        print(f"Erro ao carregar {record_name}: {e}")
        return np.array([])

# [baseline_rotulos] o rótulo passa a ser decidido por janela (rotulos.decidir);
# 'meta' recebe uma linha por janela da grade original que passou na normalização.
def create_windows(signal, label, window_size=1250, stride=1250, rotulador=None, rotulo="original", meta=None, conjunto=""): 
    """Passo 4: Windowing de 1250 samples"""
    windows, labels = [], []
    for start in range(0, len(signal) - window_size + 1, stride):
        window_norm = normalize_window_paper(signal[start : start + window_size])
        if window_norm is not None and not np.isnan(window_norm).any():
            classe, origem = rotulos.decidir(rotulo, rotulador, start, window_size)
            if meta is not None:
                meta.append({"conjunto": conjunto, "base": rotulador.base, "registro": rotulador.rec,
                             "inicio": start, "rotulo_original": label, "classe": classe, "origem": origem})
            if classe is None:
                continue
            windows.append(window_norm)
            labels.append(classe)
    return np.asarray(windows, dtype=np.float32).reshape(-1, window_size), np.asarray(labels, dtype=np.int64)

def load_multiple_patients(records, pn_dir, num_samples, label, stride, rotulo="original", meta=None, conjunto=""): 
    x_tot, y_tot = [], []
    for rec in records:
        signal = load_physionet_signal(rec, pn_dir=pn_dir, num_samples=num_samples) 
        if len(signal) > 0:
            rotulador = rotulos.Rotulador(pn_dir, rec, label)
            x_wins, y_wins = create_windows(signal, label, window_size=1250, stride=stride,
                                            rotulador=rotulador, rotulo=rotulo, meta=meta, conjunto=conjunto) 
            if len(x_wins) > 0:
                x_tot.append(x_wins)
                y_tot.append(y_wins)
    return (np.concatenate(x_tot, axis=0), np.concatenate(y_tot, axis=0)) if x_tot else (np.array([]), np.array([]))

# 5 layers, Kernel 3x1, LReLU, Dense(32, 16, 8, 3) -> The hyperparameters were replicated 
def build_paper_exact_cnn():
    model = Sequential([	# Tensorflow function used to connect layers sequentially
        Input(shape=(1250, 1)),	# Data structure, 1250 samples for each ECG signal during 5 seconds recording
        
        # 5 Convolutional Layers
        Conv1D(8, 3, padding='same'), LeakyReLU(negative_slope=0.3), MaxPooling1D(3),
        Conv1D(16, 3, padding='same'), LeakyReLU(negative_slope=0.3), MaxPooling1D(3),
        Conv1D(32, 3, padding='same'), LeakyReLU(negative_slope=0.3), MaxPooling1D(3),
        Conv1D(64, 3, padding='same'), LeakyReLU(negative_slope=0.3), MaxPooling1D(3),
        Conv1D(128, 3, padding='same'), LeakyReLU(negative_slope=0.3), MaxPooling1D(3),
        
        Flatten(),
        Dropout(0.3), # The article mentions 2 dropout layers
        
        # 3 Dense Layers (32, 16, 8)
        Dense(32), LeakyReLU(negative_slope=0.3), Dropout(0.3),
        Dense(16), LeakyReLU(negative_slope=0.3),
        Dense(8), LeakyReLU(negative_slope=0.3),
        
        # Output Layer
        Dense(3, activation='softmax') 
    ])
    
    # Optimizer explícito no artigo: ADAM com lr=0.001 e loss SCCE
    # Learning rate is passed as argument, it's computationally efficient, with little memory requirement
    # invariant to diagonal rescaling of gradients and well suited for problems that are large in terms of data
    # reference : https://www.tensorflow.org/api_docs/python/tf/keras/optimizers/Adam
    # parameters that can be worked on : gradient_accumulation_steps
    model.compile(optimizer=Adam(learning_rate=0.001), 		
                  loss='sparse_categorical_crossentropy',  # computes the sparse categorical crossentropy loss function
                  metrics=['accuracy'])
    return model

# main
# [baseline_rotulos] argumentos novos: --rotulo, --seed, --so_contar. Saídas em
# results/train/<rotulo>/s<seed>/ (ou results/contagens/), sem sobrescrever.
def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--epochs", type=int, default=32)
    parser.add_argument("--batch_size", type=int, default=32)
    parser.add_argument("--num_samples", type=int, default=650000) # Aumentado para pegar sinais longos
    parser.add_argument("--rotulo", choices=rotulos.ROTULOS, required=True)
    parser.add_argument("--seed", type=int, default=None)
    parser.add_argument("--so_contar", action="store_true", help="só monta os conjuntos e grava as janelas; não treina")
    args = parser.parse_args()

    if args.so_contar:
        out_dir = RESULTS_DIR / "contagens"
        out_csv = out_dir / f"janelas_train_strict_{args.rotulo}.csv"
        rotulos.recusar_sobrescrever(out_csv)
    else:
        if args.seed is None:
            raise SystemExit("[ERRO] --seed é obrigatório para treinar")
        out_dir = RESULTS_DIR / "train" / args.rotulo / f"s{args.seed}"
        rotulos.recusar_sobrescrever(out_dir)
        rotulos.fixar_sementes(args.seed)
    out_dir.mkdir(parents=True, exist_ok=True)
    print("[versoes]", json.dumps(rotulos.versoes()), flush=True)
    print("[args]", json.dumps(vars(args)), flush=True)
    meta = []

    # Patient-Wise - Here the real isolation is applied
    train_n, train_v, train_nz = ["100", "101", "105"], ["cu01", "cu02"], ["bw"]
    test_n, test_v, test_nz = ["106", "108"], ["cu05", "cu06"], ["ma"]

    print("[1/4] Extraindo DADOS REAIS da PhysioNet aplicando o Algoritmo 1 do artigo...")
    
    # Stride 1250 (sem overlap) para Normal e Ruído. Stride 1000 (20% overlap) para VT/VF.
    kw = dict(rotulo=args.rotulo, meta=meta)
    x_tr_n, y_tr_n = load_multiple_patients(train_n, "mitdb", args.num_samples, 1, stride=1250, conjunto="treino", **kw) 
    x_tr_v, y_tr_v = load_multiple_patients(train_v, "cudb", args.num_samples, 0, stride=1000, conjunto="treino", **kw)  
    x_tr_nz, y_tr_nz = load_multiple_patients(train_nz, "nstdb", args.num_samples, 2, stride=1250, conjunto="treino", **kw) 
    
    X_train = np.expand_dims(np.concatenate([x_tr_n, x_tr_v, x_tr_nz], axis=0), axis=-1)
    y_train = np.concatenate([y_tr_n, y_tr_v, y_tr_nz], axis=0)

    # Teste estrito (sempre sem overlap para avaliação limpa)
    x_te_n, y_te_n = load_multiple_patients(test_n, "mitdb", args.num_samples, 1, stride=1250, conjunto="teste", **kw)
    x_te_v, y_te_v = load_multiple_patients(test_v, "cudb", args.num_samples, 0, stride=1250, conjunto="teste", **kw)
    x_te_nz, y_te_nz = load_multiple_patients(test_nz, "nstdb", args.num_samples, 2, stride=1250, conjunto="teste", **kw)
    
    X_test = np.expand_dims(np.concatenate([x_te_n, x_te_v, x_te_nz], axis=0), axis=-1)
    y_test = np.concatenate([y_te_n, y_te_v, y_te_nz], axis=0)

    if args.so_contar:
        rotulos.gravar_janelas(meta, out_csv)
        print(f"[contagem] treino {np.bincount(y_train, minlength=3).tolist()} teste {np.bincount(y_test, minlength=3).tolist()} -> {out_csv}")
        return

    # Balanceamento de classes para garantir que o modelo não chute a classe majoritária
    classes = np.unique(y_train)
    pesos = compute_class_weight('balanced', classes=classes, y=y_train)
    class_weights = dict(zip(classes, pesos))
    print("[class_weight]", {int(k): float(v) for k, v in class_weights.items()})

    print(f"\n[2/4] Treinando a arquitetura EXATA do artigo com {len(X_train)} amostras isoladas por paciente...")
    model = build_paper_exact_cnn()
    model.summary() # Útil para comprovar os parâmetros (~699k) no TCC
    
    history = model.fit(
        X_train, y_train, validation_data=(X_test, y_test),
        epochs=args.epochs, batch_size=args.batch_size,
        class_weight=class_weights, verbose=2, shuffle=True
    )

    print("\n[3/4] Salvando o Modelo .h5 (Baseline Artigo)...")
    model.save(out_dir / 'baseline_paper_exact_model.h5')

    print("[4/4] Gerando Matriz de Confusão e Relatórios da Vida Real...")
    y_pred = np.argmax(model.predict(X_test, verbose=0), axis=1)
    nomes_classes = ['VT/VF (0)', 'Normal (1)', 'Ruído (2)']
    
    report = classification_report(y_test, y_pred, labels=[0, 1, 2], target_names=nomes_classes, zero_division=0)
    with open(out_dir / 'metrics_report_paper.txt', 'w') as f:
        f.write(report)
        
    cm = confusion_matrix(y_test, y_pred, labels=[0, 1, 2])
    reg_teste = [m["registro"] for m in meta if m["conjunto"] == "teste" and m["classe"] is not None]
    assert len(reg_teste) == len(y_test)
    rotulos.gravar_resultado(out_dir, args, y_test, y_pred, cm, history.history, reg_teste)
    for r, v in rotulos.recall_por_registro(reg_teste, y_test, y_pred).items():
        print(f"[recall_registro] {r} classe={v['classe']} n={v['n']} recall={v['recall']:.4f}")
    plt.figure(figsize=(6,5))
    sns.heatmap(cm, annot=True, fmt='d', cmap='Blues', xticklabels=nomes_classes, yticklabels=nomes_classes)
    plt.title('Matriz de Confusão - Arquitetura do Artigo\n(Isolamento Estrito de Pacientes)')
    plt.ylabel('Real')
    plt.xlabel('Previsto')
    plt.tight_layout()
    plt.savefig(out_dir / 'confusion_matrix_paper.png')
    plt.close()

    print("[SUCESSO] Treinamento de auditoria concluído. Verifique a pasta '../results/'!")

if __name__ == "__main__":
    main()
