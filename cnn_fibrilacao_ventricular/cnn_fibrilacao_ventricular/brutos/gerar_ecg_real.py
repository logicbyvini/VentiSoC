import wfdb
import numpy as np

# Configurações
registro = '100'        # Paciente 100 (Ritmo sinusal normal)
segundos = 10           # Tempo de simulação
freq_amostragem = 360   # MIT-BIH opera a 360 Hz
num_amostras = segundos * freq_amostragem

print(f"Baixando dados do MIT-BIH (Registro {registro})...")
# Baixa o registro diretamente do servidor do PhysioNet
record = wfdb.rdrecord(registro, pn_dir='mitdb', sampto=num_amostras)

# Extrai o sinal da Derivação MLII (Canal 0)
sinal_bruto = record.p_signal[:, 0]

# Normalização para 8 bits (0 a 255) para casar com o seu hardware
sinal_min = np.min(sinal_bruto)
sinal_max = np.max(sinal_bruto)
sinal_8bits = np.round(((sinal_bruto - sinal_min) / (sinal_max - sinal_min)) * 255).astype(int)

# Geração do Header File em C
header_filename = "mit_ecg_data.h"
with open(header_filename, 'w') as f:
    f.write(f"// Sinal ECG do MIT-BIH (Registro {registro})\n")
    f.write(f"// Amostragem: {freq_amostragem} Hz\n")
    f.write(f"// Resolucao adaptada para o IP: 8 bits\n\n")
    f.write("#ifndef MIT_ECG_DATA_H\n#define MIT_ECG_DATA_H\n\n")
    f.write("#include <stdint.h>\n\n")
    f.write(f"const uint32_t NUM_AMOSTRAS = {num_amostras};\n\n")
    f.write("const uint8_t ecg_samples[] = {\n")
    
    # Formata os números em blocos para ficar legível
    for i, val in enumerate(sinal_8bits):
        f.write(f"{val}, ")
        if (i + 1) % 15 == 0:
            f.write("\n")
            
    f.write("\n};\n\n#endif // MIT_ECG_DATA_H\n")

print(f"Arquivo '{header_filename}' gerado com sucesso com {num_amostras} amostras!")