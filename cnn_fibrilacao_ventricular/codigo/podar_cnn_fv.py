#!/usr/bin/env python3

import torch
from pathlib import Path
import sys

# Importa a classe recém-parametrizada e o diretório de onde o modelo foi salvo
try:
    from treinar_cnn_fv import VentricularFibrillationCNN, MODELOS_DIR
except ImportError:
    print("Erro: Certifique-se de executar este script na mesma pasta do treinar_cnn_fv.py")
    sys.exit(1)

# Magnitude-based Filter Pruning (Poda de Filtros Baseada em Magnitude)
def get_topk_indices(weight_tensor, keep_ratio):
    # A norma L1 é a soma dos valor absolutos dos componentes de um determinado vetor. Ela induz a esparsidade, ou seja, anula pesos considerados
    # irrelevantes para a extração de características.
    """
    Calcula a norma L1 de cada filtro e retorna os índices dos melhores (keep_ratio).
    O tensor de Conv1d tem o formato: (out_channels, in_channels, kernel_size)
    """
    # Soma absoluta (Norma L1) nas dimensões de entrada e tamanho do kernel
    l1_norms = torch.sum(torch.abs(weight_tensor), dim=(1, 2))
    
    num_keep = max(1, int(weight_tensor.shape[0] * keep_ratio))
    # Pega os índices dos 'num_keep' filtros com as maiores normas L1
    _, indices = torch.topk(l1_norms, num_keep)
    
    # Ordena os índices para manter a topologia original da rede
    return torch.sort(indices)[0]

def main():
    # 1. Carregar o modelo original completo treinado
    caminho_modelo_original = MODELOS_DIR / "cnn_fv_pytorch_melhor_3classes.pt"
    
    print(f"Lendo modelo original de: {caminho_modelo_original}")
    modelo_original = VentricularFibrillationCNN(c1=16, c2=32, c3=48)
    modelo_original.load_state_dict(torch.load(caminho_modelo_original, weights_only=True))
    state_dict = modelo_original.state_dict()

    taxa_retencao = 0.40 # Mantém 70%, Poda 30%
    print(f"Iniciando poda estruturada. Retendo {taxa_retencao*100}% dos filtros...")

    # --- REDUÇÃO DA CAMADA 1 ---
    w1 = state_dict['features.0.weight']
    idx1 = get_topk_indices(w1, taxa_retencao)
    c1_new = len(idx1)
    
    state_dict['features.0.weight'] = w1[idx1, :, :] # Corta a saída
    state_dict['features.1.weight'] = state_dict['features.1.weight'][idx1]
    state_dict['features.1.bias'] = state_dict['features.1.bias'][idx1]
    state_dict['features.1.running_mean'] = state_dict['features.1.running_mean'][idx1]
    state_dict['features.1.running_var'] = state_dict['features.1.running_var'][idx1]

    # --- REDUÇÃO DA CAMADA 2 ---
    w2 = state_dict['features.4.weight']
    idx2 = get_topk_indices(w2, taxa_retencao)
    c2_new = len(idx2)

    w2_new = w2[idx2, :, :]      # Corta a saída para se adequar a C2
    w2_new = w2_new[:, idx1, :]  # Corta a entrada para aceitar o C1 podado
    state_dict['features.4.weight'] = w2_new
    
    state_dict['features.5.weight'] = state_dict['features.5.weight'][idx2]
    state_dict['features.5.bias'] = state_dict['features.5.bias'][idx2]
    state_dict['features.5.running_mean'] = state_dict['features.5.running_mean'][idx2]
    state_dict['features.5.running_var'] = state_dict['features.5.running_var'][idx2]

    # --- REDUÇÃO DA CAMADA 3 ---
    w3 = state_dict['features.8.weight']
    idx3 = get_topk_indices(w3, taxa_retencao)
    c3_new = len(idx3)

    w3_new = w3[idx3, :, :]      # Corta a saída para se adequar a C3
    w3_new = w3_new[:, idx2, :]  # Corta a entrada para aceitar o C2 podado
    state_dict['features.8.weight'] = w3_new

    state_dict['features.9.weight'] = state_dict['features.9.weight'][idx3]
    state_dict['features.9.bias'] = state_dict['features.9.bias'][idx3]
    state_dict['features.9.running_mean'] = state_dict['features.9.running_mean'][idx3]
    state_dict['features.9.running_var'] = state_dict['features.9.running_var'][idx3]

    # --- REDUÇÃO DO CLASSIFICADOR LINEAR ---
    w_fc = state_dict['classifier.2.weight']
    # Como usamos AdaptiveAvgPool1d, a entrada do Linear é exatamente a saída da Camada 3
    w_fc_new = w_fc[:, idx3] 
    state_dict['classifier.2.weight'] = w_fc_new
    # O bias do FC fica intacto pois continuamos tendo 3 classes de saída médicas

    print(f"\nResumo da Redução de Hardware (Filtros):")
    print(f"Camada 1: 16 -> {c1_new}")
    print(f"Camada 2: 32 -> {c2_new}")
    print(f"Camada 3: 48 -> {c3_new}")

    # 3. Salvar o novo arquivo .pt fisicamente menor
    caminho_modelo_podado = MODELOS_DIR / "cnn_fv_podada_30.pt"
    torch.save(state_dict, caminho_modelo_podado)
    print(f"\nArma cirúrgica criada e salva em: {caminho_modelo_podado}")
    print("Agora você tem um modelo menor pronto para ser instanciado e sofrer o Fine-Tuning!")

if __name__ == "__main__":
    main()