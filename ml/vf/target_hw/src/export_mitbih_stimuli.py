#!/usr/bin/env python3

from pathlib import Path
import numpy as np

try:
    import wfdb
except ImportError as exc:
    raise SystemExit(
        "Pacote wfdb não encontrado. Instale com: python -m pip install wfdb"
    ) from exc

# --- RESOLUÇÃO DE DIRETÓRIOS PADRONIZADOS ---
BASE_DIR = Path(__file__).resolve().parents[1]

if not (BASE_DIR / "weights").exists() and (Path(__file__).resolve().parent / "weights").exists():
    BASE_DIR = Path(__file__).resolve().parent

if (BASE_DIR / "test_data").exists():
    DATA_DIR = BASE_DIR / "test_data"
elif (BASE_DIR / "dados_teste").exists():
    DATA_DIR = BASE_DIR / "dados_teste"
else:
    DATA_DIR = BASE_DIR / "data"

DATA_DIR.mkdir(parents=True, exist_ok=True)


def gerar_dataset_definitivo():
    print("=== Gerando Vetor de Teste Supremo para UVM (16-bit Q6.10) ===")
    
    # Formato Q6.10: 10 bits fracionários -> fator = 2^10 = 1024.0
    FATOR_ESCALA = 1024.0 
    
    # --- 1. SINAIS FUNCIONAIS (Para provar que a rede acerta) ---
    print("[1/4] Extraindo Sinais Reais Funcionais...")
    
    # Normal
    rec_normal = wfdb.rdrecord('100', pn_dir='mitdb', sampto=4000)
    ecg_normal = rec_normal.p_signal[:, 0]
    
    # VF (Fibrilação)
    try:
        rec_vf = wfdb.rdrecord('418', pn_dir='vfdb', sampto=4000)
        ecg_vf = rec_vf.p_signal[:, 0]
    except:
        rec_vf = wfdb.rdrecord('207', pn_dir='mitdb', sampto=4000)
        ecg_vf = rec_vf.p_signal[:, 0]

    # Ruído
    rec_base_ruido = wfdb.rdrecord('103', pn_dir='mitdb', sampto=4000)
    t = np.linspace(0, 10, 4000)
    ruido_60hz = 0.5 * np.sin(2 * np.pi * 60 * t)
    ecg_noise = rec_base_ruido.p_signal[:, 0] + ruido_60hz + np.random.normal(0, 0.4, 4000)

    # Quantização dos Sinais Reais
    reais_int = np.round(np.concatenate([ecg_normal, ecg_vf, ecg_noise]) * FATOR_ESCALA).astype(int)
    reais_int = np.clip(reais_int, -32768, 32767)

    # --- 2. SINAIS SINTÉTICOS CAÓTICOS (Sobrevivência à ReLU e MaxPool) ---
    print("[2/4] Gerando Dados Aleatórios para Penetrar as Camadas (ReLU/MaxPool)...")
    
    # Ruído branco usando todo o espectro Q6.10 (-32.0 a +31.99)
    # Importante: Muita variação positiva para passar na ReLU e trocar o MaxPool
    ruido_caotico_float = np.random.uniform(low=-32.0, high=31.9, size=2000)
    
    # Varredura (Sweep) de rampa para forçar carry-out/carry-in nos somadores (MACs)
    rampa_float = np.linspace(-32.0, 31.9, 2000)
    
    sinteticos_int = np.round(np.concatenate([ruido_caotico_float, rampa_float]) * FATOR_ESCALA).astype(int)
    sinteticos_int = np.clip(sinteticos_int, -32768, 32767)

    # --- 3. PADRÕES BINÁRIOS PUROS (Para Toggle de Registradores e Barramentos) ---
    print("[3/4] Gerando Padrões Binários Clássicos (0xAAAA, 0x5555, Saturação)...")
    
    # Aqui não usamos float, injetamos diretamente os inteiros que representam 16-bits
    padroes_toggle = []
    
    # Alternância bruta de bits adjacentes (0101010101... e 1010101010...)
    # Na representação int16 com sinal: 
    # 0x5555 = 21845, 0xAAAA = -21846 (complemento de 2)
    for _ in range(500):
        padroes_toggle.append(21845)  # 0101010101010101
        padroes_toggle.append(-21846) # 1010101010101010
        padroes_toggle.append(32767)  # 0111111111111111 (Max Positivo)
        padroes_toggle.append(-32768) # 1000000000000000 (Max Negativo / Assístole)
        padroes_toggle.append(0)      # 0000000000000000 (Zero puro)
        padroes_toggle.append(-1)     # 1111111111111111 (Todos 1s)

    padroes_toggle = np.array(padroes_toggle, dtype=int)

    # --- 4. CONCATENAÇÃO FINAL E ESCRITA ---
    print("[4/4] Montando o Mega Dataset...")
    dataset_final_int = np.concatenate([reais_int, sinteticos_int, padroes_toggle])
    
    caminho_arquivo = DATA_DIR / "ecg_mega_dataset.txt"
    
    with open(caminho_arquivo, "w") as f:
        for valor in dataset_final_int:
            # Salvando em Hexadecimal é muito melhor para debug de Hardware!
            # Mas se o seu testbench exige decimal, use f"{valor}\n"
            # O código abaixo converte para hex 16-bits complemento de 2 (ex: 0xAAAA)
            hex_val = format(valor & 0xFFFF, '04X') 
            f.write(f"{hex_val}\n")
            
    print(f"\n=> PRONTO! Arquivo gerado: {caminho_arquivo}")
    print(f"   Total de amostras: {len(dataset_final_int)}")
    print("   Nota: O arquivo foi salvo em HEXADECIMAL (4 caracteres por linha).")
    print("   Use $readmemh no SystemVerilog para ler este arquivo.")


if __name__ == "__main__":
    gerar_dataset_definitivo()
