# Apresentação VentiSoC: divergências corrigidas e roteiro de 12 min

Arquivos desta pasta:
- `apresentacao.md`: o deck Marp, com notas do apresentador em cada slide;
- `ventisoc.css`: o tema (`/* @theme ventisoc */`), em roxo azulado `#4b3fd8` e roxo forte `#6a12a8`.

O tema é registrado em `.vscode/settings.json`, na raiz do repositório:
- `markdown.marp.themes` aponta para o CSS;
- `markdown.marp.html: "all"` libera os `<div>` dos cartões.

Para exportar, abra a paleta de comandos e escolha "Marp: Export slide deck…" (PDF ou PPTX).

## 1. Divergências entre o PDF antigo e o projeto

O PDF `VentiSoC — Detecção de arritmias em silício-1.pdf` descreve o **v17b**. O projeto hoje é o **v18** (hash `4EBF3FF6`, spec rev. 1.6).

| Slide antigo | O que o PDF dizia | O que o projeto sustenta | Fonte |
| :--- | :--- | :--- | :--- |
| 3 | 100 % → 92 %, recall VT/VF 0,70 | Esses números usavam rótulos defeituosos: o registro CUDB inteiro era marcado como FV. Revalidado com rótulos corrigidos e 5 sementes, dá 99,3 % → 90,6 % | `ml/vf/baseline_rotulos/results/avaliacao_corrigido.txt` |
| 4 | Fluxo termina no RTL; "depois: back-end e possível tape-out" | O back-end v18 e o protótipo em FPGA já foram feitos | README, `hw/af/backend_v18`, `sw/af_v18_stream` |
| 5 | FV como "1ª iteração" com resultados de hardware; "UVM: 20 runs sem erros" | O hardware da FV foi feito para um modelo treinado com rótulos inválidos e selecionado no teste, então é histórico. O modelo novo (`target_hw_v2`, 1 875 parâmetros) tem só teste FP32. Os "20 runs" existem (`hw/vf/frontend/logs/run_1..20.log`, todos com UVM_ERROR 0), mas são do RTL legado; o deck não cita esse número | `ml/vf/target_hw_v2/PROTOCOLO.md`, `divergencias_tcc.md` |
| 5 e 8 | Alvo "TSMC 65 nm LP" sem ressalva | O alvo é esse, mas o back-end foi fechado em **Nangate45**, como substituto | `af_spec` §11 |
| 6 e 8 | 215 296 MACs por janela | **216 256**, com flush 2/2/2. O 215 296 é o agendamento 2/0/1, que ficou como otimização futura | `af_spec` rev. 1.6, tabela Workload |
| 6 | Host "hoje em Python; firmware planejado" | Continua verdadeiro. O NEORV32 roda na FPGA, mas sem DSP | README |
| 7 | Figura da `af_spec` Rev. 1.2 | Rev. **1.6** | `af_spec.tex` |
| 8 | ~956 flip-flops (estimativa) | Estimativa da spec ≈957. O layout final tem **942 flip-flops + 57 clock gates** (999 células sequenciais) | `hw/af/backend_v18/reports/finish/qor.full.rpt:71-74`, `syn/clock_gating.rpt:12` |
| 8 | Latência de 1 549 ciclos (154,9 µs) no fim da janela | **2 544 ciclos (254,4 µs)**. O 1 549 é do agendamento 2/0/1, que não foi implementado | `af_spec` tabela Cycle Budget |
| 9 | "17 versões", modelo final v17 com G-Mean 88,4; RCAs como causas | O final é o **v18**, com G-Mean 89,07 (FP32). O 88,4 é do **v17b**: o v17 do back-end antigo (`772D2AC1`) tinha 69,4 %. O cap. 5 diz que não dá para atribuir causa a cada versão | `doc/ml_spec/dados/af_iteracoes.csv`, cap. 5 |
| 10 | Se 95,8 / Sp 82,9 / AUC 97,1 / G-Mean 89,1; concordância 98,96 % | v18 INT8: **Se 93,08 / Sp 85,10 / AUC 95,66 / G-Mean 89,00**; concordância **99,53 %** | `doc/ml_spec/evidencias/export_v18.log` |
| 10 | "Pacientes nunca vistos" sem ressalva | O teste foi consultado nas iterações e na escolha do v18, então os números são otimistas. O teste externo está pendente | README, cap. 5 |
| 11 | Shifts 8/7/8; gráfico do v17 | Shifts **7/7/6**; gráfico do v18 | `staging/v18/afib_params.svh` |
| 12 | "Modelo em C via DPI-C checado em 10 pontos" | Os CP0–CP9 são comparados com o modelo bit-true (77 janelas clínicas). O modelo C (M2) só é conferido por hash. Faltava citar a cobertura: **95,25 % bruta**, sem o número com waiver (W1/W2 foram refutados no v18) | README, `06_fa_int8.tex` §6.5 |
| 13 | Back-end sem números | Área 8 580,91 µm², Formality 945/945, GLS 48/48, **4,61 µJ**; corner único `typ`, hold sem folga | `hw/af/backend_v18/README_v18.md` |
| 15 | "STA de signoff sem violações"; "simulação pós-layout 48/48"; "validação HW/SW em FPGA" como trabalho futuro | A STA vale para o corner `typ` só. O GLS compara só `pred_out`. A FPGA **foi feita**: 6 638/6 638 janelas bit-exatas na Basys 3 em 28/11 | `sw/af_v18_stream/results` |
| 14 | Slide "O que é raro aqui" | Foi absorvido pelos slides 3, 4 e 15 para caber em 12 min | — |

Pontos que não consegui conferir no repositório e mantive como estavam: os 52,5 milhões de casos (Li et al., 2025) e os seus contatos.

## 2. Orçamento de tempo (meta 10:50, folga de ~1 min)

| # | Slide | Tempo | Acumulado |
| ---: | :--- | ---: | ---: |
| 1 | Abertura | 0:15 | 0:15 |
| 2 | O problema | 0:45 | 1:00 |
| 3 | Primeira lição (vazamento) | 0:50 | 1:50 |
| 4 | Método | 0:50 | 2:40 |
| 5 | FV × FA | 0:45 | 3:25 |
| 6 | Particionamento HW/SW | 0:45 | 4:10 |
| 7 | Microarquitetura e custo | 0:55 | 5:05 |
| 8 | Treino: 18 versões | 0:45 | 5:50 |
| 9 | **Resultado INT8** | 1:00 | 6:50 |
| 10 | Treino ciente do HW | 0:40 | 7:30 |
| 11 | Verificação | 0:50 | 8:20 |
| 12 | Back-end | 0:50 | 9:10 |
| 13 | Protótipo FPGA | 0:50 | 10:00 |
| 14 | Entregas | 0:40 | 10:40 |
| 15 | Obrigado | 0:10 | 10:50 |

Pontos de controle durante a fala. Se estiver atrasado, encurte o slide indicado:

| Ao chegar em | Deveria estar em | Se estiver atrasado |
| :--- | :--- | :--- |
| Slide 5 | ~2:40 | Fale do slide 5 em 30 s e diga só "a FA virou chip" |
| Slide 9 | ~5:50 | Fale do slide 10 em 20 s, só o "limiar vira bias" |
| Slide 12 | ~8:20 | Diga só os 4,61 µJ e a linha da Formality |

Como ensaiar:
1. Primeiro ensaio com cronômetro e as notas abertas (Presenter View do PDF/PPTX exportado). Anote o tempo de cada slide.
2. Corte frases, não slides. Cada slide tem uma frase-título: se ela foi dita, o slide cumpriu o papel.
3. Do terceiro ensaio em diante, sem notas. A meta é ficar entre 10:30 e 11:15.
4. Deixe prontas as respostas que estão nas notas: 215 296 × 216 256, 100 % × 99,3 %, por que 50 MHz na FPGA e por que só o corner `typ`.
