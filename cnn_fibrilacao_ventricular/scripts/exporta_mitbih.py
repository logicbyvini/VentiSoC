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

# Fallback se executado diretamente da raiz do projeto
if not (BASE_DIR / "models").exists() and (Path(__file__).resolve().parent / "models").exists():
    BASE_DIR = Path(__file__).resolve().parent

# Compatibilidade: detecta 'test_data' ou usa 'data' como padrão
if (BASE_DIR / "test_data").exists():
    DATA_DIR = BASE_DIR / "test_data"
elif (BASE_DIR / "dados_teste").exists():
    DATA_DIR = BASE_DIR / "dados_teste"
else:
    DATA_DIR = BASE_DIR / "data"

DATA_DIR.mkdir(parents=True, exist_ok=True)


def gerar_dataset_definitivo():
    print("=== Gerando Vetor de Teste Supremo para UVM (3 Classes + Corners) ===")
    
    # Fator de escala para ponto fixo (ex: Q10 -> 10 bits fracionários = 1024.0)
    FATOR_ESCALA = 1024.0 
    
    # -------------------------------------------------------------------------
    # CLASSE 0: ECG NORMAL (Registro 100) - 4000 amostras
    # -------------------------------------------------------------------------
    print("[1/5] Extraindo Classe 0 (Normal)...")
    rec_normal = wfdb.rdrecord('100', pn_dir='mitdb', sampto=4000)
    ecg_normal = rec_normal.p_signal[:, 0]
    
    # -------------------------------------------------------------------------
    # CLASSE 1: FIBRILAÇÃO VENTRICULAR (Registro vfdb/418) - 4000 amostras
    # -------------------------------------------------------------------------
    print("[2/5] Extraindo Classe 1 (Fibrilação Ventricular)...")
    try:
        rec_vf = wfdb.rdrecord('418', pn_dir='vfdb', sampto=4000)
        ecg_vf = rec_vf.p_signal[:, 0]
    except Exception as e:
        print(f"   -> Fallback para mitdb/207 (Arritmia Grave)... Motivo: {e}")
        rec_vf = wfdb.rdrecord('207', pn_dir='mitdb', sampto=4000)
        ecg_vf = rec_vf.p_signal[:, 0]

    # -------------------------------------------------------------------------
    # CLASSE 2: RUÍDO / ARTEFATOS - 4000 amostras
    # -------------------------------------------------------------------------
    print("[3/5] Gerando Classe 2 (Ruído Muscular e Rede Elétrica)...")
    rec_base_ruido = wfdb.rdrecord('103', pn_dir='mitdb', sampto=4000)
    sinal_base = rec_base_ruido.p_signal[:, 0]
    
    t = np.linspace(0, 10, 4000)
    ruido_60hz = 0.5 * np.sin(2 * np.pi * 60 * t)
    ruido_muscular = np.random.normal(0, 0.4, 4000)
    wander = 1.5 * np.sin(2 * np.pi * 0.2 * t)
    
    ecg_noise = sinal_base + ruido_60hz + ruido_muscular + wander

    # -------------------------------------------------------------------------
    # CORNER CASES (Estresse de Hardware / Toggle / Saturação) - 1000 amostras
    # -------------------------------------------------------------------------
    print("[4/5] Gerando Corner Cases (Toggle Máximo, Saturação e Assístole)...")
    corner_zeros = np.zeros(200) 
    corner_max_pos = np.full(200, 30.0)
    corner_max_neg = np.full(200, -30.0)
    corner_toggle = np.tile([30.0, -30.0], 100) 
    corner_step = np.concatenate([np.zeros(100), np.full(100, 5.0)])

    # -------------------------------------------------------------------------
    # CONCATENAR TUDO E APLICAR QUANTIZAÇÃO (FLOAT -> PONTO FIXO 16 BITS)
    # -------------------------------------------------------------------------
    print("[5/5] Quantizando para 16-bits e salvando...")
    sinal_completo_float = np.concatenate([
        ecg_normal, 
        ecg_vf, 
        ecg_noise, 
        corner_zeros, 
        corner_max_pos, 
        corner_max_neg,
        corner_toggle,
        corner_step
    ])
    
    # Quantização com saturação simétrica em int16 (-32768 a 32767)
    sinal_completo_int = np.round(sinal_completo_float * FATOR_ESCALA).astype(int)
    sinal_completo_int = np.clip(sinal_completo_int, -32768, 32767)
    
    caminho_arquivo = DATA_DIR / "ecg_mega_dataset.txt"
    with open(caminho_arquivo, "w") as f:
        for valor in sinal_completo_int:
            f.write(f"{valor}\n")
            
    print(f"\n=> PRONTO! Arquivo gerado com sucesso em:")
    print(f"   {caminho_arquivo}")
    print(f"   Total de amostras: {len(sinal_completo_int)}")
    print("Pronto para ser lido pelo UVM Testbench ($readmemh / $readmemb / C++ DPI).")


if __name__ == "__main__":
    gerar_dataset_definitivo()
