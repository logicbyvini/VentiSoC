# train.py
import os
import torch
import torch.optim as optim
from torch.utils.data import DataLoader
from sklearn.model_selection import train_test_split
from sklearn.metrics import confusion_matrix, f1_score, accuracy_score, recall_score
import numpy as np
import matplotlib.pyplot as plt 

# Importando dos os arquivos de arquitetura da CNN e dataset
from model import AFib_ASIC
from dsp_pipeline import fetch_and_window_physionet_data, ECGDataset

def evaluate_and_plot(model, test_loader, device):
    """
    Função de avaliação: Realiza o cálculo das métricas médicas e plota exemplos.
    Primeiramente, o método eval() configura o Module do Pytorch para o modo de
    avaliação, desligando o dropout e fixando a normalização de lote
    """
    print("\n 4 - Avaliação de Desempenho e Visualização ")
    model.eval() # Desliga Dropout e fixa BatchNorm
    
    y_true = []
    y_pred = []
    y_probs = []
    
    # Listas para guardar sinais para o plot
    plot_signals = []
    plot_trues = []
    plot_preds = []
    
    # Método de gerenciador de contexto que desabilita o cálculo de gradientes, economizando RAM e CPU
    with torch.no_grad(): 
        for inputs, labels in test_loader:
            inputs = inputs.to(device)
            labels = labels.to(device)
            
            # O output cru é um 'logit' (antes da sigmoid, devido ao BCEWithLogitsLoss)
            outputs = model(inputs)
            
            # Aplica a Sigmoid para ter a probabilidade entre 0 e 1
            probs = torch.sigmoid(outputs)
            
            # Threshold de 0.5 para a probabilidade visando a tomada de decisão
            preds = (probs > 0.5).float()
            
            y_true.extend(labels.cpu().numpy())
            y_pred.extend(preds.cpu().numpy())
            y_probs.extend(probs.cpu().numpy())
            
            # Guarda alguns sinais do primeiro batch para plotar depois
            if len(plot_signals) < 5: 
                plot_signals.extend(inputs.cpu().numpy())
                plot_trues.extend(labels.cpu().numpy())
                plot_preds.extend(preds.cpu().numpy())

    y_true = np.array(y_true).flatten()
    y_pred = np.array(y_pred).flatten()
    
    # Cálculo das métricas de desempenho
    # Sensibilidade (Recall para a classe 1 - AFib)
    sensitivity = recall_score(y_true, y_pred, pos_label=1)
    
    # Matriz de Confusão para derivar a Especificidade
    tn, fp, fn, tp = confusion_matrix(y_true, y_pred).ravel()
    specificity = tn / (tn + fp)
    
    f1 = f1_score(y_true, y_pred)
    acc = accuracy_score(y_true, y_pred)
    
    print(f"Acurácia Global:  {acc*100:.2f}%")
    print(f"F1-Score (AFib):  {f1*100:.2f}%")
    print(f"Sensibilidade:    {sensitivity*100:.2f}% (Evita Falsos Negativos)")
    print(f"Especificidade:   {specificity*100:.2f}% (Evita Falsos Positivos)")
    print(f"Matriz de Confusão: [VP: {tp} | FP: {fp} | VN: {tn} | FN: {fn}]")
    
    # Visualização e salvamento
    img_dir = "images_test"
    if not os.path.exists(img_dir):
        os.makedirs(img_dir)
        
    print(f"\nGerando gráficos de inferência no diretório '{img_dir}/'...")
    
    # Plota 4 sinais aleatórios avaliados
    for i in range(4):
        signal_array = plot_signals[i][0] # Pega o canal 0
        true_label = "AFib" if plot_trues[i] == 1 else "Normal"
        pred_label = "AFib" if plot_preds[i] == 1 else "Normal"
        
        plt.figure(figsize=(10, 4))
        plt.plot(signal_array, color='blue' if true_label == pred_label else 'red')
        plt.title(f"Teste HW/SW #{i+1} | Real: {true_label} | Inferência: {pred_label}")
        plt.xlabel("Amostras (300Hz)")
        plt.ylabel("Amplitude Normalizada")
        plt.grid(True)
        
        # Salva a imagem
        file_path = os.path.join(img_dir, f"inferencia_sinal_{i+1}.png")
        plt.savefig(file_path)
        plt.close()
        
    print("Imagens salvas com sucesso.")

def main():
    # 1. Buscar e processar os dados de ECG, por meio da declaração das duas listas que irão armazenar os
    # sinais de ECG após terem passado por todo aquele conjunto de etapas de pré-processamento.
    print("1- Extração dos sinais de ECG e aplicação das etapas de processamento")
    X_full, y_full = fetch_and_window_physionet_data(target_fs=300, window_sec=5)
    
    # 2. Divisão de dados de testes e dados de treinamento, conforme o artigo de referência (80% Treino, 20% Teste)
    # A função train_test_split() recebe como parâmetro os arrays, o tamanho destinado ao conjunto de dados para teste,  
    # a seed do gerador de números pseudoaleatórios garantindo reprodutibilidade e stratify que garante que a mesma 
    # proporção de AFib vá para treino e teste
    X_train, X_test, y_train, y_test = train_test_split(X_full, y_full, test_size=0.2, random_state=42, stratify=y_full)
    
    print(f"\nTreino: {len(X_train)} janelas | Teste: {len(X_test)} janelas")
    
    # 3. Tratamento de Desbalanceamento (Função de custo)
    num_afib = np.sum(y_train == 1)
    num_normal = np.sum(y_train == 0)
    print(f"Desbalanceamento no Treino - AFib: {num_afib} | Normal: {num_normal}")

    # O pos_weight é a razão entre amostras de ritmo normal e fibrilação atrial
    # A rede será punida 3 vezes mais se errar um caso de AFib se a proporção for de 3 pra 1 por exemplo
    # , por meio da passagem dessa razão para  a função torch.tensor() e posteriormente, para a função de perda BCEWithLogitsLoss()
    pos_weight_val = num_normal / max(1, num_afib)	# evitando divisão por 0 passando o valor 1 em max()
    pos_weight_tensor = torch.tensor([pos_weight_val], dtype=torch.float32)
    print(f"Peso aplicado à classe AFib (pos_weight): {pos_weight_val:.2f}")
    
    # 4. Criação dos DataLoaders, passando os sinais de ECG separados em conjunto de teste e treinamento para a função
    # ECGDataset que converte o formato desses sinais para aquele que é aceito pelo Pytorch
    train_dataset = ECGDataset(X_train, y_train)
    test_dataset = ECGDataset(X_test, y_test)
    
    # Batch_size=32 conforme a Tabela IV do artigo de referência, com shuffle ativado, as janelas são embaralhadas, evitando
    # overfitting da rede
    train_loader = DataLoader(train_dataset, batch_size=32, shuffle=True)
    test_loader = DataLoader(test_dataset, batch_size=32, shuffle=False)

    # Verifica se alguma GPU da NVIDIA está disponível por meio do CUDA(Computer Unified Device Architecture)
    print("\n 2 - Inicialização do modelo e otimizador")
    device = torch.device("cuda" if torch.cuda.is_available() else "cpu")
    print(f"Treinando na unidade: {device}")

    # O método .to(device) realiza a transferência do modelo à GPU da NVIDIA por meio do CUDA
    model = AFib_ASIC().to(device)
    
    # Exibe total de parâmetros
    total_params = sum(p.numel() for p in model.parameters() if p.requires_grad)
    print(f"Total de parâmetros treináveis: {total_params}")
    
    # Função de perda usada no treinamento, uma mistura de camada Sigmoid com a BCE(Binaty Cross Entropy)
    criterion = torch.nn.BCEWithLogitsLoss(pos_weight=pos_weight_tensor.to(device))
    
    # O artigo de referência sugere um learning rate de 0.001.
    # O valor de 0.001 foi designado visando estabilidade
    optimizer = optim.Adam(model.parameters(), lr=0.001, weight_decay=0.000001)

    epochs = 10
    print(f"\n 3 - Iniciando loop de treinamento com {epochs} épocas")

    # A quantidade de épocas corresponde ao número de vezes que a rede percorreu todas janelas
    # que compõe o dataset e por isso, um loop externo ao número de épocas é feito para iterar
    # o número de épocas estipuladas. O método .to(device) envia as entradas e labels à GPU
    for epoch in range(epochs):
        model.train()
        running_loss = 0.0

        for inputs, labels in train_loader:
            inputs, labels = inputs.to(device), labels.to(device)

	    # O método optimizer.zero_grad() realiza a reinicialização dos parâmetros do otimizador
            optimizer.zero_grad()
            outputs = model(inputs)
            loss = criterion(outputs, labels)
            
            loss.backward()
            optimizer.step()

            running_loss += loss.item()

        # Calcula a média da loss no final da época
        avg_loss = running_loss / len(train_loader)
        print(f"Época [{epoch+1}/{epochs}] | Loss Média de Treino: {avg_loss:.4f}")

    print("\nTreinamento finalizado")
    
    # Prepara pasta para salvar (como você queria trabalhar com OS)
    if not os.path.exists("weights"):
        os.makedirs("weights")
    
    # Salva os pesos Float32 (Passo necessário antes da Quantização INT8)
    torch.save(model.state_dict(), "weights/afib_cnn_poc.pth")
    print("Pesos salvos em 'weights/afib_cnn_poc.pth'. Prontos para avaliação e quantização.")
    
    # Avaliação após o treinamento
    evaluate_and_plot(model, test_loader, device)

if __name__ == "__main__":
    main()
