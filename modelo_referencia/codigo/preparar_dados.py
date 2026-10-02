"""
Extrator Oficial de Dados PhysioNet - TCC Hardware CNN
Base alvo inicial: MIT-BIH Malignant Ventricular Ectopy Database (vfdb)
Frequência: 250Hz | Janela: 5s (1250 amostras)
"""

import os
import wfdb
import numpy as np

# Diretórios baseados na sua estrutura
DIR_DADOS_BRUTOS = "../dados_physionet/vfdb"
DIR_ARRAYS = "../dados_numpy"

os.makedirs(DIR_DADOS_BRUTOS, exist_ok=True)
os.makedirs(DIR_ARRAYS, exist_ok=True)

# Parâmetros do Algoritmo 1 do Artigo
FS = 250
WINDOW_SIZE = FS * 5  # 1250 amostras (5 segundos)
OVERLAP_VT_VF = int(WINDOW_SIZE * 0.20)  # 20% de overlap (250 amostras)
STRIDE_VT_VF = WINDOW_SIZE - OVERLAP_VT_VF # Salto de 1000 amostras
STRIDE_NORMAL = WINDOW_SIZE              # Salto de 1250 amostras (sem overlap)

def baixar_base_vfdb():
    print(f"\n[1/4] Baixando a base MIT-BIH VFDB da PhysioNet...")
    print("Isso pode demorar alguns minutos dependendo da sua internet.")
    # Baixa a base inteira para o diretório local (arquivos .dat, .hea, .atr)
    wfdb.dl_database('vfdb', dl_dir=DIR_DADOS_BRUTOS)
    print("[INFO] Download concluído!")

def processar_paciente(record_name):
    """
    Lê o sinal e as anotações de ritmo de um paciente específico.
    Retorna os segmentos extraídos (X) e suas classes (y).
    """
    record_path = os.path.join(DIR_DADOS_BRUTOS, record_name)
    
    # Lê os sinais (usaremos o canal 0) e as anotações
    try:
        record = wfdb.rdrecord(record_path)
        annotation = wfdb.rdann(record_path, 'atr')
    except Exception as e:
        print(f"[Aviso] Erro ao ler {record_name}: {e}")
        return [], []

    sinal_completo = record.p_signal[:, 0] # Pegando apenas o primeiro canal (Lead 1)
    
    X_list = []
    y_list = []
    
    # As anotações de ritmo na PhysioNet usam o símbolo '+' e armazenam o ritmo em 'aux_note'
    # Exemplo: '(VF', '(N', '(VT'
    rhythm_changes = [i for i, sym in enumerate(annotation.symbol) if sym == '+']
    
    for i in range(len(rhythm_changes)):
        start_idx = annotation.sample[rhythm_changes[i]]
        
        # Pega o fim do ritmo (ou o final do sinal se for o último)
        if i + 1 < len(rhythm_changes):
            end_idx = annotation.sample[rhythm_changes[i+1]]
        else:
            end_idx = len(sinal_completo)
            
        aux_note = annotation.aux_note[rhythm_changes[i]]
        
        # Classificação baseada no artigo
        # Classe 0: VT/VF (Fibrilação/Taquicardia Ventricular)
        # Classe 1: Non-VT/VF (Ritmo Normal ou outras arritmias)
        if '(VF' in aux_note or '(VT' in aux_note or '(VFL' in aux_note:
            label = 0
            stride = STRIDE_VT_VF
        else:
            label = 1
            stride = STRIDE_NORMAL
            
        # Segmentação usando Sliding Window (Janelamento)
        for window_start in range(start_idx, end_idx - WINDOW_SIZE + 1, stride):
            window_end = window_start + WINDOW_SIZE
            segmento = sinal_completo[window_start:window_end]
            
            X_list.append(segmento)
            y_list.append(label)

    return X_list, y_list

def main():
    # 1. Verifica se os arquivos já foram baixados, se não, baixa.
    records_disponiveis = [f for f in os.listdir(DIR_DADOS_BRUTOS) if f.endswith('.dat')]
    if not records_disponiveis:
        baixar_base_vfdb()
    
    # Pega os nomes dos registros (ex: '418', '602', etc) sem a extensão
    records = list(set([f.split('.')[0] for f in os.listdir(DIR_DADOS_BRUTOS) if f.endswith('.dat')]))
    records.sort()
    
    print(f"\n[2/4] Extraindo janelas de 5 segundos de {len(records)} pacientes...")
    X_total, y_total = [], []
    
    for rec in records:
        X_paciente, y_paciente = processar_paciente(rec)
        X_total.extend(X_paciente)
        y_total.extend(y_paciente)
        print(f" -> Paciente {rec} processado: {len(X_paciente)} segmentos extraídos.")
        
    X_total = np.array(X_total)
    y_total = np.array(y_total)
    
    print(f"\n[3/4] Distribuição bruta (Antes da classe de Ruído):")
    print(f" -> VT/VF (Classe 0): {np.sum(y_total == 0)}")
    print(f" -> Non-VT/VF (Classe 1): {np.sum(y_total == 1)}")
    
    # 4. Salvar os arrays Numpy
    path_x = os.path.join(DIR_ARRAYS, 'X_real_data.npy')
    path_y = os.path.join(DIR_ARRAYS, 'y_real_labels.npy')
    
    print(f"\n[4/4] Salvando matrizes reais em {DIR_ARRAYS}...")
    np.save(path_x, X_total)
    np.save(path_y, y_total)
    print("[SUCESSO] Dados extraídos e salvos! Agora você pode rodar o treinamento real.")

if __name__ == "__main__":
    main()
