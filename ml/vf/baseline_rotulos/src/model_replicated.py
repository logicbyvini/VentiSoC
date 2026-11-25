# -*- coding: utf-8 -*-
"""
@file       model_replicated.py
@brief      Replicação exata da arquitetura 1D-CNN proposta por Phukan et al. (2025).
@details    Implementa o pipeline de extração, pré-processamento (Algoritmo 1) e a 
            arquitetura CNN de 5 camadas (Tabela II). O script permite avaliação sob 
            duas óticas metodológicas via CLI: 'strict' (Patient-wise split) e 
            'leakage' (Random split, mimetizando o viés do artigo original).
@author     Vinícius Eduardo Lopes da Silva
@date       01/11/2026
"""

import os
import json
import logging
import argparse
import numpy as np
from typing import Tuple, List, Optional
from pathlib import Path

# Configuração para ambientes sem display gráfico (ex: servidores/terminais Linux)
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import seaborn as sns

import tensorflow as tf
from tensorflow.keras.models import Sequential
from tensorflow.keras.layers import Conv1D, MaxPooling1D, Flatten, Dense, Dropout, LeakyReLU, Input
from tensorflow.keras.optimizers import Adam
from sklearn.utils.class_weight import compute_class_weight
from sklearn.model_selection import train_test_split
from sklearn.metrics import classification_report, confusion_matrix
import wfdb
from scipy.signal import butter, filtfilt

import rotulos  # [baseline_rotulos]

# --- Configurações Globais ---
os.environ['TF_CPP_MIN_LOG_LEVEL'] = '2'
logging.basicConfig(level=logging.INFO, format='%(asctime)s - %(levelname)s - %(message)s')
RANDOM_SEED = 42
tf.random.set_seed(RANDOM_SEED)
np.random.seed(RANDOM_SEED)

# --- Diretórios ---
BASE_DIR = Path(__file__).resolve().parent.parent
RESULTS_DIR = BASE_DIR / "results"
RESULTS_DIR.mkdir(parents=True, exist_ok=True)
# [baseline_rotulos] contexto da rodada: rótulo pedido, lista de janelas e diretório de saída
CTX = {"rotulo": "original", "meta": [], "out_dir": None}


def apply_high_pass_filter(signal_data: np.ndarray, fs: float = 250.0, cutoff: float = 1.0, order: int = 4) -> np.ndarray:
    """
    @brief      Aplica filtro passa-alta Butterworth de 4ª ordem (Passo 5 do Algoritmo 1).
    @param      signal_data Array 1D contendo o sinal de ECG bruto.
    @param      fs Frequência de amostragem em Hz.
    @param      cutoff Frequência de corte em Hz.
    @param      order Ordem do filtro.
    @return     Array 1D com o sinal filtrado.
    """
    nyq = 0.5 * fs
    normal_cutoff = cutoff / nyq
    b, a = butter(order, normal_cutoff, btype="highpass")
    return filtfilt(b, a, signal_data)


def normalize_window(window: np.ndarray) -> Optional[np.ndarray]:
    """
    @brief      Subtração da média e normalização pelo máximo absoluto (Passos 6 e 7 do Algoritmo 1).
    @param      window Array 1D contendo a janela de sinal (1250 amostras).
    @return     Array 1D normalizado ou None caso a janela seja um segmento isoeletrico absoluto.
    """
    window_float = np.asarray(window, dtype=np.float32)
    mu = np.mean(window_float)
    mean_subtracted = window_float - mu
    
    max_val = np.max(np.abs(mean_subtracted))
    if max_val < 1e-6:
        return None
        
    return mean_subtracted / max_val


def extract_physionet_signal(record_name: str, database: str, max_samples: int, target_fs: int = 250) -> np.ndarray:
    """
    @brief      Faz o download e extração via streaming de sinais do PhysioNet.
    @param      record_name Nome do registro (ex: 'cu01').
    @param      database Nome do banco de dados (ex: 'cudb').
    @param      max_samples Número máximo de amostras a serem extraídas.
    @param      target_fs Frequência de amostragem alvo.
    @return     Sinal pré-processado ou array vazio em caso de falha de conexão/leitura.
    """
    try:
        # [baseline_rotulos] leitura local (data/raw, conferido contra SHA256SUMS.txt) no lugar de pn_dir
        signal = rotulos.carregar_sinal_local(database, record_name, max_samples)
        return apply_high_pass_filter(signal, fs=target_fs)
    except Exception as err:
        logging.warning(f"Falha ao processar o registro {record_name} de {database}: {err}")
        return np.array([])


def segment_and_label(signal: np.ndarray, label: int, window_size: int = 1250, stride: int = 1250, rotulador=None) -> Tuple[np.ndarray, np.ndarray]:
    """
    @brief      Realiza o janelamento do sinal (Passo 4 do Algoritmo 1).
    @param      signal Sinal completo pós-filtragem.
    @param      label Rótulo da classe correspondente.
    @param      window_size Tamanho da janela em amostras.
    @param      stride Deslocamento da janela.
    @return     Tupla (X, y) contendo as matrizes de janelas e rótulos.
    """
    windows, labels = [], []
    for start in range(0, len(signal) - window_size + 1, stride):
        normalized_segment = normalize_window(signal[start : start + window_size])
        if normalized_segment is not None and not np.isnan(normalized_segment).any():
            # [baseline_rotulos] rótulo decidido por janela; uma linha de CTX["meta"] por janela
            classe, origem = rotulos.decidir(CTX["rotulo"], rotulador, start, window_size)
            CTX["meta"].append({"conjunto": "", "base": rotulador.base, "registro": rotulador.rec,
                                "inicio": start, "rotulo_original": label, "classe": classe, "origem": origem,
                                "mantida": classe is not None})
            if classe is None:
                continue
            windows.append(normalized_segment)
            labels.append(classe)
            
    return np.asarray(windows, dtype=np.float32).reshape(-1, window_size), np.asarray(labels, dtype=np.int64)


def build_dataset(patients: List[str], db_name: str, samples_limit: int, label: int, stride: int) -> Tuple[np.ndarray, np.ndarray]:
    """
    @brief      Orquestra a extração e janelamento para uma lista de pacientes.
    @return     Tensores concatenados para treino/teste.
    """
    features, labels = [], []
    for patient in patients:
        signal = extract_physionet_signal(patient, db_name, samples_limit)
        if len(signal) > 0:
            x_wins, y_wins = segment_and_label(signal, label, window_size=1250, stride=stride,
                                               rotulador=rotulos.Rotulador(db_name, patient, label))
            if len(x_wins) > 0:
                features.append(x_wins)
                labels.append(y_wins)
                
    if not features:
        return np.array([]), np.array([])
    return np.concatenate(features, axis=0), np.concatenate(labels, axis=0)


def build_model_phukan_2025() -> Sequential:
    """
    @brief      Constrói a arquitetura 1D-CNN (5 camadas) conforme Seção II-D e Tabela II.
    @return     Modelo Keras compilado.
    """
    model = Sequential([
        Input(shape=(1250, 1)),
        
        Conv1D(8, 3, padding='same'), LeakyReLU(negative_slope=0.3), MaxPooling1D(3),
        Conv1D(16, 3, padding='same'), LeakyReLU(negative_slope=0.3), MaxPooling1D(3),
        Conv1D(32, 3, padding='same'), LeakyReLU(negative_slope=0.3), MaxPooling1D(3),
        Conv1D(64, 3, padding='same'), LeakyReLU(negative_slope=0.3), MaxPooling1D(3),
        Conv1D(128, 3, padding='same'), LeakyReLU(negative_slope=0.3), MaxPooling1D(3),
        
        Flatten(),
        Dropout(0.3),
        
        Dense(32), LeakyReLU(negative_slope=0.3), Dropout(0.3),
        Dense(16), LeakyReLU(negative_slope=0.3),
        Dense(8), LeakyReLU(negative_slope=0.3),
        
        Dense(3, activation='softmax')
    ])
    
    model.compile(
        optimizer=Adam(learning_rate=0.001), 
        loss='sparse_categorical_crossentropy', 
        metrics=['accuracy']
    )
    return model


def generate_evaluation_artifacts(y_true: np.ndarray, y_pred: np.ndarray, mode: str):
    """
    @brief      Gera e exporta relatório de métricas e matriz de confusão.
    @param      y_true Rótulos reais.
    @param      y_pred Predições do modelo.
    @param      mode Modo de execução (strict ou leakage) para nomenclatura de arquivos.
    """
    class_names = ['VT/VF (0)', 'Normal (1)', 'Noisy (2)']
    
    report = classification_report(y_true, y_pred, labels=[0, 1, 2], target_names=class_names, zero_division=0)
    report_path = CTX["out_dir"] / f'metrics_report_{mode}.txt'
    with open(report_path, 'w') as f:
        f.write(report)
        
    cm = confusion_matrix(y_true, y_pred, labels=[0, 1, 2])
    plt.figure(figsize=(7, 5))
    sns.heatmap(cm, annot=True, fmt='d', cmap='Blues', xticklabels=class_names, yticklabels=class_names)
    plt.title(f'Confusion Matrix - Phukan et al. (Mode: {mode.capitalize()})')
    plt.ylabel('Ground Truth')
    plt.xlabel('Predictions')
    plt.tight_layout()
    plt.savefig(CTX["out_dir"] / f'confusion_matrix_{mode}.png', dpi=300)
    plt.close()


def main():
    parser = argparse.ArgumentParser(description="Replication of Phukan et al. (2025) 1D-CNN ECG model.")
    parser.add_argument("--mode", type=str, choices=['strict', 'leakage'], default='strict',
                        help="Evaluation mode: 'strict' (Patient-wise) or 'leakage' (Random Split).")
    parser.add_argument("--epochs", type=int, default=32, help="Number of training epochs.")
    parser.add_argument("--batch_size", type=int, default=32, help="Batch size for training.")
    parser.add_argument("--samples", type=int, default=650000, help="Max signal samples per patient.")
    # [baseline_rotulos] argumentos novos
    parser.add_argument("--rotulo", choices=rotulos.ROTULOS, required=True)
    parser.add_argument("--seed", type=int, default=None,
                        help="semente do treino; o split do modo leakage continua com RANDOM_SEED=42")
    parser.add_argument("--so_contar", action="store_true", help="só monta os conjuntos e grava as janelas")
    args = parser.parse_args()

    CTX["rotulo"] = args.rotulo
    if args.so_contar:
        CTX["out_dir"] = RESULTS_DIR / "contagens"
        out_csv = CTX["out_dir"] / f"janelas_model_replicated_{args.mode}_{args.rotulo}.csv"
        rotulos.recusar_sobrescrever(out_csv)
    else:
        if args.seed is None:
            raise SystemExit("[ERRO] --seed é obrigatório para treinar")
        CTX["out_dir"] = RESULTS_DIR / f"model_replicated_{args.mode}" / args.rotulo / f"s{args.seed}"
        rotulos.recusar_sobrescrever(CTX["out_dir"])
        rotulos.fixar_sementes(args.seed)
    CTX["out_dir"].mkdir(parents=True, exist_ok=True)
    print("[versoes]", json.dumps(rotulos.versoes()), flush=True)
    print("[args]", json.dumps(vars(args)), flush=True)

    logging.info(f"Iniciando pipeline de dados. Modo selecionado: {args.mode.upper()}")

    # Pacientes base
    norm_patients = ["100", "101", "105", "106", "108"]
    vf_patients = ["cu01", "cu02", "cu05", "cu06"]
    noise_patients = ["bw", "ma"]

    if args.mode == 'strict':
        # Isolamento de pacientes (Mundo Real / Metodologia Correta)
        train_n, test_n = norm_patients[:3], norm_patients[3:]
        train_v, test_v = vf_patients[:2], vf_patients[2:]
        train_nz, test_nz = noise_patients[:1], noise_patients[1:]

        n0 = len(CTX["meta"])
        x_tr_n, y_tr_n = build_dataset(train_n, "mitdb", args.samples, 1, 1250)
        x_tr_v, y_tr_v = build_dataset(train_v, "cudb", args.samples, 0, 1000) # Overlap conforme artigo
        x_tr_nz, y_tr_nz = build_dataset(train_nz, "nstdb", args.samples, 2, 1250)
        
        X_train = np.concatenate([x_tr_n, x_tr_v, x_tr_nz], axis=0)
        y_train = np.concatenate([y_tr_n, y_tr_v, y_tr_nz], axis=0)

        for m in CTX["meta"][n0:]:
            m["conjunto"] = "treino"
        n0 = len(CTX["meta"])
        x_te_n, y_te_n = build_dataset(test_n, "mitdb", args.samples, 1, 1250)
        x_te_v, y_te_v = build_dataset(test_v, "cudb", args.samples, 0, 1250)
        x_te_nz, y_te_nz = build_dataset(test_nz, "nstdb", args.samples, 2, 1250)
        
        X_test = np.concatenate([x_te_n, x_te_v, x_te_nz], axis=0)
        y_test = np.concatenate([y_te_n, y_te_v, y_te_nz], axis=0)
        for m in CTX["meta"][n0:]:
            m["conjunto"] = "teste"
        reg_teste = [m["registro"] for m in CTX["meta"][n0:] if m["mantida"]]

    else:
        # Modo Leakage: Todos os pacientes misturados, divididos de forma aleatória (Replicação do viés)
        x_n, y_n = build_dataset(norm_patients, "mitdb", args.samples, 1, 1250)
        x_v, y_v = build_dataset(vf_patients, "cudb", args.samples, 0, 1000)
        x_nz, y_nz = build_dataset(noise_patients, "nstdb", args.samples, 2, 1250)

        X_all = np.concatenate([x_n, x_v, x_nz], axis=0)
        y_all = np.concatenate([y_n, y_v, y_nz], axis=0)

        # [baseline_rotulos] índices divididos junto, para registrar o conjunto de cada janela
        mantidas = [m for m in CTX["meta"] if m["mantida"]]
        X_train, X_test, y_train, y_test, i_train, i_test = train_test_split(
            X_all, y_all, np.arange(len(y_all)), test_size=0.2, random_state=RANDOM_SEED, stratify=y_all
        )
        for i in i_train:
            mantidas[i]["conjunto"] = "treino"
        for i in i_test:
            mantidas[i]["conjunto"] = "teste"
        reg_teste = [mantidas[i]["registro"] for i in i_test]
        for m in CTX["meta"]:
            if not m["mantida"]:
                m["conjunto"] = "excluida"

    if args.so_contar:
        rotulos.gravar_janelas(CTX["meta"], out_csv)
        print(f"[contagem] treino {np.bincount(y_train, minlength=3).tolist()} teste {np.bincount(y_test, minlength=3).tolist()} -> {out_csv}")
        return

    # Formatação para convolução 1D (Adição do canal na última dimensão)
    X_train = np.expand_dims(X_train, axis=-1)
    X_test = np.expand_dims(X_test, axis=-1)

    logging.info(f"Dimensões do Treino: {X_train.shape}")
    logging.info(f"Dimensões do Teste: {X_test.shape}")

    # Tratamento de desbalanceamento de classes
    classes = np.unique(y_train)
    weights = compute_class_weight('balanced', classes=classes, y=y_train)
    class_weights = dict(zip(classes, weights))
    print("[class_weight]", {int(k): float(v) for k, v in class_weights.items()})

    logging.info("Compilando a arquitetura CNN de referência...")
    model = build_model_phukan_2025()

    logging.info("Iniciando treinamento do modelo...")
    history = model.fit(
        X_train, y_train, 
        validation_data=(X_test, y_test),
        epochs=args.epochs, 
        batch_size=args.batch_size,
        class_weight=class_weights, 
        verbose=2, shuffle=True
    )

    model_path = CTX["out_dir"] / f'phukan_2025_{args.mode}.h5'
    model.save(model_path)
    logging.info(f"Modelo exportado para: {model_path}")

    logging.info("Executando inferência no conjunto de teste e gerando artefatos...")
    y_pred = np.argmax(model.predict(X_test, verbose=0), axis=1)
    generate_evaluation_artifacts(y_test, y_pred, args.mode)
    rotulos.gravar_resultado(CTX["out_dir"], args, y_test, y_pred,
                             confusion_matrix(y_test, y_pred, labels=[0, 1, 2]), history.history, reg_teste)
    assert len(reg_teste) == len(y_test)
    for r, v in rotulos.recall_por_registro(reg_teste, y_test, y_pred).items():
        print(f"[recall_registro] {r} classe={v['classe']} n={v['n']} recall={v['recall']:.4f}")
    
    logging.info("Rotina finalizada com sucesso.")

if __name__ == "__main__":
    main()
