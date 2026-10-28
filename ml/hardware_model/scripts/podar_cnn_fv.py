#!/usr/bin/env python3

import sys
from pathlib import Path
import torch

# Garante que o Python encontre o script de treino local
sys.path.append(str(Path(__file__).resolve().parent))

# Importa a classe da rede e o caminho padronizado da pasta de modelos
try:
    from treinar_cnn_fv import VentricularFibrillationCNN, MODELS_DIR
except ImportError:
    print("[ERRO] Não foi possível importar 'treinar_cnn_fv'. Verifique os caminhos.")
    sys.exit(1)


# Magnitude-based Filter Pruning (Poda de Filtros Baseada em Magnitude L1)
def get_topk_indices(weight_tensor, keep_ratio):
    """
    Calcula a norma L1 de cada filtro e retorna os índices dos melhores (keep_ratio).
    O tensor de Conv1d tem o formato: (out_channels, in_channels, kernel_size).
    A norma L1 é a soma dos valores absolutos, identificando filtros de menor impacto.
    """
    # Soma absoluta nas dimensões de entrada e tamanho do kernel
    l1_norms = torch.sum(torch.abs(weight_tensor), dim=(1, 2))
    
    num_keep = max(1, int(weight_tensor.shape[0] * keep_ratio))
    # Pega os índices dos 'num_keep' filtros com as maiores normas L1
    _, indices = torch.topk(l1_norms, num_keep)
    
    # Ordena os índices para manter a consistência topológica da rede
    return torch.sort(indices)[0]


def main():
    # 1. Carregar o modelo original completo treinado
    caminho_modelo_original = MODELS_DIR / "cnn_fv_pytorch_melhor_3classes.pt"
    
    if not caminho_modelo_original.exists():
        print(f"[ERRO CRÍTICO] Modelo original não encontrado em: {caminho_modelo_original}")
        print("Treine ou posicione o modelo base antes de executar a poda.")
        sys.exit(1)

    print(f"Lendo modelo original de: {caminho_modelo_original}")
    modelo_original = VentricularFibrillationCNN(c1=16, c2=32, c3=48)
    modelo_original.load_state_dict(torch.load(caminho_modelo_original, weights_only=True))
    state_dict = modelo_original.state_dict()

    taxa_retencao = 0.40  # Mantém 40% dos filtros, poda 60%
    print(f"Iniciando poda estruturada. Retendo {taxa_retencao*100:.0f}% dos filtros...")

    # --- REDUÇÃO DA CAMADA 1 ---
    w1 = state_dict['features.0.weight']
    idx1 = get_topk_indices(w1, taxa_retencao)
    c1_new = len(idx1)
    
    state_dict['features.0.weight'] = w1[idx1, :, :]  # Corta a saída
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
    # Com AdaptiveAvgPool1d, a entrada do Linear é exatamente a saída da Camada 3
    w_fc_new = w_fc[:, idx3] 
    state_dict['classifier.2.weight'] = w_fc_new
    # O bias do FC fica intacto (continua com 3 saídas para as classes médicas)

    print(f"\nResumo da Redução de Hardware (Filtros):")
    print(f"Camada 1: 16 -> {c1_new}")
    print(f"Camada 2: 32 -> {c2_new}")
    print(f"Camada 3: 48 -> {c3_new}")

    # 3. Salva o novo arquivo podado em models/
    caminho_modelo_podado = MODELS_DIR / "cnn_fv_podada_30.pt"
    torch.save(state_dict, caminho_modelo_podado)
    print(f"\nModelo podado salvo com sucesso em:\n -> {caminho_modelo_podado}")
    print("Pronto para a etapa de Fine-Tuning!")


if __name__ == "__main__":
    main()
