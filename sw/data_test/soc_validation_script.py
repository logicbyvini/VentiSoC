# Biblioteca para interação com o sistema operacional
import os
import numpy as np
# Waveform Database, contais all the ECG signals anotations 
import wfdb
# Biblioteca de processamento de sinais, contendo diversos tipos de algoritmos
import scipy.signal as signal

# Parâmetros ajustados para a arquitetura do acelerador de CNN em questão
# Frequência de amostragem alvo
# Tamanho da janela (1250 amostras, corrigido para alinhar com o treinamento da CNN)
TARGET_FS = 250
WINDOW_SIZE = 1250
NUM_WINDOWS_PER_CLASS = 1	# Primeiro teste
Q_FRACTIONAL_BITS = 10	    # 10 bits de parte fracionária para essa arquitetura especificamente

QUANTIZATION_MULTIPLIER = 2 ** Q_FRACTIONAL_BITS

# Função para aplicação de filtro passa-banda Butterworth (Zero-phase)
# 	Realiza a filtragem digital do sinal para remoção de oscilações de baixa frequência (Baseline Wander) e ruídos de alta frequência
# 	Recebe como argumentos o array do sinal bruto (data) e a frequência de amostragem alvo (fs)
# 	Retorna o array NumPy contendo o sinal filtrado sem atraso de fase utilizando a função filtfilt()
def apply_zero_phase_filter(data, fs=250.0, order=4):
    nyq = 0.5 * fs
    low = 0.5 / nyq 
    high = 25.0 / nyq 
    b, a = signal.butter(order, [low, high], btype="band") 
    return signal.filtfilt(b, a, data) 

# Função de reamostragem (Resampling) por interpolação linear
#   Garante que o método de conversão de frequência seja idêntico ao usado no treinamento,
#   evitando os artefatos gerados pelo método de Fourier (scipy.signal.resample)
def resample_linear(signal_array, original_fs, target_fs):
    if int(original_fs) == int(target_fs):  
        return signal_array
    duration = len(signal_array) / float(original_fs)
    old_t = np.linspace(0.0, duration, len(signal_array), endpoint=False)
    new_len = int(duration * target_fs)
    new_t = np.linspace(0.0, duration, new_len, endpoint=False)
    return np.interp(new_t, old_t, signal_array)

# Função para o carregamento dos sinais da Physionet
# 	Realiza a leitura via wfdb.rdheader(), retornando um objeto de gravação ou multi-gravação com descritores como atributos, recebe
# como argumentos record_name, pn_dir e outros 2 argumentos opcionais 
# 	Após isso, realiza a leitura de uma gravação do WFDB retornada pelo header e retorna os descritores de sinal e gravação em um objeto como atributos e recebe
# como argumentos nome da gravação (record_name), o mesmo pn_dir para habilitar stream da physionet de dados da Physionet, início da amostragem (sampfrom = 0) e
# número da amostra de finalização (sampto = amostras(garante que irá filtrar somente a quantidade necessária de amostras pela função de min()))
#	Reference : https://wfdb.readthedocs.io/en/latest/wfdb.html
def load_physionet_signal(record_name, pn_dir, num_samples, target_fs = 250):
	try:
		header = wfdb.rdheader(record_name, pn_dir = pn_dir)
		amostras = min(num_samples, header.sig_len)
		record = wfdb.rdrecord(record_name, pn_dir = pn_dir, sampfrom = 0, sampto = amostras)
		sig = np.nan_to_num(record.p_signal[:,0], nan=0.0)
		
		# Em caso de pn_dir for da MIT-BIH(mitdb), cuja fs = 360Hz, pode ser necessário realizar resampling para 250Hz
		# Isso é validado pela divergência da frequência de amostragem alvo e atributo de frequência de amostragem da base de dados
		original_fs = float(header.fs)
		sig = resample_linear(sig, original_fs=original_fs, target_fs=target_fs)
			
		return apply_zero_phase_filter(sig, fs = target_fs, order=4)
		
	except Exception as e:
		print(f"Erro crítico ao carregar {record_name}: {e}")
		return np.array([])

# 	Função que realiza a normalização Robust Scaler seguida de Tanh Clipping
#   Alinhado com o treinamento: utiliza os percentis 25 e 75 para ignorar picos de ruído irreais,
#   e a função tangente hiperbólica para manter os valores contidos de forma suave.
def normalize_window(window):
    window = np.asarray(window, dtype=np.float32)
    q75, q25 = np.percentile(window, [75, 25])
    iqr = q75 - q25
    
    if iqr < 1e-4:  
        return None 
        
    median = np.median(window)
    normalized = (window - median) / iqr
    
    k = 5.0
    normalized = k * np.tanh(normalized / k)
    
    return normalized
			
# 	Função para criação da janela, com tamanho definido e stride sem sobreposição/overlap
# O loop for percorre continuamente as amostras do sinal para delimitação da janela e aplica 
# A função isnan() retorna verdadeiro se a variável passada como argumento não for um número
# A função append() realiza a adição de um elemento ao fim de uma lista e nesse caso ela foi aplicada
# dentro da condicional de retorno nulo/isnan()
def create_windows(sig, label, window_size=1250, stride=1250):
	windows, labels = [], []
	for start in range(0, len(sig) - window_size + 1, stride):
		window_norm = normalize_window(sig[start : start + window_size])
		if window_norm is not None and not np.isnan(window_norm).any():
			windows.append(window_norm)	
			labels.append(label)
	return np.asarray(windows, dtype = np.float32), np.asarray(labels, dtype = np.int64)
	
# 	Função responsável pela geração do arquivo C header que conterá os sinais de ECG aplicados na DUT da CNN
# com base no script de treinamento, utilizando os sinais de teste da CNN, separando uma gravação específica para cada classe
# (normal, fibrilação ventricular e ruído).
def generate_c_header():
	datasets = [
		{"class": "Normal", "label": 0, "records": ["106"], "dir": "mitdb"},
		{"class": "Fib. Ventricular", "label": 1, "records": ["cu05"], "dir": "cudb"},
		{"class": "Ruído", "label": 2, "records": ["ma"], "dir": "nstdb"}
	]
	
	all_windows_quantized = []
	all_labels = []
	metadata = []
	
	for ds in datasets:
		extracted_count = 0
		for rec in ds["records"]:
			if extracted_count >= NUM_WINDOWS_PER_CLASS:
				break
			sig = load_physionet_signal(rec, ds["dir"], num_samples = 60000, target_fs = TARGET_FS)
			if len(sig) == 0:
				continue
			windows, labels = create_windows(sig, ds["label"], WINDOW_SIZE, WINDOW_SIZE)
			for w in windows:
				if extracted_count >= NUM_WINDOWS_PER_CLASS:
					break
				# Quantização para 6 bits de parte inteira e 10 de parte fracionária, com 1 bit MSB de sinal
				# Multiplica-se por 2^10(número de bits ) = 1024 e arredonda para o inteiro mais próximo 
				w_quantized = np.round(w * QUANTIZATION_MULTIPLIER)
				# Representação em 16 bits, complemento de 2 com bit de sinal
				w_uint16 = w_quantized.astype(np.uint16)
				
				all_windows_quantized.append(w_uint16)
				all_labels.append(ds["label"])
				metadata.append(f"Class: {ds['class']} | Record: {rec}")
				
				# Incremento do contador
				extracted_count += 1
				
	total_windows = len(all_windows_quantized)
	header_filename = "ecg_data.h"
	
	with open(header_filename, "w") as f:
		f.write(f"/* frequência de amostragem: {TARGET_FS} Hz | Tamanho da Janela: {WINDOW_SIZE} */\n")
		f.write(f"/* Multiplicador de quantização (Q-Format): {QUANTIZATION_MULTIPLIER} */\n\n")
		f.write(f"#ifndef ECG_DATA_H\n")
		f.write(f"#define ECG_DATA_H\n\n")
		f.write("#include <stdint.h>\n\n")
		
		# Definições de macros obrigatórias para alocação do array na linguagem C
		f.write(f"#define NUM_TEST_WINDOWS {total_windows}\n")
		f.write(f"#define WINDOW_SIZE {WINDOW_SIZE}\n\n")
		
		# 	Modificador const obrigatório (para armazenamento dos dados na DMEM do neorv32)
		# e tipo uint16_t alinhado com a quantização da arquitetura
		f.write(f"const uint16_t ecg_test_data[NUM_TEST_WINDOWS][WINDOW_SIZE] = {{\n")
		for i, w in enumerate(all_windows_quantized):
			f.write(f"	// {metadata[i]}\n  {{\n		")
			for j, val in enumerate(w):
				# Formatação hexadecimal estrita para 16 bits (4 caracteres: 04X)
				f.write(f"0x{val:04X}")
				if j < len(w) - 1:
					f.write(", ")
				if (j + 1) % 10 == 0 and j < len(w) - 1:
					f.write("\n		")
			f.write("\n	}")
			if i < total_windows - 1:
				f.write(",")
			f.write("\n")
		f.write("};\n\n")
		
		# Array complementar necessário para a verificação de acerto/erro da inferência da CNN no Bare Metal
		f.write(f"const uint32_t ecg_test_labels[NUM_TEST_WINDOWS] = {{")
		for i, label in enumerate(all_labels):
			f.write(f"{label}")
			if i < total_windows - 1:
				f.write(", ")
		f.write("};\n\n")
		
		f.write("#endif /* ECG_DATA_H */\n")

if __name__ == "__main__":
	generate_c_header()
	# Print atualizado com o conceito correto de arquitetura (DMEM ao invés de IMEM)
	print("Arquivo ecg_data.h gerado com sucesso para inicializacao da DMEM (Memória de Dados do neorv32).")
