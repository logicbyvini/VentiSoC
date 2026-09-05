import wfdb
import matplotlib.pyplot as plt
import numpy as np

# 1. Baixa os dados reais do PhysioNet
# Registro 418 da base 'vfdb'
signals, fields = wfdb.rdsamp('418', pn_dir='vfdb')
ecg_raw = signals[:, 0] # Pega o canal 0
fs = fields['fs']       # 250 Hz

# 2. Define as janelas de 5 segundos baseadas nas anotações do arquivo
# (Para o 418, o ritmo normal está no início e a VF começa depois)
# Exemplo de trecho normal (de 10s a 15s)
start_norm = int(10 * fs)
end_norm = int(15 * fs)
ecg_normal = ecg_raw[start_norm:end_norm]

# Exemplo de trecho de VF (de 300s a 305s - trecho caótico)
start_vf = int(300 * fs)
end_vf = int(305 * fs)
ecg_vf = ecg_raw[start_vf:end_vf]

# Cria o vetor de tempo para o eixo X (0 a 5 segundos)
tempo = np.linspace(0, 5, len(ecg_normal))

# --- GERA A FIGURA DO ECG NORMAL ---
plt.figure(figsize=(10, 4)) # Define tamanho da imagem
plt.plot(tempo, ecg_normal, color='black', linewidth=1)
plt.title('Ritmo Sinusal Normal (Dados Reais PhysioNet vfdb/418)')
plt.ylabel('Voltagem (mV)')
plt.xlabel('Tempo (segundos)')
plt.grid(True, which='both', linestyle='--', linewidth=0.5)
plt.ylim(-1.5, 2.0) # Ajusta o eixo Y para centralizar a onda
# Salva em formato vetorial .pdf para máxima qualidade no TCC
plt.savefig('ecg_normal.pdf', format='pdf', bbox_inches='tight')
print("Imagem 'ecg_normal.pdf' gerada.")

# --- GERA A FIGURA DA FIBRILAÇÃO VENTRICULAR ---
plt.figure(figsize=(10, 4))
plt.plot(tempo, ecg_vf, color='red', linewidth=1) # Usando vermelho para destacar o perigo
plt.title('Fibrilação Ventricular (Dados Reais PhysioNet vfdb/418)')
plt.ylabel('Voltagem (mV)')
plt.xlabel('Tempo (segundos)')
plt.grid(True, which='both', linestyle='--', linewidth=0.5)
plt.ylim(-1.5, 2.0) # Mantém a mesma escala para comparação justa
plt.savefig('ecg_fibrilacao.pdf', format='pdf', bbox_inches='tight')
print("Imagem 'ecg_fibrilacao.pdf' gerada.")

plt.show() # Mostra na tela