#!/usr/bin/env python3

import sys
from pathlib import Path
import matplotlib.pyplot as plt
import torch
import torch.nn as nn
import hls4ml

# Garante que o Python encontre o script de treino local
sys.path.append(str(Path(__file__).resolve().parent))

# Importa os caminhos já padronizados (MODELS_DIR, RESULTS_DIR)
from treinar_cnn_fv import BASE_DIR, MODELS_DIR, RESULTS_DIR

CAMINHO_PESOS = MODELS_DIR / "cnn_fv_pytorch_melhor_3classes_PODADA.pt"


class VentricularFibrillationCNN(nn.Module):
    def __init__(self, c1=6, c2=12, c3=19):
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
            
            # AvgPool fixo em 40 para compatibilidade estrita com HLS
            nn.AvgPool1d(kernel_size=40),
        )
        self.classifier = nn.Sequential(
            nn.Flatten(),
            nn.Dropout(0.10),
            nn.Linear(c3, 3),
        )

    def forward(self, x):
        x = self.features(x)
        return self.classifier(x)


def main():
    print("--- INICIANDO FLUXO DE SINTESE DE ALTO NIVEL (HLS4ML) ---")

    if not CAMINHO_PESOS.exists():
        raise FileNotFoundError(f"Arquivo de pesos podado nao localizado: {CAMINHO_PESOS}")

    model = VentricularFibrillationCNN(c1=6, c2=12, c3=19)
    model.load_state_dict(torch.load(CAMINHO_PESOS, map_location="cpu", weights_only=True))
    model.eval()

    input_shape = (1, 1, 1000)

    config = hls4ml.utils.config_from_pytorch_model(
        model, 
        input_shape=input_shape, 
        granularity='name'
    )

    # Configuracoes globais de precisao e estratégia
    config['Model']['Precision'] = 'ap_fixed<16,6>'
    config['Model']['Strategy'] = 'Resource'
    config['Model']['ReuseFactor'] = 1 

    # Implementacao de precisao e reuso especificos por camada
    for layer in config['LayerName'].keys():
        if 'Linear' in layer or 'classifier' in layer:
            config['LayerName'][layer]['Precision'] = 'ap_fixed<18,8>'
            config['LayerName'][layer]['ReuseFactor'] = 57
            
        if 'features_0' in layer:  # Conv1
            config['LayerName'][layer]['ReuseFactor'] = 11
            
        if 'features_4' in layer:  # Conv2 (para contenção de uso de DSPs na Zynq)
            config['LayerName'][layer]['ReuseFactor'] = 42
            
        if 'features_8' in layer:  # Conv3
            config['LayerName'][layer]['ReuseFactor'] = 60

    # Atualizado para a pasta renomeada: hls/
    dir_saida_hls = BASE_DIR / "hls"
    
    hls_model = hls4ml.converters.convert_from_pytorch_model(
        model,
        input_shape=input_shape,
        hls_config=config,
        output_dir=str(dir_saida_hls),
        part='xc7z020clg400-1',
        io_type='io_stream'
    )

    # Perfilamento Numérico (Salvo em results/)
    try:
        from hls4ml.model.profiling import numerical
        fig, ax = plt.subplots(figsize=(10, 5))
        numerical(model=model, hls_model=hls_model, ax=ax)
        
        caminho_plot_perfil = RESULTS_DIR / "perfilamento_numerico_pesos_podados.png"
        plt.savefig(caminho_plot_perfil, dpi=150)
        plt.close()
        print(f"[INFO] Perfilamento numérico salvo em: {caminho_plot_perfil}")
    except ImportError:
        print("Aviso: Falha ao importar módulo de perfilamento do hls4ml (Verifique a versão).")
    except Exception as e:
        print(f"Aviso: Falha ao gerar o perfilamento numérico. Erro: {e}")

    print(f"\nGravacao dos arquivos C++ concluida em: {dir_saida_hls}")
    hls_model.write()

    print("\nExecutando sintese C no Vitis HLS. Aguarde...")
    hls_model.build(csim=False, synth=True, export=True)


if __name__ == "__main__":
    main()
