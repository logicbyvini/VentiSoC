# model.py
# Modelo de CNN voltada para a detecção de fibrilação atrial a partir do modelo
# de referência encontrado no artigo da mestra em engenharia bioeletrônica Nabasmita Phukan
# Adaptado para implementação em ASIC (Hardware-Aware) - TSMC 65nm

import torch
import torch.nn as nn

# nn.Module: Classe base para todos os módulos de redes neurais no PyTorch.
# Método __init__: Construtor da classe, onde instanciamos as camadas com seus parâmetros.
class AFib_ASIC(nn.Module):
    def __init__(self):
        super(AFib_ASIC, self).__init__()

        # Bloco 1
        # Convolução 1D: torch.nn.Conv1d
        # https://docs.pytorch.org/docs/stable/generated/torch.nn.Conv1d.html
        # in_channels=1 (sinal de ECG único), out_channels=8 (filtros), kernel_size=5.
        self.conv1 = nn.Conv1d(in_channels=1, out_channels=8, kernel_size=5, stride=1, padding=2)

        # Normalização em Lote: torch.nn.BatchNorm1d
        # Acelera o treinamento. NOTA DE HARDWARE: Na fase de quantização, 
        # esses pesos serão fundidos (folded) aos pesos da convolução. Custo zero no RTL.
        self.bn1 = nn.BatchNorm1d(8)

        # Função de Ativação: torch.nn.ReLU
        # Otimizada para hardware (se x < 0, x = 0). Custo: Apenas um comparador/Mux no Datapath.
        self.relu1 = nn.ReLU()

        # Max Pooling: torch.nn.MaxPool1d
        # Reduz a dimensionalidade temporal.
        self.pool1 = nn.MaxPool1d(kernel_size=3, stride=3)

        # Bloco 2
        self.conv2 = nn.Conv1d(in_channels=8, out_channels=16, kernel_size=5, stride=1, padding=2)
        self.bn2 = nn.BatchNorm1d(16)
        self.relu2 = nn.ReLU()
        self.pool2 = nn.MaxPool1d(kernel_size=3, stride=3)

        # Bloco 3
        self.conv3 = nn.Conv1d(in_channels=16, out_channels=32, kernel_size=5, stride=1, padding=2)
        self.bn3 = nn.BatchNorm1d(32)
        self.relu3 = nn.ReLU()
        self.pool3 = nn.MaxPool1d(kernel_size=3, stride=3)

        # Classificador Final (Hardware-Optimized)
        # Substitui 3 camadas densas pesadas. Tira a média de cada um dos 32 canais.
        self.global_avg_pool = nn.AdaptiveAvgPool1d(1)

        # Camada Linear/Densa Final: torch.nn.Linear
        # in_features=32 (vindo do GAP), out_features=1 (Classificação Binária).
        # Saída > 0 = AFib ; Saída < 0 = Normal.
        self.fc = nn.Linear(in_features=32, out_features=1)

    def forward(self, x):
        # x.shape de entrada esperado: [Batch, Canais=1, Amostras=1500]
        x = self.conv1(x)
        x = self.bn1(x)
        x = self.relu1(x)
        x = self.pool1(x)

        x = self.conv2(x)
        x = self.bn2(x)
        x = self.relu2(x)
        x = self.pool2(x)

        x = self.conv3(x)
        x = self.bn3(x)
        x = self.relu3(x)
        x = self.pool3(x)

        x = self.global_avg_pool(x)
        x = torch.flatten(x, 1) 
        x = self.fc(x)
        
        return x
