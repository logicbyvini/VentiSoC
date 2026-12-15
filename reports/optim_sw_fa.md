# optim_sw da FA. Quanto a restrição de hardware do v18 custa em desempenho (FP32)

**Estado em 2026-12-15, 00:06 UTC. RELATÓRIO COMPLETO.** As 9 execuções terminaram (3 variantes × 3 sementes). Nenhuma falhou ou ficou incompleta.

Branch `exp/optim-sw-fa`, sem merge. O texto do TCC e o checkpoint do v18 não foram alterados.

## Avisos obrigatórios

- **O teste da FA já foi consultado no desenvolvimento do v18** (`doc/ml_spec/capitulos/05_fa_iteracoes.tex:9` e `:26`). Por isso as métricas de teste abaixo servem só para comparar as variantes entre si no mesmo conjunto. Elas não estimam o desempenho em pacientes novos.
- **A validação tem só 3 pacientes** (04015, 04043, 04126), e o **04043 concentra 81,54 % das janelas de FA da validação** (243 de 298, `ml/af/target_hw/train_v18.log`). A época escolhida e o limiar τ dependem quase só desse paciente.
- Nenhuma execução falhou ou ficou incompleta. Se alguma tivesse falhado, apareceria sem números.

## O que foi feito

Três larguras de rede foram treinadas, cada uma com as sementes 42, 7 e 1, no protocolo do v18.

| Nome | Canais | Observação |
|---|---|---|
| `target_hw` (controle) | 4/8/16 | o v18, retreinado |
| `optim_sw_x2` | 8/16/32 | largura anterior à v03 |
| `optim_sw_x4` | 16/32/64 | sem restrição de hardware |

O que ficou igual ao v18
- O código de treino. `ml/af/optim_sw/src/run_optim_sw.py` importa todas as funções de `ml/af/target_hw/src/train.py`, que não foi alterado. Isso inclui as classes `Config` e `Protocol`, a perda, o SAM, o AdamW, a EMA, o cronograma, as 65 épocas, a paciência de 20 e a calibração de τ. O `main()` é uma cópia do `train.main()` com quatro diferenças marcadas `[optim_sw]` no arquivo. São elas a semente, a largura, a pasta de saída e uma avaliação única de teste no fim.
- Os dados. A divisão por paciente é a mesma (15/3/5), assim como a cadeia de sinal de `dsp_pipeline.py`, o ECG2 do treino, a amostragem por paciente e o augmentation. As janelas conferem com o v18 (14 730, 2 698 e 6 638). A AFDB foi baixada do espelho oficial da PhysioNet na AWS (`physionet-open`) e os 69 arquivos conferem com o `SHA256SUMS.txt` da PhysioNet.
- A seleção. A época é escolhida pelo escore S na validação e τ é calibrado na validação com `find_optimal_threshold_on_val`. O teste roda uma vez por modelo final, depois disso, e não orienta nenhuma escolha.
- O modelo. Só a largura muda (`AFib_ASIC(channels=...)`, commit `fa49131`). Com o padrão 4/8/16, a inicialização é bit a bit igual à da `main` nas três sementes e o checkpoint do v18 produz os mesmos logits.

MACs por janela contam Conv1d e Linear com os tensores completos do PyTorch. É a mesma convenção dos 216 256 de `af_spec.tex` rev. 1.4.

Ambiente usado. CPU com 4 threads, sem GPU, PyTorch 2.12.1, NumPy 2.5.4, SciPy 1.18.1, wfdb 4.3.1, scikit-learn 1.9.0 e Python 3.13. O v18 original foi treinado em CPU com Python 3.12 e as mesmas versões das bibliotecas.

## Resultados

Métricas de teste no limiar τ calibrado na validação, em %. S é o escore de validação na época escolhida. O desvio padrão é amostral (ddof = 1, n = 3).

| Variante | Canais | Semente | Parâmetros | MACs/janela | Época escolhida | S val | Se teste | Sp teste | G-Mean teste | AUC teste |
|---|---|---|---|---|---|---|---|---|---|---|
| `target_hw` | 4/8/16 | 42 | 921 | 216256 | 62 de 65 | 90,37 | 93,12 | 85,10 | 89,02 | 95,62 |
| `target_hw` | 4/8/16 | 7 | 921 | 216256 | 51 de 65 | 96,14 | 96,54 | 77,33 | 86,40 | 93,88 |
| `target_hw` | 4/8/16 | 1 | 921 | 216256 | 64 de 65 | 88,52 | 96,73 | 80,30 | 88,13 | 93,74 |
| **`target_hw` média ± dp** | 4/8/16 | 3 | | | | 91,67 ± 3,98 | 95,46 ± 2,03 | 80,91 ± 3,92 | 87,85 ± 1,33 | 94,41 ± 1,05 |
| `optim_sw_x2` | 8/16/32 | 42 | 3441 | 804992 | 59 de 65 | 89,00 | 96,69 | 85,80 | 91,08 | 97,42 |
| `optim_sw_x2` | 8/16/32 | 7 | 3441 | 804992 | 24 de 44 | 93,65 | 96,05 | 78,86 | 87,03 | 94,51 |
| `optim_sw_x2` | 8/16/32 | 1 | 3441 | 804992 | 58 de 65 | 96,08 | 97,03 | 77,38 | 86,65 | 94,35 |
| **`optim_sw_x2` média ± dp** | 8/16/32 | 3 | | | | 92,91 ± 3,60 | 96,59 ± 0,50 | 80,68 ± 4,49 | 88,26 ± 2,46 | 95,43 ± 1,73 |
| `optim_sw_x4` | 16/32/64 | 42 | 13281 | 3099904 | 34 de 54 | 96,07 | 96,35 | 79,97 | 87,78 | 96,73 |
| `optim_sw_x4` | 16/32/64 | 7 | 13281 | 3099904 | 60 de 65 | 94,31 | 95,94 | 80,12 | 87,67 | 95,01 |
| `optim_sw_x4` | 16/32/64 | 1 | 13281 | 3099904 | 38 de 58 | 95,95 | 96,46 | 78,36 | 86,94 | 95,30 |
| **`optim_sw_x4` média ± dp** | 16/32/64 | 3 | | | | 95,44 ± 0,98 | 96,25 ± 0,28 | 79,48 ± 0,98 | 87,47 ± 0,46 | 95,68 ± 0,92 |

| Comparação | Δ G-Mean teste (média) | dp controle | dp variante | Δ por semente (42 / 7 / 1) |
|---|---|---|---|---|
| `optim_sw_x2` − controle | 0,41 | 1,33 | 2,46 | 2,07 / 0,63 / -1,48 |
| `optim_sw_x4` − controle | -0,38 | 1,33 | 0,46 | -1,24 / 1,27 / -1,19 |

Validação no paciente 04043, no limiar τ calibrado de cada modelo

| Variante | Semente | τ | Sp 04043 | Se 04043 |
|---|---|---|---|---|
| `target_hw` | 42 | 0,15 | 66,00 | 97,94 |
| `target_hw` | 7 | -0,04 | 98,88 | 97,94 |
| `target_hw` | 1 | -0,13 | 77,00 | 93,00 |
| `optim_sw_x2` | 42 | 0,14 | 47,50 | 97,94 |
| `optim_sw_x2` | 7 | 0,15 | 87,75 | 97,53 |
| `optim_sw_x2` | 1 | 0,07 | 98,50 | 97,94 |
| `optim_sw_x4` | 42 | 0,05 | 99,12 | 97,53 |
| `optim_sw_x4` | 7 | 0,07 | 89,12 | 97,12 |
| `optim_sw_x4` | 1 | -0,06 | 98,88 | 97,12 |

## Leitura

**Controle contra `optim_sw_x2` (resultado completo, 3 sementes).** A rede com o dobro de canais tem 3,7 vezes mais parâmetros e MACs. Em média, ela ficou só 0,41 ponto acima do controle em G-Mean de teste. Essa diferença é menor que o desvio padrão entre sementes do próprio controle (1,33) e da x2 (2,46). Semente a semente, a diferença mudou de sinal, com +2,07 na 42, +0,63 na 7 e −1,48 na 1. Em linguagem simples, a diferença entre as duas larguras é menor que a variação que aparece só de trocar a semente. Com 3 sementes, estes dados não mostram que a restrição de largura do v18 custe desempenho. Também não provam que o custo seja zero, porque 3 sementes não bastam para detectar diferenças de 1 ou 2 pontos.

**Controle contra `optim_sw_x4` (resultado completo, 3 sementes).** A rede sem restrição de hardware tem 14,4 vezes mais parâmetros e 14,3 vezes mais MACs que o v18. Em média, ela ficou 0,38 ponto **abaixo** do controle em G-Mean de teste (87,47 contra 87,85). Essa diferença também é menor que o desvio padrão entre sementes do controle (1,33). Semente a semente, ela mudou de sinal (−1,24, +1,27 e −1,19). A x4 variou menos entre sementes (dp 0,46) e teve AUC de teste um pouco maior (95,68 contra 94,41), mas o G-Mean no limiar calibrado não melhorou.

**Conclusão em linguagem simples.** Dobrar ou quadruplicar o número de canais da rede não melhorou o G-Mean de teste de forma distinguível do ruído de semente. As diferenças médias (+0,41 na x2 e −0,38 na x4) são menores que a variação causada só pela troca de semente. Nestes dados, a restrição de hardware do v18 não tem custo de desempenho mensurável em FP32. A ressalva é que 3 sementes por variante só detectam diferenças grandes, de vários pontos. Uma diferença real de 1 ponto ou menos poderia passar despercebida.

**O que mais pesa é a validação, não a largura.** Em todas as larguras, o S de validação variou entre 88,5 e 96,1 só com a troca de semente, e ele não acompanha o G-Mean de teste. O controle com semente 7 teve o maior S do controle (96,14) e o menor G-Mean de teste (86,40). A especificidade no 04043 no limiar calibrado foi de 47,50 a 99,12 entre as execuções. Isso é coerente com uma validação dominada por um único paciente.

## Reprodutibilidade do v18

O controle com semente 42 repete o protocolo do v18. Ele não reproduziu o checkpoint bit a bit (SHA-256 `b7f96d0d…` contra `3e9f58c3…` do v18), mas chegou perto. A época foi 62 contra 61, o S foi 90,37 contra 90,32 e τ foi +0,1495 nos dois. No teste deu Se 93,12 contra 93,16, Sp 85,10 contra 85,17, G-Mean 89,02 contra 89,07 e AUC 95,62 contra 95,64. A causa provável é a diferença de threads ou de ambiente, mas isso não foi testado. O treino não usa `torch.use_deterministic_algorithms`.

## Arquivos

- Executor `ml/af/optim_sw/src/run_optim_sw.py`, tabelas `ml/af/optim_sw/src/make_tables.py`.
- Cada execução fica em `ml/af/optim_sw/runs/<variante>_s<semente>/`, com `result.json`, `training_history.json` (inclui o tempo de cada época), `train.log` e o checkpoint `afib_model.pth`. Cada uma tem seu próprio commit nesta branch.
