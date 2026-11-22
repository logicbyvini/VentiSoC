# PROTOCOLO — Retreino do modelo de FV para hardware (target_hw_v2)

**Estado: RASCUNHO PARA APROVAÇÃO (Fase 0, 2026-11-21). Nenhum treino foi executado.**

**Atualização 2026-11-22 (item 15 da FV):** decisões D1–D10 e regra da poda aprovadas pelo autor (§12.1). Elas prevalecem
sobre o texto das §§3–10 onde houver conflito. O texto original fica como registro. Contagens em §12.2. Ainda nenhum treino.
Itens marcados **[DECISÃO]** dependem do autor. Depois da aprovação, este documento é congelado e
qualquer mudança vai para o *Registro de mudanças* (§13) com data e motivo.

---

## 1. Achados da auditoria que motivam o protocolo

| # | Achado | Evidência |
|---|---|---|
| A1 | **Rótulo da classe FV estava errado.** Modelos antigos rotulavam o registro CUDB inteiro como FV. No CUDB a FV ocupa só o trecho entre `[` e `]`; o início médio é 5:47 ± 2:01 após o começo do registro (documentação PhysioNet/CUDB). O VF_HW antigo lia só as primeiras 35 000 amostras (140 s): **0 de 872 janelas "FV" de treino e 0 de 220 de teste estavam dentro de FV anotada**. No VF_BASE (registro inteiro), só 28,6 % (treino) e 20,8 % (teste) estavam. | `results/audit/old_label_audit.csv`, `src/audit_old_labels.py` |
| A1b | As 220 janelas de teste reconstruídas batem com o CSV antigo: `sensibilidade_FV` 0,98636… = 217/220 e `precisao_FV` 0,834615… = 217/260. As 202 do VF_BASE batem com o suporte VT/VF de `metrics_report_paper.txt`. Ressalva: os argumentos reais das execuções antigas não foram registrados; a reconstrução assume os padrões do código. | `ml/vf/target_hw/results/performance_metrics_3classes.csv`, `ml/vf/baseline/results/metrics_report_paper.txt` |
| A2 | Classe Normal antiga = registros MITDB inteiros, também sem consultar anotações (ex.: 106 tem bigeminismo e VT; 230 tem pré-excitação). | `results/audit/annotation_audit.csv` |
| A3 | Seleção no teste: early stopping, ReduceLROnPlateau e checkpoint usavam `test_loader`. | `ml/vf/target_hw/src/model.py`, linhas 340–445 |
| A4 | Janela: 1250 amostras no treino; 1000 no HLS (`input_t`), no TorchScript (`export_model.py`) e no RTL (`cnn_top.sv`, AvgPool 40 = 1000/5/5). | arquivos citados |
| A5 | MITDB/NSTDB (360 Hz) não reamostrados nos baselines; no VF_HW, reamostragem linear sem anti-aliasing. | código antigo |
| A6 | Procedência quebrada: dois `*_PODADA.pt` homônimos; `OutputDir` do hls4ml de outro projeto; só csynth, sem csim/cosim. | README raiz; `hls4ml_config.yml` |
| A7 | hls4ml 1.3.0 (ambiente local) **não aceita `AdaptiveAvgPool1d`**; `AvgPool1d(40)` funciona e é o que o RTL implementa. csim (compile + predict) funciona com o GCC 16.2.1 local. | `logs/phase0/smoke_hls4ml.log` |
| A8 | Não há Vitis HLS nem Vivado na máquina: síntese, timing e cosim não podem ser executados aqui. | `which vitis_hls vivado` |
| A9 | Downloads conferidos contra `SHA256SUMS.txt` da PhysioNet: 213/213 arquivos `.hea`/`.atr` OK. | §11 |

## 2. Bases de dados (PhysioNet, versão 1.0.0 de cada uma)

| Base | Uso | Fs | Sujeitos | Rótulo usado |
|---|---|---|---|---|
| VFDB (`vfdb`) | FV e não-FV | 250 Hz | 22 registros = 22 sujeitos | anotações de ritmo `aux_note` |
| CUDB (`cudb`) | só FV | 250 Hz | 35 registros = 35 sujeitos | trecho entre `[` e `]` |
| MITDB (`mitdb`) | não-FV (e FV do 207) | 360 Hz | 48 registros, **47 sujeitos (201 e 202 são o mesmo paciente)** | anotações de ritmo `aux_note` |
| NSTDB (`nstdb`) | fonte de ruído (bw, em, ma) | 360 Hz | — | — |

Derivação: canal 0 de todos os registros. Registros lidos inteiros (sem truncar em N amostras).

## 3. Definição de classes e janelas

Janela = **1000 amostras a 250 Hz (4 s)**, em todo o fluxo (treino, poda, hls4ml, vetores de teste).

| Classe | Definição |
|---|---|
| 0 — não-FV | Ritmo anotado em VFDB/MITDB exceto VT, VF, VFIB, VFL, NOISE, ASYS e trechos sem rótulo. Inclui N, AFIB, AFL, B, T, BI, NOD, SVTA, PM, IVR, etc. |
| 1 — FV | VFDB `(VF`, `(VFIB`, `(VFL`; MITDB `(VFL`; CUDB entre `[` e `]`. **[DECISÃO D1]** incluir VT (`(VT`)? Proposta: **não** (classe = FV/flutter, coerente com o nome do alvo). Nesse caso as janelas de VT ficam fora do treino e da seleção, e no teste se reporta uma única vez, de forma descritiva, a fração classificada como FV. |
| 2 — ruído | Janela da classe 0 com ruído NSTDB somado (§4.3), como no artigo de referência (Seção II-B: ruído somado a segmentos não-VT/VF). **[DECISÃO D3]** Proposta: ruído sintético como no artigo, e não ruído puro como nos modelos antigos. |

Regras de pureza:
- A janela só é aceita se estiver inteiramente dentro de um trecho de uma única classe.
- Margem de guarda de **2 s** em torno de toda transição de rótulo (inclusive `[`/`]`, porque a PhysioNet descreve o início da FV no CUDB como aproximado).
- Trechos do CUDB fora de `[...]` são **excluídos**: as anotações "não são definitivas", todos os batimentos estão marcados como normais e a VT precede a FV. **[DECISÃO D2]** confirmar a exclusão.

Disponível antes da margem de guarda (`results/audit/window_counts.csv`): FV 1664 janelas em 42 sujeitos (CUDB 926, VFDB 705, MITDB 33); VT 1287; não-FV 28 603; 104 sujeitos.
**Risco de atalho:** o CUDB fornece 56 % das janelas de FV e nenhuma de não-FV, então "ser do CUDB" pode substituir "ser FV". Mitigação no §6 (métricas restritas ao VFDB).

## 4. Pré-processamento (idêntico em treino, validação e teste)

1. Leitura do canal 0, registro inteiro.
2. MITDB e NSTDB: 360 → 250 Hz com `scipy.signal.resample_poly(up=25, down=36)` (FIR polifásico com anti-aliasing). Os índices das anotações são multiplicados por 250/360 e arredondados.
3. Construção de cada janela a partir do sinal reamostrado bruto, no intervalo [início − 10 s, início + 4 s). Janelas sem 10 s de histórico são descartadas.
4. (Só classe 2) Ruído somado em todo o intervalo de 14 s **antes** da filtragem (§4.3).
5. Filtro Butterworth passa-faixa de ordem 4, 0,5–25 Hz, **causal** (`sosfilt`, implementável no host em fluxo contínuo), aplicado aos 14 s. Os 10 s iniciais (transitório) são descartados e as últimas 1000 amostras são mantidas.
6. Normalização por janela: (x − mediana)/IQR, seguida de 5·tanh(x/5). Janelas com IQR < 1e-4 ou NaN são descartadas. **Nenhuma estatística é ajustada no conjunto de dados**: tudo é por janela, então não há o que vazar.
7. Passo das janelas: **500 no treino** (sobreposição de 50 % só dentro de registros de treino) e **1000 na validação e no teste** (sem sobreposição). Como a divisão é por sujeito, nenhuma janela atravessa conjuntos.

### 4.3 Classe ruído
- Fontes: NSTDB `bw`, `em`, `ma` (reamostrados para 250 Hz) e ruído gaussiano branco; o tipo é sorteado com probabilidade uniforme.
- Cada registro NSTDB é cortado em **6 blocos contíguos no tempo**, um por grupo (teste + 5 dobras). Cada grupo só usa o seu bloco.
- **SNR medida no sinal filtrado** (os 4 s finais de sinal limpo filtrado × ruído filtrado, separadamente; o filtro é linear), sorteada uniformemente em **[−6, 0] dB**.
- Por sujeito, 25 % das posições de janela da classe 0 são sorteadas (semente fixa) e convertidas em ruído; essas posições **saem** da classe 0 (sem duplicar a mesma posição em duas classes).
- As janelas de ruído são geradas **uma vez**, salvas em `data/cache/` e registradas no `MANIFEST.sha256`.

## 5. Divisão por sujeito

Script `src/make_split.py`, semente 20261121:
- Estratos (base, tem_FV).
- Ordenação por nº de janelas de FV, com distribuição em serpentina entre 6 grupos.
- Grupo de teste sorteado.

`data/split_v1.json` é uma **proposta**: depende de D1/D2 e da margem de guarda. Após as decisões, o mesmo script, sem outra mudança, gera `split_v2.json`, que é congelado antes de qualquer treino.

Proposta atual (split_v1):

| Grupo | Sujeitos | c/ FV | Jan. FV | Jan. VT | Jan. não-FV | Maior sujeito (% da FV do grupo) |
|---|---|---|---|---|---|---|
| **teste** | 17 | 6 | 253 | 277 | 4465 | vfdb_426 (64 %) |
| fold0 | 17 | 5 | 366 | 100 | 5116 | vfdb_430 (75 %) |
| fold1 | 17 | 8 | 346 | 168 | 4496 | vfdb_422 (37 %) |
| fold2 | 17 | 7 | 229 | 326 | 4572 | cudb_cu07 (35 %) |
| fold3 | 18 | 8 | 226 | 177 | 4929 | cudb_cu01 (32 %) |
| fold4 | 18 | 8 | 244 | 239 | 5025 | cudb_cu20 (27 %) |

Teste: cu06, cu14, cu16, cu24, cu28, cu34; mitdb 105, 107, 203, 208, 212, 215, 220; vfdb 426, 427, 607, 615.

Dominância por sujeito (vfdb_426 = 64 % da FV do teste; vfdb_430 = 75 % do fold0) → a sensibilidade **macro por sujeito** é métrica co-primária (§6).

**Validação:** validação cruzada agrupada em 5 dobras sobre os 87 sujeitos não-teste para todas as decisões (§7). A validação simples teria 5–8 sujeitos com FV, pouco demais.

## 6. Métricas (definidas antes dos resultados)

- Decisão: **argmax** dos 3 logits, sem limiar ajustável (é o que firmware e RTL fazem).
- **Se_FV (janela)**: janelas de FV preditas como FV ÷ janelas de FV.
- **Se_FV (macro‑sujeito)**: média, entre sujeitos com ≥ 1 janela de FV no conjunto, da sensibilidade de cada sujeito.
- **Sp_FV**: janelas **não-FV (classe 0 + classe 2)** não preditas como FV ÷ janelas não-FV.
- **PPV_FV**, F1 macro (3 classes), acurácia balanceada (3 classes), recall de cada classe, matriz de confusão 3×3, AUC FV-vs-resto (softmax).
- **Escore de seleção S = √(Se_FV macro‑sujeito × Sp_FV).**
- Relatórios obrigatórios no teste:
  - tabela por sujeito;
  - métricas por base;
  - **verificação de atalho: Se_FV e Sp_FV restritas aos sujeitos do VFDB** (mesmos pacientes nas duas classes);
  - janelas limpas classificadas como ruído (perda de monitorização);
  - fração das janelas de VT classificadas como FV (descritivo, se D1 = sem VT).
- Curvas por época: treino e validação medidos do mesmo jeito (modo `eval`, janelas limpas sem augmentation, argmax, mesma perda). Para a curva, o treino usa as janelas com passo 1000.

## 7. Treino (Fase 1 — modelo denso)

- Arquitetura densa **fixa** (não há busca de arquitetura):
  - Conv1d(1→16, k11, p5, sem bias) + BN + ReLU + MaxPool(5)
  - Conv1d(16→32, k7, p3) + BN + ReLU + MaxPool(5)
  - Conv1d(32→48, k5, p2) + BN + ReLU + **AvgPool1d(40)**
  - Flatten, Dropout(0,4), Linear(48→3)
  - É a topologia antiga com o pooling final compatível com hls4ml e RTL.
- Perda: entropia cruzada. Otimizador AdamW, lr 1e-3, weight decay 1e-3, batch 64, máximo de 60 épocas.
- ReduceLROnPlateau (fator 0,5, paciência 4) e early stopping (paciência 10), ambos sobre **S na validação da dobra**. Checkpoint = melhor S na validação.
- Amostragem: `WeightedRandomSampler` com peso ∝ (1/N_classe) × n_(sujeito,classe)^−0,5, renormalizado por classe. Época = nº de janelas de treino.
- Augmentation (só treino): ganho U(0,85; 1,15) e inversão de polaridade p = 0,5. Ruído e espículas sintéticas **não** entram (confundiriam a classe 2).
- Sementes: **0, 1, 2**. CV: 5 dobras × 3 sementes. Resultado reportado como média ± desvio padrão (por dobra e global).
- **Candidato final (denso):**
  - treino nas dobras 0–3, validação na **fold4**;
  - fold4 foi fixada pela regra "dobra com menor participação do maior sujeito na FV" (27 %), decidida antes de qualquer resultado;
  - semente 0;
  - early stopping e checkpoint pela fold4.
  - As sementes 1 e 2 na mesma partição são treinadas e reportadas na validação; **não** são escolhidas nem avaliadas no teste. **[DECISÃO D6]**

## 8. Poda (Fase 2)

- Poda **estruturada por filtro, norma L1** (como antes; reduz canais, o que hls4ml e RTL aproveitam).
- Retenções r ∈ {1,0; 0,75; 0,5; 0,4; 0,3; 0,25; 0,2}, com canais = max(1, ⌊c·r⌋) por camada.
- Cada modelo denso de cada (dobra, semente) é podado e passa por fine-tuning de até 20 épocas (lr 3e-4, mesma regra de early stopping na dobra de validação).
- **Regra de escolha:**
  - menor retenção (menos MACs) com média CV de S ≥ S_denso − 1,0 pp **e** Se_FV macro‑sujeito ≥ denso − 2,0 pp;
  - desempate: menos MACs, depois menos parâmetros.
- Custo de cada ponto, analítico, porque não há síntese local: parâmetros, MACs por janela e multiplicadores estimados ≈ Σ_camadas (n_in·k·n_out)/ReuseFactor.
- Candidato final podado = poda do candidato denso final + fine-tuning com validação na fold4.

## 9. hls4ml (Fase 3)

- hls4ml 1.3.0, backend **Vitis** (o projeto antigo foi gerado no Vitis HLS 2023.2), parte xc7z020clg400-1, `io_stream`, Strategy Resource.
- OutputDir: `target_hw_v2/hls/<versão>/`.
- **Precisão:** grade ap_fixed<W,I> com W ∈ {10, 12, 14, 16, 18} e I ∈ {6, 8} (acumuladores `auto`). Escolha na **fold4**: menor W com concordância de argmax HLS×PyTorch ≥ 99,5 % e queda de S ≤ 0,5 pp.
- **ReuseFactor** não altera a numérica do csim, então não é escolhido por concordância. É escolhido pelo orçamento: o menor RF cuja estimativa de multiplicadores fique ≤ 50 % dos DSPs.
- csim (`compile` + `predict`): métricas na fold4 e concordância com o PyTorch.
- Síntese, cosim e timing: **não executáveis aqui** (A8). O projeto é gerado pronto (`build_prj.tcl`) e o README lista os comandos pendentes.

### Orçamento alvo na Zynq-7020 (xc7z020clg400-1) **[DECISÃO D4]**

| Recurso | Disponível | Alvo (≤ 50 %) | Antigo (estimativa csynth) |
|---|---|---|---|
| LUT | 53 200 | ≤ 26 600 | 42 073 (79 %) |
| FF | 106 400 | ≤ 53 200 | 85 855 (80 %) |
| BRAM_18K | 280 | ≤ 140 | 170 (60 %) |
| DSP | 220 | ≤ 110 | 57 (25 %) |
| Relógio | — | **100 MHz (10 ns)** | alvo 5 ns, estimado 7,966 ns |
| Latência | — | ≤ 1 ms por janela de 4 s | 0,274 ms |

A margem de 50 % deixa espaço para DMA/AXI e para a lógica do PS-PL. 100 MHz é realista: a estimativa antiga não fechou 200 MHz, e 100 MHz é o FCLK padrão da PYNQ-Z2.

## 10. Teste (Fase 4)

- Avaliado **uma vez**, depois de congelados: denso final (s0), podado final (s0) e csim HLS do podado. Mais nenhum.
- Se o novo modelo for pior que o antigo, isso é resultado.
- Comparação com os modelos antigos: números **como relatados** nos arquivos antigos, marcados como **não comparáveis** (outros sujeitos, janela de 1250 amostras, rótulo de FV incorreto — A1, seleção no teste — A3). **Não** reavaliar os checkpoints antigos no novo teste: o mitdb_105 (agora no teste) estava no treino do VF_HW antigo. **[DECISÃO D5]**

## 11. Procedência

- Downloads em `data/raw/<base>/` conferidos contra `SHA256SUMS.txt` da PhysioNet antes de usar (feito na Fase 0 para `.hea`/`.atr`; os `.dat` serão conferidos no download).
- Checkpoints: `weights/<estágio>_<config>_f<val>_s<semente>_<AAAAMMDD>.pt`, sha256 no `MANIFEST.sha256`. Os scripts **recusam sobrescrever**.
- Logs, `training_history.json`, curvas e saídas do hls4ml ficam em `target_hw_v2/` (`logs/`, `results/`, `hls/`), nunca em `/tmp`.
- Cache de janelas: `data/cache/windows_<split>.npz` com hash no manifesto.
- Ambiente: conda `spyder-env` (torch 2.12.1, wfdb 4.3.1, hls4ml 1.3.0, scipy 1.18.1, numpy 2.5.4, scikit-learn 1.9.0), GCC 16.2.1, CPU.
- `.gitignore` local ignora `data/raw/` e `data/cache/`.

Hashes dos artefatos da Fase 0:
```
61dc366e03ec4048f3bd84ad51c47fb3a9276ba6c6abda43437c7b096e55dd10  src/audit_annotations.py
ab8518c98967f24247b5c2bf619ee823a5a8148c2bf4244db60bea729cbe9f91  src/audit_old_labels.py
344f9c400ee094a9f679cd587d3f8bf3e553d89154fdd1ef8df9a2210eacb58d  src/audit_window_counts.py
327fdd75455693273a8f0cdeecb1a040c6b90eaed4748a7d40ac35a5da86496e  src/make_split.py
e0b859b3f3c675ebb50440570575dd146994d3254a662cc49aca6bc5eb9d32c9  src/smoke_hls4ml.py
e7c87736af053e5110b9c07d9c08e1d6313bcacbabacaa206d2afa54fb7ab738  results/audit/annotation_audit.csv
564f0c7fe8c80127a73ea699dff371adffb66ad5b20b1d458ef20fe6dadd6e07  results/audit/annotation_audit.json
e4a4aa6c01894725901240a2c0649e044c89e131ee3a23d47e7b98484ce7dcc4  results/audit/old_label_audit.csv
6bd6f0b87f9b870365a1e8271ce9fbc59bedd8baf684623cd890740f53c43a69  results/audit/window_counts.csv
ff61b05a5b918bbd36109c0fe33fa6698688b81610067288fa3a6439338e2266  data/split_v1.json   (proposta)
```

## 12. Decisões pendentes
| ID | Pergunta | Proposta |
|---|---|---|
| D1 | VT na classe FV? | Não; VT reportada de forma descritiva no teste |
| D2 | Excluir CUDB fora de `[...]`? | Sim |
| D3 | Classe ruído: sintética (artigo) ou ruído puro (modelos antigos)? | Sintética, SNR −6 a 0 dB |
| D4 | Relógio e orçamento | 100 MHz; ≤ 50 % de cada recurso |
| D5 | Comparação com os modelos antigos | Números como relatados, marcados como não comparáveis; sem reavaliar os checkpoints antigos |
| D6 | Sementes 1 e 2 no teste? | Não (só validação) |

## 12.1 Decisões do autor (2026-11-22, sessão "TCC2-FV-15")

| ID | Decisão |
|---|---|
| D1 | **VT fora da classe 1**, fora do treino e fora da seleção. No teste final, o modelo roda nas janelas de VT do grupo de teste e se reporta a fração classificada como FV (descritivo; é o comportamento clínico relevante). |
| D2 | **CUDB fora de `[...]` excluído.** Congelado aqui: (a) Se_FV e Sp_FV restritas aos sujeitos da VFDB são **co-primárias**, reportadas junto com as globais e com o mesmo destaque; (b) métricas por base (CUDB, VFDB, MITDB) no teste; (c) limitação registrada: risco de atalho por base no CUDB (só fornece classe 1). O escore de seleção S (§6) não muda. |
| D3 | **Classe ruído = ECG da classe 0 + ruído somado** (§4.3), SNR em [−6, 0] dB. |
| D4 | 100 MHz e ≤ 50 % de cada recurso, **válido só para o item 17a** (Fase 3). Sem Vivado (A8), a conferência é analítica. |
| D5 | Modelos antigos: números como relatados, marcados como **não comparáveis**; checkpoints antigos não são reavaliados. |
| D6 | Teste: semente 0 é o número reportado. Sementes 1 e 2 do **denso** (mesma partição, val. fold4) são avaliadas no teste como **descritivo secundário**; nada é escolhido por elas. Podado e csim: só s0. |
| D7 | **O item 15 termina no PyTorch** (denso e podado). A Fase 3 (hls4ml, precisão, RF, csim) é o item 17a. Emenda ao §10: o teste do PyTorch (denso s0/s1/s2 e podado s0) é avaliado uma vez no item 15; o csim do podado é avaliado no teste uma vez no item 17a. **Condição:** a regra de escolha da precisão do hls4ml na fold4 (§9) é escrita e commitada **antes do primeiro acesso ao teste**. Sem esse commit, o teste do csim não é permitido. |
| D8 | Código do experimento em `target_hw_v2/src/`; conferidores em `doc/ml_spec/scripts/`. |
| D9 | `hls/smoke_phase0/` (firmware gerado, regenerável) fica fora do git; o log e o script entram. |
| D10 | Anotações de qualidade de sinal (`~`) não são consultadas. Registrado como limitação; contagem descritiva das janelas afetadas em §12.2. |
| Poda | **Regra mecânica:** se o cronômetro da E6 estimar que os 105 *fine-tunes* (7 retenções × 5 dobras × 3 sementes) cabem em **≤ 10 h de CPU**, rodam os 105. Senão, rodam os **35** (semente 0). Aplicada sem nova consulta. Estimador, fixado antes da medição: T₁₀₅ = 105 × 20 épocas × (t_treino + t_aval), com t_treino = 1 época de treino do modelo **denso** (limite superior para os podados) em tensores sintéticos do tamanho da **maior** partição de treino (passo 500) e t_aval = 1 passagem `eval` no treino com passo 1000 + 1 na maior validação com passo 1000, nas threads padrão do torch. Sem desconto por *early stopping*. |

### Interpretações de implementação (fixadas antes das contagens)
- **Guarda de 2 s (§3):** aplicada em toda fronteira entre trechos de **classes diferentes** (0, 1, VT, excluído). Trechos consecutivos da mesma classe são unidos antes (ex.: `(N` → `(AFIB` não gera guarda; `(N` → `(VT` gera). O início e o fim do registro não são transição; o trecho antes da 1ª anotação de ritmo é "excluído" (sem rótulo), então gera guarda.
- **Histórico de 10 s (§4, passo 3):** janela que começa em s exige s ≥ 2500 (amostras a 250 Hz) e s + 1000 ≤ comprimento do sinal (MITDB: comprimento reamostrado). A pureza vale só para [s, s + 1000); o histórico pode atravessar trechos.
- **Posições:** dentro de cada trecho útil [a + 500, b − 500), s = a + 500 + k·passo. Passo 1000 nas contagens da divisão (como na Fase 0) e na val./teste; passo 500 no treino.
- **CUDB:** classe 1 = [`[`, `]`); `[` sem `]` vai até o fim do registro (como `audit_window_counts.py:57-58`); fora disso, excluído.
- **Filtro (§4, passo 5):** `scipy.signal.butter(4, [0.5, 25], btype="bandpass", fs=250, output="sos")` (ordem 4 do protótipo passa-baixas, ou seja, 8 polos), `sosfilt` sobre os 14 s.
- **Ruído (§4.3):** os 6 blocos de cada registro NSTDB são atribuídos na ordem teste, fold0…fold4. Cada janela de ruído toma um trecho de 14 s sorteado dentro do bloco do seu grupo. O gaussiano é N(0, 1) gerado por janela. A conversão de 25 % é sorteada por (sujeito, passo), separadamente nas posições de passo 500 e de passo 1000, com `numpy.random.default_rng(20261121)` mais o grupo, o passo e o sujeito na semente.
- **VT:** contada em todos os grupos (descritivo); no cache, só as janelas de VT do grupo de teste (passo 1000).

## 12.2 Contagens (E2–E6, 2026-11-22; sem treino) — PARADA 1

Tabelas completas: `results/contagens_v2.txt` (gerado por `doc/ml_spec/scripts/confere_target_hw_v2_contagens.py`;
conferência em `doc/ml_spec/dados/confere_target_hw_v2_contagens.txt`, resultado OK).
- **Dados:** 108 `.dat` conferidos contra os `SHA256SUMS.txt` da PhysioNet, 0 falhas (`logs/fase0b/baixa_dat.log`).
- **Anotações (passo 1000):** FV 1564, VT 1235, não-FV 28 780; 104 sujeitos, 42 com FV (`logs/fase1_contagens/window_counts_v2.log:4`).
  Sem guarda e sem histórico, o contador v2 reproduz FV 1664 e VT 1287 da Fase 0 (§3). No não-FV, a união de trechos da
  mesma classe soma janelas (29 168 contra 28 603) e a guarda com o histórico tira 388.
- **split_v2:** mesmo algoritmo e mesma semente. O grupo de teste **mudou** em relação ao `split_v1` (a serpentina depende
  das contagens). Teste: cu14, cu16, cu24, cu28, cu29, cu34; mitdb 101, 102, 113, 123, 210, 217, 222; vfdb 426, 427,
  607, 615. **O mitdb_105 saiu do teste** (foi para a fold4), então a justificativa da D5 citada no §10 ("o mitdb_105,
  agora no teste") não vale mais. A D5 continua sustentada por A1, A3 e A4. A regra da fold4 escolhe de novo a fold4 (31,1 %).
- **Teste (passo 1000, após descartes):** 17 sujeitos, 6 com FV; classe 0 = 3350, 1 = 222, 2 = 1117, VT = 265.
  FV por sujeito: vfdb_426 158, cu16 22, cu29 15, cu24 14, cu34 11, cu28 2.
- **Achado (D2, co-primária VFDB):** no teste, o subconjunto VFDB tem 4 sujeitos e **só 1 com FV** (vfdb_426, 158 janelas,
  71 % da FV do teste). A Se_FV restrita à VFDB no teste é a sensibilidade de um único paciente. Nas dobras, o subconjunto
  VFDB tem 1–2 sujeitos com FV.
- **Treino do CV (passo 500):** de 39 857 a 41 273 janelas por partição; a classe 1 tem de 1597 a 1902.
- **Achado (descartes por NaN, regra do §4 passo 6):** todos são de FV da CUDB. O formato 212 da CUDB usa o ADC −2048 (trilho
  negativo, saturação) como "amostra inválida" do WFDB, e o `wfdb` o converte em NaN. Como o `sosfilt` propaga o NaN, um NaN
  no histórico de 10 s também descarta a janela. No passo 1000: teste 21 de 243 (9 com NaN nos 4 s, 12 só no histórico);
  em todas as dobras, de 19 a 65 por dobra. 20 registros da CUDB são afetados.
- **D10:** 524 janelas não-FV da MITDB (passo 1000) contêm uma anotação `~`; 3 de FV na CUDB e 1 de VT.
- **Classe 2:** bw 4921, em 4838, gauss 4758, ma 4812 (todos os grupos e passos); SNR em [−6,00; 0,00] dB; bloco NSTDB
  de 301 s por grupo.
- **Determinismo:** o teste p1000 e a fold4 p500, reconstruídos em memória, têm o mesmo hash de conteúdo
  (`logs/fase1_contagens/determinismo.log`). O sha256 dos `.npz` (no `MANIFEST.sha256`) não é reprodutível, por causa da
  data gravada no zip; o que vale para o determinismo é o hash do conteúdo em `results/contagens_v2.json`.
- **Cronômetro (regra da poda):** t_treino 10,2 s + t_aval 1,7 s → T₁₀₅ = 6,94 h ≤ 10 h → **rodam os 105 *fine-tunes***
  (`doc/ml_spec/dados/cronometro_target_hw_v2.txt`).

## 12.3 Decisões do autor na PARADA 1 (2026-11-22, antes de qualquer treino e de qualquer resultado)

- **Guarda (1a):** a expressão "toda transição de rótulo" do §3 (l. 47) é interpretada como **toda fronteira entre classes**.
  VT conta como classe própria: `classe()` devolve `"vt"` para `(VT` (`src/window_counts_v2.py:35-36`), a união só junta
  trechos da mesma classe (`:81`) e a guarda vale em toda fronteira entre trechos (`:95-96`). Logo VT↔FV e VT↔não-FV têm
  guarda; `(N`→`(AFIB` não tem.
- **Filtro (1b):** segue o código antigo do `target_hw`, `butter(order, [low, high], btype="band")` com `order=4`
  (`ml/vf/target_hw/src/model.py:54,58,101`), ou seja, 8 polos. Fica `butter(4, [0.5, 25], btype="bandpass")`. Diferença
  mantida: o antigo usa `filtfilt` (fase zero); a v2 é causal (`sosfilt`, §4 passo 5).
- **Trava da D7: regra completa de escolha da precisão do hls4ml** (Fase 3, item 17a). Commitada antes da E8, ou seja,
  antes de qualquer resultado da fold4. **Substitui a l. 147 do §9.**
  1. Grade: `ap_fixed<W,I>`, W ∈ {10, 12, 14, 16, 18}, I ∈ {6, 8}, acumuladores `auto`. Não se acrescentam pontos depois
     de ver resultados.
  2. Referência: o checkpoint PyTorch **float** do podado final congelado (s0, validação fold4), avaliado na fold4 (passo
     1000, mesmas janelas do cache). S_ref = S (§6) desse modelo na fold4; argmax_ref = argmax por janela.
  3. Critério por ponto (W, I): concordância de argmax csim × argmax_ref na fold4 ≥ 99,5 % **e**
     S_csim ≥ S_ref − 0,005 (0,5 pp, com S em [0, 1]).
  4. Escolha: a **menor largura W** entre os pontos que passam (custo menor). Empate no mesmo W (I = 6 e I = 8 passam):
     maior concordância; persistindo, maior S_csim; persistindo, I = 6.
  5. Se nenhum ponto passar: o 17a reporta a falha, com a grade inteira na fold4. O csim usa a menor largura testada
     (W = 10, I pelo desempate do passo 4 sem o critério) **só como descritivo**, e não como modelo aprovado.
     **Proibido relaxar o critério** ou ampliar a grade.
  6. O teste do csim (17a) é avaliado uma vez, com o ponto escolhido (ou o descritivo do passo 5).
- **Co-primária VFDB (3) — altera a D2 (a):** a métrica co-primária restrita à VFDB passa a ser a **VFDB OOF do CV**.
  Motivo: no teste há só 1 sujeito VFDB com FV (§12.2). Decidido antes de qualquer resultado.
  - OOF: para cada dobra k, as predições na dobra k (passo 1000) do modelo treinado nas outras 4 com validação em k.
    Une-se as 5 dobras, com os 7 sujeitos VFDB com FV (1 + 1 + 1 + 2 + 2; `results/contagens_v2.txt:22-31`).
  - Se_FV e Sp_FV restritas aos sujeitos VFDB, por janela e macro por sujeito. Denso: s0 é o número reportado; s0–s2 dão a
    média ± dp como descritivo. Podado: retenção escolhida, s0.
  - Ressalva: o checkpoint de cada dobra é escolhido por S na própria dobra (*early stopping*), então o OOF é levemente
    otimista. Vale para todas as métricas de CV.
  - No teste, a VFDB fica como **descritivo por sujeito**.
  - **Acréscimo obrigatório no teste:** Se_FV e PPV_FV **por sujeito**, e a média por sujeito (macro) ao lado da média
    por janela. O macro de Se é tomado sobre os sujeitos com ≥ 1 janela de FV; o de PPV, sobre os sujeitos com ≥ 1 janela
    predita como FV. Limitação: o vfdb_426 tem 71 % das janelas de FV do teste (158/222).
  - Idem para o descritivo de VT da D1: fração classificada como FV por sujeito, macro e por janela. Limitação: o vfdb_427
    tem 220 das 265 janelas de VT.
- **Descartes por NaN (4):** descartar (regra do §4 passo 6). Limitação: todos são de FV da CUDB e removem janelas
  saturadas (provavelmente FV grosseira), que acontecem na prática clínica.
- **Poda — esclarecimento da regra (antes de qualquer resultado):** "≤ 10 h de CPU" quer dizer **tempo de relógio**
  (cabe numa noite). Com T₁₀₅ = 6,94 h, rodam os 105.
- **C3 independente:** 30 janelas sorteadas e conferidas direto do `.atr`, por um script que não importa `segmentos()`.

## 13. Registro de mudanças
| Data | Mudança | Motivo |
|---|---|---|
| 2026-11-21 | Criação do rascunho | Fase 0 |
| 2026-11-21 | `logs/phase0/smoke_hls4ml.log` contém só a 2ª execução (com AvgPool1d(40)); a 1ª, com AdaptiveAvgPool1d, falhou com `Exception: Unsupported layer AdaptiveAvgPool1d` e o log foi sobrescrito | registro de procedência |
| 2026-11-22 | Decisões D1–D10 e regra da poda (§12.1), e linha de estado abaixo da l. 3 | aprovação do autor (item 15) |
| 2026-11-22 | **Correção do §5 (l. 77):** a frase "o mesmo script, sem outra mudança, gera `split_v2.json`" é falsa. `make_split.py` tem a saída e a versão fixas (l. 21, 56), recusa sobrescrever (l. 25-26) e lê o CSV da Fase 0 (l. 27). O `split_v2` é gerado por `src/make_split_v2.py`, cópia com só entrada, saída, versão e regra registrada diferentes (mesma semente, mesmo algoritmo) | fidelidade do registro; os arquivos da Fase 0 (hash no §11) não são alterados |
| 2026-11-22 | **Correção do §3/§4:** `audit_window_counts.py` não aplica a guarda de 2 s nem os 10 s de histórico (l. 39-40). Contagens da v2 por `src/window_counts_v2.py` → `results/audit/window_counts_v2.csv`; o `window_counts.csv` da Fase 0 fica intacto | idem |
| 2026-11-22 | **Correção do §7:** a regra da fold4 ("menor participação do maior sujeito na FV") foi calculada sobre o `split_v1` (§5, l. 88). Ela é reaplicada, sem outra mudança, ao `split_v2`; a dobra resultante é a de validação do candidato final | o `split_v1` era proposta |
| 2026-11-22 | **Emenda ao §10 (D7):** teste do PyTorch no item 15; teste do csim no item 17a, condicionado ao commit da regra de precisão antes do 1º acesso ao teste | decisão do autor, antes de qualquer acesso ao teste |
| 2026-11-22 | §12.2: contagens da PARADA 1. Além dos arquivos aprovados, `build_windows.py` grava `results/contagens_v2.json` (contagens e hash do conteúdo); o cronômetro ficou em `doc/ml_spec/scripts/cronometro_target_hw_v2.py` (D8), fora da pasta | registro da E2–E6 |
| 2026-11-22 | A justificativa da D5 no §10 ("mitdb_105, agora no teste") não vale para o `split_v2` (o mitdb_105 está na fold4). A D5 não muda | consequência do `split_v2` |
| 2026-11-22 | §12.3: decisões da PARADA 1 — guarda por classe (interpretação do §3), filtro do `target_hw` antigo, regra completa da D7 (substitui a l. 147), **co-primária VFDB passa a ser OOF do CV (altera a D2 (a); decidido antes de qualquer resultado, porque o teste tem 1 sujeito VFDB com FV)**, relatórios por sujeito no teste, descartes por NaN mantidos, "10 h de CPU" = tempo de relógio | decisão do autor, antes de qualquer treino |
| 2026-11-22 | **E7, escolhas de implementação (antes da E8, sem nenhum resultado real):** `src/train.py`, `src/prune.py`, `src/avalia.py`, `src/roda_fase1.sh`. (i) Amostragem: peso n_(j,c)^−0,5 normalizado para somar 1 em cada classe (o fator 1/N_classe fica redundante), sorteio com `torch.multinomial` com reposição. (ii) Augmentation sobre a janela já normalizada do cache. (iii) Checkpoint = 1ª ocorrência do máximo de S. (iv) Poda: L1 do peso original de cada filtro, desempate pelo menor índice. Fine-tune sem ReduceLROnPlateau (o §8 só cita o *early stopping*), melhor S entre as épocas 1–20, semente do denso. (v) Regra da poda: S_ref e Se_ref = média das rodadas **densas** das mesmas dobras e sementes; **se nenhuma retenção passar, o candidato do hardware é o denso (sem poda)**, reportado como falha da regra. (vi) 8 threads, `use_deterministic_algorithms`. Fumaça (2 épocas, 3000 janelas, no scratchpad): logits idênticos em 2 execuções; r = 1,0 reproduz o S do denso antes do fine-tune | registro antes de rodar |
| 2026-11-22 | **E9, correção do executor (antes de qualquer poda):** a 1ª execução de `src/roda_fase1.sh` completou a E8 (15/15) e parou ao entrar na E9, em `rr=$(printf '%.2f' $r)` (l. 22): com `LC_NUMERIC=pt_BR.UTF-8`, o `printf` do bash rejeita "1.0" (`logs/fase1/roda_fase1.log:18`). Nenhum `prune.py` rodou. O laço passa a usar a lista literal `1.00 0.75 0.50 0.40 0.30 0.25 0.20`, os mesmos 7 valores do §8 (l. 138) e de `src/prune.py:33`; nenhum outro trecho do script depende da locale. `prune.py`, `train.py` e `avalia.py` não mudam por isso; os nomes das rodadas (`poda_r{r:.2f}`) são os mesmos. A retomada grava em `logs/fase2/roda_fase2.log` | registro da falha e da correção; nenhum resultado afetado |
