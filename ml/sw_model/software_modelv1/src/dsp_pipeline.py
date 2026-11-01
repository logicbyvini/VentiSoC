# Pipeline de pré-processamento de sinais de ECG e construção de dataset
# DSP em software, extração PhysioNet, balanceamento de Classes
# Preparação de dados para treinamento de ASIC - TSMC 65nm

import numpy as np
import wfdb
from scipy import signal
import torch
from torch.utils.data import Dataset, DataLoader
from sklearn.model_selection import train_test_split
import warnings

warnings.filterwarnings('ignore') # Ignora warnings do wfdb de anotações complexas

# Estas funções replicam o comportamento do firmware em C que rodará no microcontrolador.

def butter_highpass_filter(data, cutoff, fs, order=4):
    """
    Filtro Passa-Alta Butterworth para remover a linha de base referente a respiração.
    Recebe a frequência normalizada pela frequência de Nyquist, configurado como passa-alta
    com ordem 4, a partir da função signal.butter().Usa filtfilt (filtro linear digital)
    que percorre o sinal de frente para trás e de trás para frente visando uma
    distorção de fase zero. A função retorna a saída desse filtro 
    https://docs.scipy.org/doc/scipy/reference/generated/scipy.signal.butter.html
    https://docs.scipy.org/doc/scipy/reference/generated/scipy.signal.filtfilt.html
    """
    nyq = 0.5 * fs
    normal_cutoff = cutoff / nyq
    # Parâmetros b (numerador) e a (denominador) do filtro IIR
    b, a = signal.butter(order, normal_cutoff, btype='high', analog=False)
    filtered_data = signal.filtfilt(b, a, data)
    return filtered_data

def preprocess_ecg_segment(segment, orig_fs, target_fs=300):
    """
    Executa o conjunto de etapas de processamento definidas na arquitetura., iniciando-se
    pela etapa de filtragem da linha de base. Após isso, a subamostragem é realizada de
    forma segura de maneira que um filtro antialiasing foi aplicado a partir da função
    signal.resample() que realiza a subamostragem a partir do preenchimento com zeros ou
    encurtamento. Por fim, a normalização Z-score, visando maior estabilidade durante o
    treinamento.
    https://docs.scipy.org/doc/scipy/reference/generated/scipy.signal.resample.html
    """
    # 1. Filtragem da linha de base (0.5 Hz preserva as ondas P com melhor eficácia)
    filtered = butter_highpass_filter(segment, cutoff=0.5, fs=orig_fs, order=4)
    
    # 2. Subamostragem (Downsampling/Upsampling para 300Hz de frequência de amostragem alvo)
    if orig_fs != target_fs:
        num_samples = int(len(filtered) * target_fs / orig_fs)
        resampled = signal.resample(filtered, num_samples)
    else:
        resampled = filtered
        
    # 3. Normalização Z-score (Média 0, Desvio Padrão 1)
    # Evita que a rede neural seja afetada pelo ganho do eletrodo (amplitude)
    mean_val = np.mean(resampled)
    std_val = np.std(resampled)
    if std_val > 0:
        normalized = (resampled - mean_val) / std_val
    else:
        normalized = resampled # Evita divisão por zero em trechos com amplitude nula
        
    return normalized

# Extração de dados da Physionet

def fetch_and_window_physionet_data(target_fs=300, window_sec=5):
    """
    Faz o download via API WFDB de amostras selecionadas do PhysioNet,
    aplica o DSP e divide em janelas de 1500 amostras (300Hz * 5s). A base
    de dados WFDB contém os sinais de fibrilação atrial rotulados como 'afdb',
    os quais são lidos por meio da função wfdb.rdrecord(). O arquivo de anotação
    é lido pela função wfdb.rdann() e um objeto é retornado com os metadados associados
    a esses sinais. Logo em seguida, por ter apenas um único canal, a função record.p_signal.flatten()
    foi utilizada para a conversão da matriz de sinais em uma série temporal de ECG. Logo em seguida,
    os sinais são divididos conforme a quantidade de amostras por janela (1500) e em seguida, os sinais
    são passados como argumento da função referente às etapas de pré-processamento dos segmentos de ECG
    e anexados às listas X_data e y_label.
    """
    X_data = []
    y_label = []
    window_samples = target_fs * window_sec # 300 * 5 = 1500 amostras!
    
    print("Iniciando extração e DSP de dados. Isso pode levar alguns minutos...")
    
    # Classe 1: Fibrilação Atrial (Banco AFDB)
    # Utilizando os registros '04015' e '04043'.
    
    afdb_records = ['04015', '04043']
    for rec in afdb_records:
        # Realização das leituras para retornar os sinais com os descritores em objetos Record ou Multirecord
        record = wfdb.rdrecord(rec, pn_dir='afdb', channels=[0])
        annotation = wfdb.rdann(rec, 'atr', pn_dir='afdb')
        
        # Conversão da matriz de sinais em um array contúnuo 1D (série temporal) e definição da frequência de amostragem
        # da gravação
        sig = record.p_signal.flatten()
        fs = record.fs
        
        # Simulação: Pegando blocos sequenciais para montar o dataset inicial
        for i in range(0, len(sig) - int(window_sec*fs), int(window_sec*fs)):
            raw_segment = sig[i:i+int(window_sec*fs)]
            # Verifica se não tem ruído (NaN/Not a number, conforme a IEEE 754, equivale a infinito) conforme a referência
            # https://numpy.org/devdocs/reference/generated/numpy.isnan.html
            if not np.isnan(raw_segment).any():
                clean_seg = preprocess_ecg_segment(raw_segment, orig_fs=fs, target_fs=target_fs)

		# Verificando novamente a quantidade de amostras por segurança e adicionando às listas declaradas a série
		# pré-processada e sua respectiva classe para o label também declarado
                if len(clean_seg) == window_samples:
                    X_data.append(clean_seg)
                    y_label.append(1) # Fibrilação atrial (classe positiva)
                    
            if len(X_data) >= 1000: 
            	break # Limite para não estourar a RAM durante o teste
            
    # Classe 0: Ritmo normal sinusal (Banco de dados NSRDB)
    nsrdb_records = ['16265', '16420']
    for rec in nsrdb_records:
        record = wfdb.rdrecord(rec, pn_dir='nsrdb', channels=[0])
        sig = record.p_signal.flatten()
        fs = record.fs
        
        for i in range(0, len(sig) - int(window_sec*fs), int(window_sec*fs)):
            raw_segment = sig[i:i+int(window_sec*fs)]
            if not np.isnan(raw_segment).any():
                clean_seg = preprocess_ecg_segment(raw_segment, orig_fs=fs, target_fs=target_fs)
                if len(clean_seg) == window_samples:
                    X_data.append(clean_seg)
                    y_label.append(0) # Ritmo sinusal normal (classe negativa)
                    
            # Adicionamos mais normais para simular o desbalanceamento real
            if len(y_label) - sum(y_label) >= 3000: 
            	break
            
    return np.array(X_data), np.array(y_label)

# Classe Dataset Pytorch

class ECGDataset(Dataset):
    """
    Dataset PyTorch formatado para hardware-aware CNN (1D).
    Espera matriz X no formato [N, 1, 1500] e Y [N, 1].
    Passando os parâmetros de dados e tipos de dados esperados
    dentro da função torch.tensor() é possível realizar o arranjamento
    dos dados dentro desse formato esperado.
    """
    def __init__(self, X, y):
        # Converte para tensores Float32 por meio do parâmetro dtype para o treinamento PyTorch
        # O Tensor deve ter formato (Batch, Channels, Length) -> (N, 1, 1500). A função unsqueeze
        # insere uma dimensão adicional no centro do conjunto referente à quantidade de canais de ECG(1)
        self.X = torch.tensor(X, dtype=torch.float32).unsqueeze(1) 
        self.y = torch.tensor(y, dtype=torch.float32).unsqueeze(1)
        
    def __len__(self):
        return len(self.X)
    
    def __getitem__(self, idx):
        return self.X[idx], self.y[idx]
