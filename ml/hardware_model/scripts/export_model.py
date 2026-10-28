#!/usr/bin/env python3
import sys
from pathlib import Path
import torch
import torch.nn as nn

# Garante que o Python encontre o script de treino local mesmo se executado da raiz do projeto
sys.path.append(str(Path(__file__).resolve().parent))

# Importa a topologia da rede e a pasta já padronizada (MODELS_DIR) do script de treino
from treinar_cnn_fv import VentricularFibrillationCNN, MODELS_DIR

# -------------------------------------------------------------
# ALERTA DE SINCRONIA HW/SW: 
# Esse valor TEM que bater com o shortint ecg_data_in[1000] no SystemVerilog.
WINDOW_SIZE = 1000  
# -------------------------------------------------------------

def exportar_modelo():
    print("[INFO] Instanciando a rede com a arquitetura podada (6, 12, 19)...")
    model = VentricularFibrillationCNN(c1=6, c2=12, c3=19)

    caminho_arquivo_pesos = MODELS_DIR / "cnn_fv_pytorch_melhor_3classes_PODADA.pt"
    
    if not caminho_arquivo_pesos.exists():
        print(f"[ERRO CRÍTICO] Arquivo não localizado: {caminho_arquivo_pesos}")
        sys.exit(1)

    print(f"[INFO] Carregando pesos do arquivo: {caminho_arquivo_pesos}")
    
    # Carregamento robusto validando estado do dicionário
    checkpoint = torch.load(caminho_arquivo_pesos, map_location='cpu', weights_only=True)
    
    if isinstance(checkpoint, dict) and 'state_dict' in checkpoint:
        model.load_state_dict(checkpoint['state_dict'])
    else:
        model.load_state_dict(checkpoint)

    # Coloca no modo avaliação (MUITO importante: trava Batch Norm e desliga Dropout)
    model.eval()

    print(f"[INFO] Gerando TorchScript para janela fixa de {WINDOW_SIZE} amostras...")
    
    # Cria um tensor de entrada fictício do tamanho exato esperado pelo Verilog DPI-C
    example_input = torch.randn(1, 1, WINDOW_SIZE)

    # O PyTorch rastreia (trace) as operações cravando o tamanho interno das matrizes (ex: AvgPool para 40 amostras)
    traced_module = torch.jit.trace(model, example_input)
    
    # Este é o arquivo que a libtorch no C++ / DPI-C vai carregar!
    output_path = MODELS_DIR / "cnn_fv_golden.pt"
    traced_module.save(str(output_path))
    
    print(f"[OK] Sucesso! O arquivo '{output_path}' está pronto para ser injetado no Scoreboard.")

if __name__ == "__main__":
    exportar_modelo()
