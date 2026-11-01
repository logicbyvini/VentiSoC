import torch
import torch.nn as nn
from treinar_cnn_fv import VentricularFibrillationCNN

# Este valor DEVE ser o mesmo que o RTL e o Testbench usarão (1000)
WINDOW_SIZE = 1000  

def exportar_modelo():
    print("[INFO] Instanciando a rede com os canais corretos da poda (6, 12, 19)...")
    # 1. CORREÇÃO: Canais iguais aos do script de treinamento!
    model = VentricularFibrillationCNN(c1=6, c2=12, c3=19)

    # 2. Carrega os pesos (Coloque o nome do arquivo final do seu treinamento aqui)
    # Recomendo usar o modelo que passou pelo fine-tuning final
    nome_arquivo_pesos = 'cnn_fv_podada_30.pt' # Ou mude para 'cnn_fv_pytorch_melhor_3classes_PODADA.pt'
    
    print(f"[INFO] Carregando pesos do arquivo: {nome_arquivo_pesos}")
    checkpoint = torch.load(nome_arquivo_pesos, map_location='cpu', weights_only=False)
    
    if isinstance(checkpoint, dict) and 'state_dict' in checkpoint:
        model.load_state_dict(checkpoint['state_dict'])
    elif isinstance(checkpoint, dict):
        model.load_state_dict(checkpoint)
    else:
        model = checkpoint

    # Coloca o modelo em modo de inferência (desliga Dropout, fixa BatchNorm)
    model.eval()

    # 3. Dummy input casando com [Batch=1, Channels=1, Length=WINDOW_SIZE]
    print(f"[INFO] Gerando TorchScript para janela de {WINDOW_SIZE} amostras...")
    example_input = torch.randn(1, 1, WINDOW_SIZE)

    # 4. Gera o TorchScript estático
    traced_module = torch.jit.trace(model, example_input)
    
    # Salva o modelo GOLDEN que o DPI-C vai ler
    traced_module.save("cnn_fv_golden.pt")
    
    print("[OK] Sucesso! O arquivo 'cnn_fv_golden.pt' esta pronto para a simulacao no Xcelium.")

if __name__ == "__main__":
    exportar_modelo()
