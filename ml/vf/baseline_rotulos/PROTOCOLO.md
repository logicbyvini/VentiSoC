# PROTOCOLO — Revalidação de `baseline` e `baseline_leakage` com rótulos corrigidos (item 16 da FV)

**Estado:** desenho congelado em 2026-11-22, antes de qualquer treino. As etapas 0–2 estão feitas (dados e contagem de
janelas); as decisões do autor sobre a contagem estão no §2.
O critério de reprodução (§6) fica fixo a partir do commit deste arquivo e não muda depois de ver resultados.
Qualquer mudança posterior vai para o §9 (registro de mudanças), com data e motivo.

## 1. Objetivo

Medir o desempenho dos dois baselines de FV (replicação do Phukan et al., 2025) com o rótulo por janela
tirado das anotações. Até aqui o rótulo era constante por registro: CUDB inteiro = VT/VF e MITDB inteiro = Normal.
Também mede a inflação da divisão aleatória (leakage − strict) com esses rótulos.

## 2. Decisões do autor (2026-11-21/22)

- **D16-1. Rótulo "corrigido" = definição do Phukan aplicada corretamente às anotações.** Não é o protocolo da
  `target_hw_v2`. A dependência do item 16 em relação ao item 15 (Tab. 7.6) deixa de valer. O item 15 define classes
  para outro alvo, com FV sem VT (D1 da v2), outras bases, janela de 1000 amostras e reamostragem. O baseline replica o
  artigo: as classes são VT/VF, Normal e Ruído, nos mesmos registros. A regra abaixo não usa nenhuma decisão pendente da v2.
- **D16-2 (a). `(VT` no `aux_note` conta como classe 0, com a mesma regra em todos os registros (CUDB e MITDB).** Motivo:
  se `(VT` conta na MITDB, tem que contar no CUDB, senão a classe 0 teria duas definições.
- **D16-3. Mesmos registros dos scripts originais.**
- **D16-4. Cinco sementes (0–4) por configuração.** Python, NumPy, TF e Keras com semente fixa
  (`tf.keras.utils.set_random_seed`), `enable_op_determinism`, shuffle do `fit` pelo gerador com semente.
  As versões de Python e TF vão para o log e para o `resultado.json`.
- **D16-5. A correção é pura exclusão; `original_filtrado` não é rodado.** Nenhuma janela troca de rótulo
  (`results/contagens/resumo.txt`, conf 2: 0 janelas com rótulo diferente nos dois modos). A regra corrigida só tira
  janelas, e `original_filtrado` repetiria `corrigido` bit a bit. **Por isso toda a mudança de desempenho e de inflação
  entre `original` e `corrigido` é efeito do conjunto de janelas.** Não há efeito de rótulo para separar.
- **D16-6. `(N` do CUDB fica excluído (69 janelas do cu02).** No Phukan a classe 1 vem só da MITDB, então o CUDB
  não é fonte de Normal. A D16-2 vale porque o CUDB é fonte da classe 0. Incluir o `(N` do CUDB só para a
  decomposição ter o que mostrar seria ajustar o desenho ao resultado. As 69 janelas aparecem como `cudb_N_excluido`.
- **D16-7. Duas regras aprovadas.**
  - O conjunto aux da classe 0 inclui também `(VF` e `(VFIB`. Isso não muda nenhuma janela: as 72 do cu01 também
    estão em `[ ]`.
  - Um trecho de ritmo vale até a próxima anotação de ritmo ou até o fim do registro, pela convenção WFDB: a
    anotação `+` marca o início do ritmo, e ele vale até a próxima. Por isso o último `(VT` do cu02 (amostra 124077, sem
    anotação depois) vai até o fim, e dá a 2ª janela do cu02.
  - A mesma função vale para todas as bases (`src/rotulos.py:64-66`, usada em `:77-79`), inclusive para os trechos
    `(N` da MITDB. Os registros 100, 101, 105 e 108 têm uma única anotação `+ (N` (amostras 18, 7, 67, 23).
    519 das 520 janelas de cada um são `aux_N` (`resumo.txt`), o que só acontece com essa convenção.
- **D16-8. Critério do §6 aprovado** (±0,005, ddof = 1, 4/4 verificações) e `random_state=42` no split do leakage.

## 3. Rótulo por janela (`src/rotulos.py`)

| Classe | Regra |
|---|---|
| 0 — VT/VF | Janela inteira dentro da união de: colchetes `[`…`]` (CUDB) e trechos de ritmo `(VT`, `(VF`, `(VFL`, `(VFIB` do `aux_note` (todas as bases) |
| 1 — Normal | Janela inteira dentro de um trecho `(N` da MITDB |
| 2 — Ruído | NSTDB `bw`, `ma` (registros de ruído, sem anotação): todas as janelas |
| excluída | parcial na classe 0; sem rótulo (antes da 1ª anotação de ritmo); outro ritmo (B, T, …); `(N` do CUDB |

- Trecho de ritmo = de uma anotação `+` com `aux_note` "(XX" até a próxima `+` ou até o fim do registro.
  Os `aux_note` de outros símbolos (`~` no cu02) não definem ritmo.
- Índices na frequência **nativa** de cada base. **A falta de reamostragem 360 → 250 Hz da MITDB e da NSTDB (achado
  A5) foi mantida de propósito, por fidelidade aos scripts originais. Não é uma correção.**
- Sem margem de guarda (igual ao `old_label_audit.csv` da v2).
- `vf_mask_colchetes` é cópia de `vf_mask` (`ml/vf/target_hw_v2/src/audit_old_labels.py`, sha256 `ab8518c9…`).
  Nada é importado nem escrito em `target_hw_v2/`.

## 4. Configurações

| Rótulo | Definição |
|---|---|
| `original` | rótulo constante por registro (scripts antigos); controle |
| `original_filtrado` | rótulo constante, só nas janelas que `corrigido` mantém. **Não rodado (D16-5)**; só contado |
| `corrigido` | regra do §3 |

Cada rótulo roda em 2 modos:
- **strict**: `src/train.py`, cópia de `ml/vf/baseline/src/train.py`, divisão por paciente;
- **leakage**: `src/model_replicated.py --mode leakage`, cópia de `ml/vf/baseline_leakage/src/model_replicated.py`.

São 5 sementes por configuração, com 2 rótulos treinados (`original`, `corrigido`): 2 × 2 × 5 = 20 treinos.

No modo leakage, a divisão 80/20 continua com `random_state=42`, como no original. A semente só muda o treino
(inicialização, dropout, shuffle).

Fica igual ao original:
- registros, grade das janelas, filtro e normalização;
- arquitetura, 32 épocas, lote 32, Adam 1e-3;
- pesos de classe: fórmula `compute_class_weight('balanced')` (`baseline/src/train.py:163-164`,
  `model_replicated.py:256-257`);
- `validation_data`: o teste, só para monitorar. Nenhum callback (`train.py:170-174`, `model_replicated.py:263-269`).

Diferenças de código: `DIFF_original.md`.

## 5. Comparações

- inflação(rótulo) = leakage − strict, em `original` e em `corrigido`;
- a variação `original` → `corrigido` é inteiramente efeito do conjunto (D16-5). Não há decomposição.
- Relatório do strict: também o recall da classe verdadeira por registro de teste (`recall_por_registro_teste` no
  `resultado.json`), principalmente o da classe 0 em cu05 e cu06.

### Limitação principal

**No strict corrigido, 72 das 74 janelas de treino da classe 0 vêm de um único paciente (cu01).** As outras 2 são do
cu02, que não tem `[ ]` e só contribui com `(VT`. No teste a classe 0 tem 42 janelas (cu05 17, cu06 25). Esse
resultado mede a generalização a partir de um paciente de FV, não o baseline do artigo em condições normais. Ele é
reportado como está (D16-3: mesmos registros).

## 6. Critério de reprodução do controle (`--rotulo original`)

Valores históricos, com 2 casas, como impressos pelo `classification_report`:
- strict: acurácia 0,92 e recall VT/VF 0,70 (`ml/vf/baseline/results/metrics_report_paper.txt`);
- leakage: acurácia 1,00 e recall VT/VF 0,98 (`ml/vf/baseline_leakage/results/metrics_report_leakage.txt`).

Para cada modo e cada uma das duas métricas, com as 5 sementes:
- **reproduz** se h ∈ [mín − 0,005; máx + 0,005] **ou** se |média − h| ≤ 2σ, com σ o desvio amostral (ddof = 1);
- a tolerância de 0,005 é o arredondamento de 2 casas do valor histórico.

O controle reproduz se as 4 verificações (2 modos × 2 métricas) passarem. Se alguma falhar, as rodadas com rótulo
corrigido **não** são executadas: o resultado é reportado ao autor.

## 7. Saídas

- `results/contagens/`: janelas por rótulo e modo (CSV) e `resumo.txt` (etapa 2);
- `results/train/<rótulo>/s<semente>/` e `results/model_replicated_leakage/<rótulo>/s<semente>/`:
  relatório, matriz, `.h5` (ignorado pelo git) e `resultado.json`;
- `logs/` (ignorado pelo git);
- os scripts recusam sobrescrever;
- sha256 dos dados brutos: `doc/ml_spec/evidencias/baseline_rotulos_dados_sha256.txt`.

## 8. Resultado da etapa 2 (contagem, sem treino)

`results/contagens/resumo.txt` (`RESULTADO: OK`). O modo `original` reproduz o suporte histórico (strict
202/1040/520, leakage 101/520/208). Corrigido: strict treino 74/1557/520 e teste 42/888/520; leakage treino
101/1955/832 e teste 25/490/208.

## 9. Registro de mudanças

- 2026-11-22: §2 D16-5 a D16-8, §4 (sem `original_filtrado`), §5 e limitação principal, acrescentados antes do commit de desenho congelado e de qualquer treino.
