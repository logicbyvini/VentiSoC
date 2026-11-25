# DIFF em relação aos scripts originais

Origem (commit 829c73a):
- `src/train.py` ← `ml/vf/baseline/src/train.py` (sha256 fd196f18d1e5ecf19bb580b29cb26ce2d6f1d32e0742471eb3cb2201a4ae054c)
- `src/model_replicated.py` ← `ml/vf/baseline_leakage/src/model_replicated.py` (sha256 b3ddfea59164653e6f47aa5b586a7d8b0c72aaae7a2f73d0f6bcaeb2c3c102be)

Mudanças (todas marcadas `[baseline_rotulos]` no código):
1. Leitura local de `data/raw/` (conferido contra o SHA256SUMS.txt) no lugar do streaming `pn_dir`: mesmo canal 0, mesmo `sampto`.
2. Rótulo por janela via `rotulos.decidir` (`--rotulo original|corrigido|original_filtrado`); a grade, o filtro e a normalização não mudam.
3. `--seed` (sementes fixas e determinismo; o split do leakage continua em 42), `--so_contar` (para antes do treino).
4. Saídas em subdiretórios por rótulo e semente, sem sobrescrever; `resultado.json`; impressão de versões, de `class_weight` e do recall por registro de teste.
5. `fit`: `verbose=1` → `2` (log por época, sem barra de progresso) e `shuffle=True` explícito (já era o padrão).

```diff
--- baseline/src/train.py	2026-11-17 17:32:32.119256896 -0300
+++ baseline_rotulos/src/train.py	2026-11-22 00:53:09.990513439 -0300
@@ -5,6 +5,7 @@
 """
 
 import os
+import json
 import argparse
 import numpy as np
 from pathlib import Path
@@ -24,15 +25,15 @@
 import wfdb
 from scipy.signal import butter, filtfilt
 
+import rotulos  # [baseline_rotulos]
+
 os.environ['TF_CPP_MIN_LOG_LEVEL'] = '2'
 
 # Organização dos diretórios para o armazenamento dos arquivos referentes aos resultados de treinamento,
 # bem como pesos na pasta "\modelos". Além disso, com mkdir, cria esses repositórios caso não existam
 BASE_DIR = Path(__file__).resolve().parent.parent
 RESULTS_DIR = BASE_DIR / "results"
-MODELS_DIR = BASE_DIR / "models"
 RESULTS_DIR.mkdir(parents=True, exist_ok=True)
-MODELS_DIR.mkdir(parents=True, exist_ok=True)
 
 
 # Etapas de pré-processamento implementadas em conformidade com o artigo do Phunkan
@@ -60,40 +61,47 @@
     normalized = window_mean_subtracted / max_val
     return normalized
 
+# [baseline_rotulos] leitura local (data/raw, conferido contra SHA256SUMS.txt da PhysioNet)
+# no lugar do streaming via pn_dir; mesmo canal 0, mesmo sampto, mesmo filtro.
 def load_physionet_signal(record_name, pn_dir, num_samples, target_fs=250):
     try:
-        header = wfdb.rdheader(record_name, pn_dir=pn_dir) 
-        amostras = min(num_samples, header.sig_len) 
-        record = wfdb.rdrecord(record_name, pn_dir=pn_dir, sampfrom=0, sampto=amostras) 
-        signal = np.nan_to_num(record.p_signal[:, 0], nan=0.0)
+        signal = rotulos.carregar_sinal_local(pn_dir, record_name, num_samples)
         return apply_high_pass_filter(signal, fs=target_fs) 
     except Exception as e:
         print(f"Erro ao carregar {record_name}: {e}")
         return np.array([])
 
-def create_windows(signal, label, window_size=1250, stride=1250): 
+# [baseline_rotulos] o rótulo passa a ser decidido por janela (rotulos.decidir);
+# 'meta' recebe uma linha por janela da grade original que passou na normalização.
+def create_windows(signal, label, window_size=1250, stride=1250, rotulador=None, rotulo="original", meta=None, conjunto=""): 
     """Passo 4: Windowing de 1250 samples"""
     windows, labels = [], []
     for start in range(0, len(signal) - window_size + 1, stride):
         window_norm = normalize_window_paper(signal[start : start + window_size])
         if window_norm is not None and not np.isnan(window_norm).any():
+            classe, origem = rotulos.decidir(rotulo, rotulador, start, window_size)
+            if meta is not None:
+                meta.append({"conjunto": conjunto, "base": rotulador.base, "registro": rotulador.rec,
+                             "inicio": start, "rotulo_original": label, "classe": classe, "origem": origem})
+            if classe is None:
+                continue
             windows.append(window_norm)
-            labels.append(label)
-    return np.asarray(windows, dtype=np.float32), np.asarray(labels, dtype=np.int64)
+            labels.append(classe)
+    return np.asarray(windows, dtype=np.float32).reshape(-1, window_size), np.asarray(labels, dtype=np.int64)
 
-def load_multiple_patients(records, pn_dir, num_samples, label, stride): 
+def load_multiple_patients(records, pn_dir, num_samples, label, stride, rotulo="original", meta=None, conjunto=""): 
     x_tot, y_tot = [], []
     for rec in records:
         signal = load_physionet_signal(rec, pn_dir=pn_dir, num_samples=num_samples) 
         if len(signal) > 0:
-            x_wins, y_wins = create_windows(signal, label, window_size=1250, stride=stride) 
+            rotulador = rotulos.Rotulador(pn_dir, rec, label)
+            x_wins, y_wins = create_windows(signal, label, window_size=1250, stride=stride,
+                                            rotulador=rotulador, rotulo=rotulo, meta=meta, conjunto=conjunto) 
             if len(x_wins) > 0:
                 x_tot.append(x_wins)
                 y_tot.append(y_wins)
     return (np.concatenate(x_tot, axis=0), np.concatenate(y_tot, axis=0)) if x_tot else (np.array([]), np.array([]))
 
-
-# As the article table II and section II-D
 # 5 layers, Kernel 3x1, LReLU, Dense(32, 16, 8, 3) -> The hyperparameters were replicated 
 def build_paper_exact_cnn():
     model = Sequential([	# Tensorflow function used to connect layers sequentially
@@ -129,13 +137,33 @@
     return model
 
 # main
+# [baseline_rotulos] argumentos novos: --rotulo, --seed, --so_contar. Saídas em
+# results/train/<rotulo>/s<seed>/ (ou results/contagens/), sem sobrescrever.
 def main():
     parser = argparse.ArgumentParser()
     parser.add_argument("--epochs", type=int, default=32)
     parser.add_argument("--batch_size", type=int, default=32)
     parser.add_argument("--num_samples", type=int, default=650000) # Aumentado para pegar sinais longos
+    parser.add_argument("--rotulo", choices=rotulos.ROTULOS, required=True)
+    parser.add_argument("--seed", type=int, default=None)
+    parser.add_argument("--so_contar", action="store_true", help="só monta os conjuntos e grava as janelas; não treina")
     args = parser.parse_args()
 
+    if args.so_contar:
+        out_dir = RESULTS_DIR / "contagens"
+        out_csv = out_dir / f"janelas_train_strict_{args.rotulo}.csv"
+        rotulos.recusar_sobrescrever(out_csv)
+    else:
+        if args.seed is None:
+            raise SystemExit("[ERRO] --seed é obrigatório para treinar")
+        out_dir = RESULTS_DIR / "train" / args.rotulo / f"s{args.seed}"
+        rotulos.recusar_sobrescrever(out_dir)
+        rotulos.fixar_sementes(args.seed)
+    out_dir.mkdir(parents=True, exist_ok=True)
+    print("[versoes]", json.dumps(rotulos.versoes()), flush=True)
+    print("[args]", json.dumps(vars(args)), flush=True)
+    meta = []
+
     # Patient-Wise - Here the real isolation is applied
     train_n, train_v, train_nz = ["100", "101", "105"], ["cu01", "cu02"], ["bw"]
     test_n, test_v, test_nz = ["106", "108"], ["cu05", "cu06"], ["ma"]
@@ -143,25 +171,32 @@
     print("[1/4] Extraindo DADOS REAIS da PhysioNet aplicando o Algoritmo 1 do artigo...")
     
     # Stride 1250 (sem overlap) para Normal e Ruído. Stride 1000 (20% overlap) para VT/VF.
-    x_tr_n, y_tr_n = load_multiple_patients(train_n, "mitdb", args.num_samples, 1, stride=1250) 
-    x_tr_v, y_tr_v = load_multiple_patients(train_v, "cudb", args.num_samples, 0, stride=1000)  
-    x_tr_nz, y_tr_nz = load_multiple_patients(train_nz, "nstdb", args.num_samples, 2, stride=1250) 
+    kw = dict(rotulo=args.rotulo, meta=meta)
+    x_tr_n, y_tr_n = load_multiple_patients(train_n, "mitdb", args.num_samples, 1, stride=1250, conjunto="treino", **kw) 
+    x_tr_v, y_tr_v = load_multiple_patients(train_v, "cudb", args.num_samples, 0, stride=1000, conjunto="treino", **kw)  
+    x_tr_nz, y_tr_nz = load_multiple_patients(train_nz, "nstdb", args.num_samples, 2, stride=1250, conjunto="treino", **kw) 
     
     X_train = np.expand_dims(np.concatenate([x_tr_n, x_tr_v, x_tr_nz], axis=0), axis=-1)
     y_train = np.concatenate([y_tr_n, y_tr_v, y_tr_nz], axis=0)
 
     # Teste estrito (sempre sem overlap para avaliação limpa)
-    x_te_n, y_te_n = load_multiple_patients(test_n, "mitdb", args.num_samples, 1, stride=1250)
-    x_te_v, y_te_v = load_multiple_patients(test_v, "cudb", args.num_samples, 0, stride=1250)
-    x_te_nz, y_te_nz = load_multiple_patients(test_nz, "nstdb", args.num_samples, 2, stride=1250)
+    x_te_n, y_te_n = load_multiple_patients(test_n, "mitdb", args.num_samples, 1, stride=1250, conjunto="teste", **kw)
+    x_te_v, y_te_v = load_multiple_patients(test_v, "cudb", args.num_samples, 0, stride=1250, conjunto="teste", **kw)
+    x_te_nz, y_te_nz = load_multiple_patients(test_nz, "nstdb", args.num_samples, 2, stride=1250, conjunto="teste", **kw)
     
     X_test = np.expand_dims(np.concatenate([x_te_n, x_te_v, x_te_nz], axis=0), axis=-1)
     y_test = np.concatenate([y_te_n, y_te_v, y_te_nz], axis=0)
 
+    if args.so_contar:
+        rotulos.gravar_janelas(meta, out_csv)
+        print(f"[contagem] treino {np.bincount(y_train, minlength=3).tolist()} teste {np.bincount(y_test, minlength=3).tolist()} -> {out_csv}")
+        return
+
     # Balanceamento de classes para garantir que o modelo não chute a classe majoritária
     classes = np.unique(y_train)
     pesos = compute_class_weight('balanced', classes=classes, y=y_train)
     class_weights = dict(zip(classes, pesos))
+    print("[class_weight]", {int(k): float(v) for k, v in class_weights.items()})
 
     print(f"\n[2/4] Treinando a arquitetura EXATA do artigo com {len(X_train)} amostras isoladas por paciente...")
     model = build_paper_exact_cnn()
@@ -170,28 +205,33 @@
     history = model.fit(
         X_train, y_train, validation_data=(X_test, y_test),
         epochs=args.epochs, batch_size=args.batch_size,
-        class_weight=class_weights, verbose=1 
+        class_weight=class_weights, verbose=2, shuffle=True
     )
 
     print("\n[3/4] Salvando o Modelo .h5 (Baseline Artigo)...")
-    model.save(MODELS_DIR / 'baseline_paper_exact_model.h5')
+    model.save(out_dir / 'baseline_paper_exact_model.h5')
 
     print("[4/4] Gerando Matriz de Confusão e Relatórios da Vida Real...")
     y_pred = np.argmax(model.predict(X_test, verbose=0), axis=1)
     nomes_classes = ['VT/VF (0)', 'Normal (1)', 'Ruído (2)']
     
     report = classification_report(y_test, y_pred, labels=[0, 1, 2], target_names=nomes_classes, zero_division=0)
-    with open(RESULTS_DIR / 'metrics_report_paper.txt', 'w') as f:
+    with open(out_dir / 'metrics_report_paper.txt', 'w') as f:
         f.write(report)
         
     cm = confusion_matrix(y_test, y_pred, labels=[0, 1, 2])
+    reg_teste = [m["registro"] for m in meta if m["conjunto"] == "teste" and m["classe"] is not None]
+    assert len(reg_teste) == len(y_test)
+    rotulos.gravar_resultado(out_dir, args, y_test, y_pred, cm, history.history, reg_teste)
+    for r, v in rotulos.recall_por_registro(reg_teste, y_test, y_pred).items():
+        print(f"[recall_registro] {r} classe={v['classe']} n={v['n']} recall={v['recall']:.4f}")
     plt.figure(figsize=(6,5))
     sns.heatmap(cm, annot=True, fmt='d', cmap='Blues', xticklabels=nomes_classes, yticklabels=nomes_classes)
     plt.title('Matriz de Confusão - Arquitetura do Artigo\n(Isolamento Estrito de Pacientes)')
     plt.ylabel('Real')
     plt.xlabel('Previsto')
     plt.tight_layout()
-    plt.savefig(RESULTS_DIR / 'confusion_matrix_paper.png')
+    plt.savefig(out_dir / 'confusion_matrix_paper.png')
     plt.close()
 
     print("[SUCESSO] Treinamento de auditoria concluído. Verifique a pasta '../results/'!")
--- baseline_leakage/src/model_replicated.py	2026-11-17 17:02:24.532272674 -0300
+++ baseline_rotulos/src/model_replicated.py	2026-11-22 00:53:09.991021053 -0300
@@ -11,6 +11,7 @@
 """
 
 import os
+import json
 import logging
 import argparse
 import numpy as np
@@ -33,6 +34,8 @@
 import wfdb
 from scipy.signal import butter, filtfilt
 
+import rotulos  # [baseline_rotulos]
+
 # --- Configurações Globais ---
 os.environ['TF_CPP_MIN_LOG_LEVEL'] = '2'
 logging.basicConfig(level=logging.INFO, format='%(asctime)s - %(levelname)s - %(message)s')
@@ -43,9 +46,9 @@
 # --- Diretórios ---
 BASE_DIR = Path(__file__).resolve().parent.parent
 RESULTS_DIR = BASE_DIR / "results"
-MODELS_DIR = BASE_DIR / "models"
 RESULTS_DIR.mkdir(parents=True, exist_ok=True)
-MODELS_DIR.mkdir(parents=True, exist_ok=True)
+# [baseline_rotulos] contexto da rodada: rótulo pedido, lista de janelas e diretório de saída
+CTX = {"rotulo": "original", "meta": [], "out_dir": None}
 
 
 def apply_high_pass_filter(signal_data: np.ndarray, fs: float = 250.0, cutoff: float = 1.0, order: int = 4) -> np.ndarray:
@@ -90,17 +93,15 @@
     @return     Sinal pré-processado ou array vazio em caso de falha de conexão/leitura.
     """
     try:
-        header = wfdb.rdheader(record_name, pn_dir=database)
-        samples_to_read = min(max_samples, header.sig_len)
-        record = wfdb.rdrecord(record_name, pn_dir=database, sampfrom=0, sampto=samples_to_read)
-        signal = np.nan_to_num(record.p_signal[:, 0], nan=0.0)
+        # [baseline_rotulos] leitura local (data/raw, conferido contra SHA256SUMS.txt) no lugar de pn_dir
+        signal = rotulos.carregar_sinal_local(database, record_name, max_samples)
         return apply_high_pass_filter(signal, fs=target_fs)
     except Exception as err:
         logging.warning(f"Falha ao processar o registro {record_name} de {database}: {err}")
         return np.array([])
 
 
-def segment_and_label(signal: np.ndarray, label: int, window_size: int = 1250, stride: int = 1250) -> Tuple[np.ndarray, np.ndarray]:
+def segment_and_label(signal: np.ndarray, label: int, window_size: int = 1250, stride: int = 1250, rotulador=None) -> Tuple[np.ndarray, np.ndarray]:
     """
     @brief      Realiza o janelamento do sinal (Passo 4 do Algoritmo 1).
     @param      signal Sinal completo pós-filtragem.
@@ -113,10 +114,17 @@
     for start in range(0, len(signal) - window_size + 1, stride):
         normalized_segment = normalize_window(signal[start : start + window_size])
         if normalized_segment is not None and not np.isnan(normalized_segment).any():
+            # [baseline_rotulos] rótulo decidido por janela; uma linha de CTX["meta"] por janela
+            classe, origem = rotulos.decidir(CTX["rotulo"], rotulador, start, window_size)
+            CTX["meta"].append({"conjunto": "", "base": rotulador.base, "registro": rotulador.rec,
+                                "inicio": start, "rotulo_original": label, "classe": classe, "origem": origem,
+                                "mantida": classe is not None})
+            if classe is None:
+                continue
             windows.append(normalized_segment)
-            labels.append(label)
+            labels.append(classe)
             
-    return np.asarray(windows, dtype=np.float32), np.asarray(labels, dtype=np.int64)
+    return np.asarray(windows, dtype=np.float32).reshape(-1, window_size), np.asarray(labels, dtype=np.int64)
 
 
 def build_dataset(patients: List[str], db_name: str, samples_limit: int, label: int, stride: int) -> Tuple[np.ndarray, np.ndarray]:
@@ -128,7 +136,8 @@
     for patient in patients:
         signal = extract_physionet_signal(patient, db_name, samples_limit)
         if len(signal) > 0:
-            x_wins, y_wins = segment_and_label(signal, label, window_size=1250, stride=stride)
+            x_wins, y_wins = segment_and_label(signal, label, window_size=1250, stride=stride,
+                                               rotulador=rotulos.Rotulador(db_name, patient, label))
             if len(x_wins) > 0:
                 features.append(x_wins)
                 labels.append(y_wins)
@@ -180,7 +189,7 @@
     class_names = ['VT/VF (0)', 'Normal (1)', 'Noisy (2)']
     
     report = classification_report(y_true, y_pred, labels=[0, 1, 2], target_names=class_names, zero_division=0)
-    report_path = RESULTS_DIR / f'metrics_report_{mode}.txt'
+    report_path = CTX["out_dir"] / f'metrics_report_{mode}.txt'
     with open(report_path, 'w') as f:
         f.write(report)
         
@@ -191,7 +200,7 @@
     plt.ylabel('Ground Truth')
     plt.xlabel('Predictions')
     plt.tight_layout()
-    plt.savefig(RESULTS_DIR / f'confusion_matrix_{mode}.png', dpi=300)
+    plt.savefig(CTX["out_dir"] / f'confusion_matrix_{mode}.png', dpi=300)
     plt.close()
 
 
@@ -202,8 +211,28 @@
     parser.add_argument("--epochs", type=int, default=32, help="Number of training epochs.")
     parser.add_argument("--batch_size", type=int, default=32, help="Batch size for training.")
     parser.add_argument("--samples", type=int, default=650000, help="Max signal samples per patient.")
+    # [baseline_rotulos] argumentos novos
+    parser.add_argument("--rotulo", choices=rotulos.ROTULOS, required=True)
+    parser.add_argument("--seed", type=int, default=None,
+                        help="semente do treino; o split do modo leakage continua com RANDOM_SEED=42")
+    parser.add_argument("--so_contar", action="store_true", help="só monta os conjuntos e grava as janelas")
     args = parser.parse_args()
 
+    CTX["rotulo"] = args.rotulo
+    if args.so_contar:
+        CTX["out_dir"] = RESULTS_DIR / "contagens"
+        out_csv = CTX["out_dir"] / f"janelas_model_replicated_{args.mode}_{args.rotulo}.csv"
+        rotulos.recusar_sobrescrever(out_csv)
+    else:
+        if args.seed is None:
+            raise SystemExit("[ERRO] --seed é obrigatório para treinar")
+        CTX["out_dir"] = RESULTS_DIR / f"model_replicated_{args.mode}" / args.rotulo / f"s{args.seed}"
+        rotulos.recusar_sobrescrever(CTX["out_dir"])
+        rotulos.fixar_sementes(args.seed)
+    CTX["out_dir"].mkdir(parents=True, exist_ok=True)
+    print("[versoes]", json.dumps(rotulos.versoes()), flush=True)
+    print("[args]", json.dumps(vars(args)), flush=True)
+
     logging.info(f"Iniciando pipeline de dados. Modo selecionado: {args.mode.upper()}")
 
     # Pacientes base
@@ -217,6 +246,7 @@
         train_v, test_v = vf_patients[:2], vf_patients[2:]
         train_nz, test_nz = noise_patients[:1], noise_patients[1:]
 
+        n0 = len(CTX["meta"])
         x_tr_n, y_tr_n = build_dataset(train_n, "mitdb", args.samples, 1, 1250)
         x_tr_v, y_tr_v = build_dataset(train_v, "cudb", args.samples, 0, 1000) # Overlap conforme artigo
         x_tr_nz, y_tr_nz = build_dataset(train_nz, "nstdb", args.samples, 2, 1250)
@@ -224,12 +254,18 @@
         X_train = np.concatenate([x_tr_n, x_tr_v, x_tr_nz], axis=0)
         y_train = np.concatenate([y_tr_n, y_tr_v, y_tr_nz], axis=0)
 
+        for m in CTX["meta"][n0:]:
+            m["conjunto"] = "treino"
+        n0 = len(CTX["meta"])
         x_te_n, y_te_n = build_dataset(test_n, "mitdb", args.samples, 1, 1250)
         x_te_v, y_te_v = build_dataset(test_v, "cudb", args.samples, 0, 1250)
         x_te_nz, y_te_nz = build_dataset(test_nz, "nstdb", args.samples, 2, 1250)
         
         X_test = np.concatenate([x_te_n, x_te_v, x_te_nz], axis=0)
         y_test = np.concatenate([y_te_n, y_te_v, y_te_nz], axis=0)
+        for m in CTX["meta"][n0:]:
+            m["conjunto"] = "teste"
+        reg_teste = [m["registro"] for m in CTX["meta"][n0:] if m["mantida"]]
 
     else:
         # Modo Leakage: Todos os pacientes misturados, divididos de forma aleatória (Replicação do viés)
@@ -240,9 +276,24 @@
         X_all = np.concatenate([x_n, x_v, x_nz], axis=0)
         y_all = np.concatenate([y_n, y_v, y_nz], axis=0)
 
-        X_train, X_test, y_train, y_test = train_test_split(
-            X_all, y_all, test_size=0.2, random_state=RANDOM_SEED, stratify=y_all
+        # [baseline_rotulos] índices divididos junto, para registrar o conjunto de cada janela
+        mantidas = [m for m in CTX["meta"] if m["mantida"]]
+        X_train, X_test, y_train, y_test, i_train, i_test = train_test_split(
+            X_all, y_all, np.arange(len(y_all)), test_size=0.2, random_state=RANDOM_SEED, stratify=y_all
         )
+        for i in i_train:
+            mantidas[i]["conjunto"] = "treino"
+        for i in i_test:
+            mantidas[i]["conjunto"] = "teste"
+        reg_teste = [mantidas[i]["registro"] for i in i_test]
+        for m in CTX["meta"]:
+            if not m["mantida"]:
+                m["conjunto"] = "excluida"
+
+    if args.so_contar:
+        rotulos.gravar_janelas(CTX["meta"], out_csv)
+        print(f"[contagem] treino {np.bincount(y_train, minlength=3).tolist()} teste {np.bincount(y_test, minlength=3).tolist()} -> {out_csv}")
+        return
 
     # Formatação para convolução 1D (Adição do canal na última dimensão)
     X_train = np.expand_dims(X_train, axis=-1)
@@ -255,27 +306,33 @@
     classes = np.unique(y_train)
     weights = compute_class_weight('balanced', classes=classes, y=y_train)
     class_weights = dict(zip(classes, weights))
+    print("[class_weight]", {int(k): float(v) for k, v in class_weights.items()})
 
     logging.info("Compilando a arquitetura CNN de referência...")
     model = build_model_phukan_2025()
 
     logging.info("Iniciando treinamento do modelo...")
-    model.fit(
+    history = model.fit(
         X_train, y_train, 
         validation_data=(X_test, y_test),
         epochs=args.epochs, 
         batch_size=args.batch_size,
         class_weight=class_weights, 
-        verbose=1 
+        verbose=2, shuffle=True
     )
 
-    model_path = MODELS_DIR / f'phukan_2025_{args.mode}.h5'
+    model_path = CTX["out_dir"] / f'phukan_2025_{args.mode}.h5'
     model.save(model_path)
     logging.info(f"Modelo exportado para: {model_path}")
 
     logging.info("Executando inferência no conjunto de teste e gerando artefatos...")
     y_pred = np.argmax(model.predict(X_test, verbose=0), axis=1)
     generate_evaluation_artifacts(y_test, y_pred, args.mode)
+    rotulos.gravar_resultado(CTX["out_dir"], args, y_test, y_pred,
+                             confusion_matrix(y_test, y_pred, labels=[0, 1, 2]), history.history, reg_teste)
+    assert len(reg_teste) == len(y_test)
+    for r, v in rotulos.recall_por_registro(reg_teste, y_test, y_pred).items():
+        print(f"[recall_registro] {r} classe={v['classe']} n={v['n']} recall={v['recall']:.4f}")
     
     logging.info("Rotina finalizada com sucesso.")
 
```
