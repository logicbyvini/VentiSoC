#!/usr/bin/env python3

import argparse
import csv
from pathlib import Path

import matplotlib.pyplot as plt
import numpy as np
import torch    
import torch.nn as nn   
from scipy.signal import butter, filtfilt   
from torch.utils.data import DataLoader, Dataset, TensorDataset, WeightedRandomSampler  

from sklearn.metrics import accuracy_score, classification_report, confusion_matrix 

try:
    import wfdb 
except ImportError as exc:  
    raise SystemExit(
        "Pacote wfdb não encontrado. Instale com: python -m pip install wfdb"
    ) from exc

BASE_DIR = Path(__file__).resolve().parents[1]  
RESULTADOS_DIR = BASE_DIR / "resultados" 
MODELOS_DIR = BASE_DIR / "modelos" 


def apply_zero_phase_filter(data, fs=250.0, order=4):
    nyq = 0.5 * fs
    low = 1.0 / nyq
    high = 40.0 / nyq
    b, a = butter(order, [low, high], btype="band") 
    return filtfilt(b, a, data) 

def resample_linear(signal, original_fs, target_fs):
    if int(original_fs) == int(target_fs):  
        return signal

    duration = len(signal) / float(original_fs)
    old_t = np.linspace(0.0, duration, len(signal), endpoint=False)
    new_len = int(duration * target_fs)
    new_t = np.linspace(0.0, duration, new_len, endpoint=False)
    return np.interp(new_t, old_t, signal)


def normalize_window(window):
    window = np.asarray(window, dtype=np.float32)
    std = np.std(window)
    
    if std < 1e-4:  
        return None 
        
    return (window - np.mean(window)) / std


def load_physionet_signal(record_name, pn_dir, num_samples, target_fs=250):
    try:
        header = wfdb.rdheader(record_name, pn_dir=pn_dir) 
        tamanho_disponivel = header.sig_len
        
        amostras_para_ler = min(num_samples, tamanho_disponivel) 
        
        record = wfdb.rdrecord(record_name, pn_dir=pn_dir, sampfrom=0, sampto=amostras_para_ler) 
        signal = record.p_signal[:, 0]
        
        signal = np.nan_to_num(signal, nan=0.0, posinf=0.0, neginf=0.0)
        original_fs = float(record.fs)
        
        signal = resample_linear(signal, original_fs=original_fs, target_fs=target_fs)  
        signal = apply_zero_phase_filter(signal, fs=target_fs, order=4) 
        return signal
    except Exception as e:
        print(f"Erro ao processar {record_name}: {e}")
        return np.array([])


def create_windows(signal, label, window_size=1250, stride=625): 
    if len(signal) < window_size:
        return np.array([]), np.array([])

    windows = []
    labels = []
    for start in range(0, len(signal) - window_size + 1, stride):
        window_raw = signal[start : start + window_size]
        window_norm = normalize_window(window_raw)
        
        if window_norm is not None and not np.isnan(window_norm).any():
            windows.append(window_norm)
            labels.append(label)
            
    return np.asarray(windows, dtype=np.float32), np.asarray(labels, dtype=np.int64)


def load_multiple_patients(records, pn_dir, num_samples, label, stride=625): 
    x_total, y_total = [], []
    for record in records:
        try:
            signal = load_physionet_signal(record, pn_dir=pn_dir, num_samples=num_samples, target_fs=250) 
            if len(signal) > 0:
                x_wins, y_wins = create_windows(signal, label=label, window_size=1250, stride=stride) 
                if len(x_wins) > 0:
                    x_total.append(x_wins)
                    y_total.append(y_wins)
        except Exception as e: 
            print(f"Aviso: Não foi possível carregar {record} de {pn_dir}. Erro: {e}")
            
    if x_total:
        return np.concatenate(x_total, axis=0), np.concatenate(y_total, axis=0) 
    else:
        return np.array([]), np.array([])


class VentricularFibrillationCNN(nn.Module):
    # ATENÇÃO: Valores alterados de 16/32/48 para 11/22/33 para casar com os pesos podados
    def __init__(self, c1=11, c2=22, c3=33):
        super().__init__()
        self.features = nn.Sequential(
            nn.Conv1d(1, c1, kernel_size=11, padding=5, bias=False),
            nn.BatchNorm1d(c1),
            nn.ReLU(),
            nn.MaxPool1d(5),

            nn.Conv1d(c1, c2, kernel_size=7, padding=3, bias=False),
            nn.BatchNorm1d(c2),
            nn.ReLU(),
            nn.MaxPool1d(5),

            nn.Conv1d(c2, c3, kernel_size=5, padding=2, bias=False),
            nn.BatchNorm1d(c3),
            nn.ReLU(),
            nn.AdaptiveAvgPool1d(1), 
        )
        self.classifier = nn.Sequential(
            nn.Flatten(),
            nn.Dropout(0.25),
            nn.Linear(c3, 3), 
        )

    def forward(self, x):
        x = self.features(x)
        return self.classifier(x)


class AugmentedECGDataset(Dataset): 
    def __init__(self, x, y, augment=False):
        self.x = x
        self.y = y
        self.augment = augment

    def __len__(self):
        return len(self.y)

    def __getitem__(self, idx):
        x = self.x[idx].clone()
        y = self.y[idx]

        if self.augment:
            scale = torch.empty(1).uniform_(0.85, 1.15) 
            x = x * scale

            noise_std = torch.empty(1).uniform_(0.0, 0.06) 
            x = x + torch.randn_like(x) * noise_std

            shift = int(torch.randint(-45, 46, (1,)).item()) 
            x = torch.roll(x, shifts=shift, dims=-1)

            t = torch.linspace(0, 2 * torch.pi, x.shape[-1], dtype=x.dtype)
            drift_amp = torch.empty(1).uniform_(0.0, 0.05) 
            x = x + drift_amp * torch.sin(t).unsqueeze(0)

        return x, y


def evaluate(model, loader, criterion, device): 
    model.eval()
    total_loss = 0.0
    total_correct = 0
    total_examples = 0
    all_true = []
    all_pred = []

    with torch.no_grad(): 
        for xb, yb in loader:
            xb = xb.to(device)
            yb = yb.to(device)
            logits = model(xb) 
            loss = criterion(logits, yb)
            preds = torch.argmax(logits, dim=1)

            total_loss += loss.item() * xb.shape[0] 
            total_correct += int((preds == yb).sum().item()) 
            total_examples += xb.shape[0]
            all_true.extend(yb.cpu().numpy().tolist())
            all_pred.extend(preds.cpu().numpy().tolist())

    return (
        total_loss / max(1, total_examples),
        total_correct / max(1, total_examples),
        np.asarray(all_true),
        np.asarray(all_pred),
    )


def save_history_plot(history, output_path): 
    epochs = np.arange(1, len(history["train_accuracy"]) + 1) 

    plt.figure(figsize=(9, 5)) 
    plt.plot(epochs, history["train_accuracy"], label="Treinamento") 
    plt.plot(epochs, history["val_accuracy"], label="Validação") 
    plt.xlabel("Época") 
    plt.ylabel("Acurácia") 
    plt.grid(True, alpha=0.25) 
    plt.legend() 
    plt.tight_layout() 
    plt.savefig(output_path, dpi=160) 
    plt.close() 

    plt.figure(figsize=(9, 5)) 
    plt.plot(epochs, history["train_loss"], label="Treinamento") 
    plt.plot(epochs, history["val_loss"], label="Validação") 
    plt.xlabel("Época") 
    plt.ylabel("Loss (Perda)") 
    plt.grid(True, alpha=0.25) 
    plt.legend() 
    plt.tight_layout() 
    plt.savefig(output_path.with_name("loss_treinamento_validacao.png"), dpi=160) 
    plt.close() 


def clip_history_to_best_epoch(history, best_epoch): 
    return {key: values[:best_epoch] for key, values in history.items()}


def main():
    parser = argparse.ArgumentParser(description="Treina CNN 1D Noise-Aware (3 Classes)") 
    # MENOS ÉPOCAS: A rede já tem a base da FV, só precisa refinar
    parser.add_argument("--epochs", type=int, default=20) 
    parser.add_argument("--batch-size", type=int, default=32) 
    # FINE-TUNING LR: Passo muito mais curto para não destruir os pesos pré-carregados
    parser.add_argument("--lr", type=float, default=5e-5) 
    # LIMITADOR DE RAM: Pega 35 mil amostras (~2.3 min) de cada paciente para manter a temperatura do PC estável
    parser.add_argument("--num-samples", type=int, default=35000) 
    parser.add_argument("--patience", type=int, default=3) 
    parser.add_argument("--label-smoothing", type=float, default=0.05) 
    parser.add_argument("--seed", type=int, default=42) 
    args = parser.parse_args() 

    RESULTADOS_DIR.mkdir(parents=True, exist_ok=True) 
    MODELOS_DIR.mkdir(parents=True, exist_ok=True) 

    np.random.seed(args.seed) 
    torch.manual_seed(args.seed) 

    # CARGA BALANCEADA (Cortamos pacientes normais para focar no que importa e não estourar a RAM)
    train_normal_records = ["100", "101", "105", "111", "112"]
    train_vf_records = ["cu01", "cu02", "cu03", "cu04", "cu07", "cu08", "cu09", "cu10"]
    train_noise_records = ["bw", "em"] 

    test_normal_records = ["106", "108", "115", "116"] 
    test_vf_records = ["cu05", "cu06", "cu11", "cu12"]   
    test_noise_records = ["ma"]  

    print("--- GERANDO CONJUNTO DE TREINAMENTO (3 CLASSES) ---") 
    x_train_n, y_train_n = load_multiple_patients(train_normal_records, "mitdb", args.num_samples, 0, stride=312) 
    x_train_vf, y_train_vf = load_multiple_patients(train_vf_records, "cudb", args.num_samples, 1, stride=312) 
    x_train_noise, y_train_noise = load_multiple_patients(train_noise_records, "nstdb", args.num_samples, 2, stride=312) 
    
    x_train = np.concatenate([x_train_n, x_train_vf, x_train_noise], axis=0) 
    y_train = np.concatenate([y_train_n, y_train_vf, y_train_noise], axis=0) 

    print("\n--- GERANDO CONJUNTO DE TESTE (3 CLASSES) ---")
    x_test_n, y_test_n = load_multiple_patients(test_normal_records, "mitdb", args.num_samples, 0, stride=625) 
    x_test_vf, y_test_vf = load_multiple_patients(test_vf_records, "cudb", args.num_samples, 1, stride=625) 
    x_test_noise, y_test_noise = load_multiple_patients(test_noise_records, "nstdb", args.num_samples, 2, stride=625) 
    
    x_test = np.concatenate([x_test_n, x_test_vf, x_test_noise], axis=0) 
    y_test = np.concatenate([y_test_n, y_test_vf, y_test_noise], axis=0) 

    if len(y_train) == 0 or len(y_test) == 0: 
        raise SystemExit(
            "Nao foi possivel carregar janelas de treino/teste. "
            "Verifique a conexao com a internet para baixar os dados do PhysioNet."
        )

    # Tensores PyTorch
    x_train = torch.tensor(x_train, dtype=torch.float32).unsqueeze(1) 
    y_train = torch.tensor(y_train, dtype=torch.long) 
    x_test = torch.tensor(x_test, dtype=torch.float32).unsqueeze(1) 
    y_test = torch.tensor(y_test, dtype=torch.long) 

    class_counts = np.bincount(y_train.numpy(), minlength=3) 
    sample_weights = np.asarray([1.0 / max(1, class_counts[label]) for label in y_train.numpy()]) 
    sampler = WeightedRandomSampler(
        weights=torch.tensor(sample_weights, dtype=torch.double), 
        num_samples=len(sample_weights), 
        replacement=True, 
    )

    train_loader = DataLoader(
        AugmentedECGDataset(x_train, y_train, augment=True), 
        batch_size=args.batch_size, 
        sampler=sampler, 
    )
    test_loader = DataLoader(TensorDataset(x_test, y_test), batch_size=args.batch_size, shuffle=False) 

    device = torch.device("cuda" if torch.cuda.is_available() else "cpu") 
    
    # INTANCIAMENTO DA ARQUITETURA ENXUTA
    model = VentricularFibrillationCNN(c1=6, c2=12, c3=19).to(device) 
    
    # CARREGAMENTO CIRÚRGICO DA PODA
    caminho_modelo_podado = MODELOS_DIR / "cnn_fv_podada_30.pt"
    print(f"Carregando pesos do modelo podado de: {caminho_modelo_podado}")
    model.load_state_dict(torch.load(caminho_modelo_podado, map_location=device))
    
    # CÁLCULO DINÂMICO DE PESOS
    contagem_classes = np.bincount(y_train.numpy()) 
    total_amostras = len(y_train) 
    pesos_calculados = [total_amostras / (len(contagem_classes) * c) for c in contagem_classes] 
    pesos_tensor = torch.tensor(pesos_calculados, dtype=torch.float32).to(device) 
    
    criterion = nn.CrossEntropyLoss(weight=pesos_tensor, label_smoothing=args.label_smoothing) 
    optimizer = torch.optim.AdamW(model.parameters(), lr=args.lr, weight_decay=8e-3) 
    scheduler = torch.optim.lr_scheduler.ReduceLROnPlateau(
        optimizer, mode="min", factor=0.5, patience=3 
    )

    history = {
        "train_loss": [], "train_accuracy": [],
        "val_loss": [], "val_accuracy": [],
    } 

    print(f"\nTreino: {len(x_train)} janelas | Teste: {len(x_test)} janelas") 
    print(f"Contagem por classe no treino [Normal, FV, Ruído]: {class_counts.tolist()}") 
    print(f"Pesos Dinâmicos [Normal, FV, Ruído]: {pesos_calculados}") 
    
    melhor_loss_val = float('inf') 
    melhor_epoca = 0 
    epocas_sem_melhora = 0 
    
    # NOME FINAL ATUALIZADO
    caminho_melhor_modelo = MODELOS_DIR / "cnn_fv_pytorch_melhor_3classes_PODADA.pt" 

    for epoch in range(1, args.epochs + 1): 
        model.train() 
        total_loss = 0.0 
        total_correct = 0 
        total_examples = 0 

        for xb, yb in train_loader: 
            xb = xb.to(device) 
            yb = yb.to(device) 

            optimizer.zero_grad() 
            logits = model(xb) 
            loss = criterion(logits, yb) 
            loss.backward() 
            optimizer.step() 

            preds = torch.argmax(logits, dim=1) 
            total_loss += loss.item() * xb.shape[0] 
            total_correct += int((preds == yb).sum().item()) 
            total_examples += xb.shape[0] 

        train_loss = total_loss / max(1, total_examples) 
        train_acc = total_correct / max(1, total_examples) 
        val_loss, val_acc, _, _ = evaluate(model, test_loader, criterion, device) 

        history["train_loss"].append(train_loss) 
        history["train_accuracy"].append(train_acc)
        history["val_loss"].append(val_loss)
        history["val_accuracy"].append(val_acc)
        scheduler.step(val_loss) 

        lr_atual = optimizer.param_groups[0]["lr"] 
        print( 
            f"Época {epoch:03d}/{args.epochs} | "
            f"loss treino={train_loss:.4f} acc treino={train_acc:.4f} | "
            f"loss val={val_loss:.4f} acc val={val_acc:.4f} | lr={lr_atual:.1e}",
            end="",
        )
        
        if val_loss < melhor_loss_val - 1e-4: 
            melhor_loss_val = val_loss 
            melhor_epoca = epoch 
            epocas_sem_melhora = 0 
            torch.save(model.state_dict(), caminho_melhor_modelo) 
            print(" ---> [NOVO MELHOR MODELO SALVO!]") 
        else:
            epocas_sem_melhora += 1 
            print() 

        if epocas_sem_melhora >= args.patience: 
            print(f"Early stopping: validação sem melhora por {args.patience} épocas.") 
            break 

    # =====================================================================
    # AVALIAÇÃO FINAL MULTICLASSE (Usando os pesos da melhor época)
    # =====================================================================
    print("\nCarregando os pesos da melhor época para gerar o Relatório Clínico...")
    model.load_state_dict(torch.load(caminho_melhor_modelo, map_location=device, weights_only=True)) 
    
    _, _, y_true, y_pred = evaluate(model, test_loader, criterion, device) 
    
    # GERANDO O RELATÓRIO PROFISSIONAL COM SCIKIT-LEARN
    nomes_classes = ['Normal', 'FV (Fibrilação)', 'Ruído (Artefacto)']
    print("\n" + "="*50)
    print("RELATÓRIO DE CLASSIFICAÇÃO (NOISE-AWARE)")
    print("="*50)
    print(classification_report(y_true, y_pred, target_names=nomes_classes, zero_division=0)) 
    
    print("\nMATRIZ DE CONFUSÃO (Linhas=Real, Colunas=Previsão):")
    print(confusion_matrix(y_true, y_pred)) 
    print("="*50)

    acc_final = accuracy_score(y_true, y_pred) 
    report_dict = classification_report(y_true, y_pred, target_names=nomes_classes, output_dict=True, zero_division=0) 
    
    metrics = {  
        "accuracy_global": acc_final,
        "sensibilidade_FV": report_dict['FV (Fibrilação)']['recall'], 
        "precisao_FV": report_dict['FV (Fibrilação)']['precision'], 
        "especificidade_Normal": report_dict['Normal']['recall'], 
        "f1_score_macro": report_dict['macro avg']['f1-score'] 
    }

    metrics_path = RESULTADOS_DIR / "metricas_desempenho_3classes.csv"
    with metrics_path.open("w", newline="") as file: 
        writer = csv.writer(file)
        writer.writerow(["metrica", "valor"]) 
        for key, value in metrics.items(): 
            writer.writerow([key, value])

    history_plot_path = RESULTADOS_DIR / "acuracia_treinamento_validacao_3classes.png" 
    save_history_plot(history, history_plot_path) 
    best_history = clip_history_to_best_epoch(history, melhor_epoca) 
    best_history_plot_path = RESULTADOS_DIR / "acuracia_treinamento_validacao_melhor_epoca.png"
    save_history_plot(best_history, best_history_plot_path) 

    print(f"\nO Arquivo DEFINITIVO para a FPGA foi salvo em: {caminho_melhor_modelo}") 
    print(f"Melhor época selecionada: {melhor_epoca}")
    print(f"Gráfico até a melhor época: {best_history_plot_path}")


if __name__ == "__main__":
    main()