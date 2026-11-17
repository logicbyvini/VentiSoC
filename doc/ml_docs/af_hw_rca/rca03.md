Na versão 3, foram obtidas métricas irrealistas em razão de um desbalanceamento e além disso, o paciente 08431 não estava incluso no diretório de dados de sinais de ECG baixados da Physionet, fazendo com que a rede treinasse apenas com 3 pacientes, com um deles tendo 75% de sinais de AF e os demais, praticamente 100% em ritmo normal sinusal. Visando resolver esse problema, na versão 4 o script de pré-processamento foi refatorado com a mudança do método de extração dos sinais de ECG da base de dados, ocorrendo diretamente via conexão ao servidor e não mais localmente. Adicionalmente, foram inclusos mais 14 pacientes disponíveis além dos 4 pacientes de treinamento da versão anterior do script. Após a separação dos dados de treinamento dos dados de teste, foi possível resolver o overfitting severo da rede. Além disso, foram realizadas as seguintes configurações da versão 3 para a versão 4 do treinamento :

class Config:
    VERSION_TAG = "v4_inter" 
    BATCH_SIZE = 128         # Reduzido de 256. Lotes menores trazem mais "ruído" ao gradiente, o que age como regularização e evita cair em mínimos locais decorados.
    EPOCHS = 100
    LR_INIT = 0.0005         # Reduzido pela metade (0.001 -> 0.0005) para não dar saltos tão agressivos no início.
    WEIGHT_DECAY = 1e-4      # Reduzido de 1e-3. As vezes L2 alto demais "trava" os pesos úteis. Vamos focar no Dropout.
    DROPOUT_RATE = 0.5       # Aumentado de 0.3. Vamos apagar 50% dos neurônios no treino para forçar a rede a generalizar.

    SCHEDULER_PATIENCE = 6
    SCHEDULER_FACTOR = 0.5
    EARLY_STOP_PATIENCE = 15
    MIN_DELTA = 0.0001

    TARGET_FS = 300
    WINDOW_SEC = 5
    
    # --- NOVO PARÂMETRO FUNDAMENTAL ---
    POS_WEIGHT = 3.0         # Proporção de desbalanceamento (Temos ~3 Normais para 1 AFib)
    
cfg = Config()
