# Sumário revisado — Especificação dos modelos de ML (doc/ml_spec)

## Convenções para integração ao TCC
- Classe `fcte`, preâmbulo, macros e bibliografia `unsrt` iguais aos do TCC.
- Cada capítulo fica em `capitulos/NN_nome.tex` e começa com `\chapter`.
- Rótulos com prefixo `ml:` (ex.: `\label{ml:tab:fa_v18_teste}`), para não colidir com os do TCC.
- Figuras com prefixo `ml_` em `figuras/`; no TCC, basta copiá-las para `TCC_DIR/figuras/`, já que o `\graphicspath{{figuras/}}` é o mesmo.
- Citações por chave BibTeX. `phukan2025noise` é a mesma chave do TCC, com metadados corrigidos; `phukan2023afibri` é nova.
- Terminologia do TCC: FA/FV, sensibilidade (*recall*), especificidade, acurácia, F1, ECG. G-Mean, AUC e acurácia balanceada são definidos no capítulo de protocolo, porque o TCC ainda não os define.
- Variantes não implementadas recebem uma seção com estrutura, o que deverá ser documentado e o status **pendente**, sem texto sobre resultados.

## Capítulos (ordem de escrita: FA → matriz/pendências → FV)

**1. Protocolo experimental e taxonomia de variantes** (`01_protocolo.tex`)
- 1.1 Variantes: baseline, baseline_leakage, optim_sw, target_hw (tabela de status por caso)
- 1.2 Divisão por paciente, validação × teste, vazamento: definições
- 1.3 Métricas e suas definições (Se, Sp, G-Mean, AUC, acurácia balanceada, macro-F1; qual limiar cada uma usa)
- 1.4 Rastreabilidade e convenções (como ler as tabelas "origem")

**2. FA — artigo de referência e variantes não implementadas** (`02_fa_referencia.tex`)
- 2.1 AFibri-Net (Phukan et al., 2023): bases, protocolo, métricas relatadas, com página/seção
- 2.2 baseline (FA): **pendente** — o que deverá ser documentado
- 2.3 optim_sw (FA): **pendente**

**3. FA — target_hw: especificação dos scripts** (`03_fa_scripts.tex`)
- 3.1 Arquivos de `src/`: propósito, entradas/saídas, argumentos e padrões, dependências
- 3.2 Diagrama do fluxo de dados (`dsp_pipeline` → `train` → `export_weights`/`afib_golden` → `.svh`/`.h`/`tb_vectors`)
- 3.3 Sequência de comandos para reproduzir e hashes de checkpoints e artefatos (v17b, v18b, v18; `staging/v18`)

**4. FA — target_hw: dados, sinal, modelo e treino** (`04_fa_modelo.tex`)
- 4.1 AFDB: registros, rotulagem por anotação de ritmo, pureza de janela, limites por paciente
- 4.2 Divisão 15/3/5 e seleção (escore de validação, calibração de τ)
- 4.3 Processamento de sinais (cada etapa com parâmetros; impacto medido só onde houver comparação)
- 4.4 Arquitetura (921 parâmetros, 215 296 MAC), perda, otimizador, augmentation

**5. FA — processo iterativo v1 → v18 e escolha do modelo** (`05_fa_iteracoes.tex`)
- 5.1 v1–v04 (documentados por RCA)
- 5.2 v05–v16 (só tag + métricas de teste; sem atribuição causal)
- 5.3 v17b → v18/v18b: 04043, atalho de frequência cardíaca, curvas comparáveis
- 5.4 Escolha do v18: critério = correção da divergência entre curvas de treino e validação (apontada pelo orientador no v17/v17b), decisão com o teste já consultado; regra multi-semente só como registro histórico
- 5.5 Resultados: v17b × v18b × v18, validação × teste, por paciente

**6. FA — quantização INT8 e equivalência bit-exata** (`06_fa_int8.tex`)
- 6.1 Esquema (fold BN, INT8 simétrico, acumulador de 21 bits, shifts, GAP ≫ 6, τ no bias); tabela spec × código
- 6.2 Ausência de overflow: prova da spec, pior caso e observado do v18 em bits; pior caso da FC só analítico
- 6.3 Modelos de referência (FP32 → bit-true PyTorch → NumPy → C M2 → RTL), vetores CP0–CP9, hash 4EBF3FF6
- 6.4 Métricas INT8 e concordância FP32×INT8: v18 (`evidencias/export_v18.log`), v17b e v17/back-end (reexports) — **escrito em 2026-11-21**
- 6.5 Equivalência com o RTL (`hw/af_soc_v18`): 57/57, 48/48 e 32/32 (77 janelas distintas); "bit-exato" = posições consumidas; 1536 saídas extras do flush 2/2/2 (D5); 78/78 da spec com parâmetros aleatórios
- 6.6 Comparação com o artigo: tabela "artigo relata × obtido" com INT8 e tamanho; LTAF pendente
- 6.7 Estado dos artefatos (hash por artefato; nenhum de tape-out em v18) e limitações

**7. Matriz comparativa geral e pendências** (`07_matriz.tex`)
- 7.1 Variantes × casos × métricas, em três tabelas: qualidade (nota: teste consultado, métricas otimistas), custo (back-end em linha própria, "v17 (descartado) — fluxo demonstrado") e equivalência com o RTL; 7.1.4 histórico v17/v17b, curto, com remissão ao Cap. 6
- 7.2 Trabalhos pendentes, 21 itens com prioridade (bloqueia o TCC / desejável antes da defesa / trabalho futuro), em duas tabelas (FA; FV e transversais). Escopo do TCC2: FA e FV; optim_sw é trabalho futuro. Ordem de execução: FA 1→2→3→4; FV 16→15→14→18→17a; por último 5 (teste externo)
- 7.3 Limites de leitura da matriz

**8. FV — artigo de referência e auditoria (vazamento + rótulo)** (`08_fv_auditoria.tex`)
- 8.1 Phukan et al. (2025): protocolo e métricas relatadas; onde a divisão por segmento ocorre (Seç. III-A, p. 5)
- 8.2 Vazamento: baseline_leakage × baseline (o que muda no código)
- 8.3 Erro de rótulo: CUDB rotulado por registro; frações medidas (VF_HW 0 %, VF_BASE 21–29 %, resultado do TCC 26,4 %)
- 8.4 Figura de conferência visual (de `ml/vf/target_hw_v2/results/audit/`, quando existir)

**9. FV — baseline e baseline_leakage** (`09_fv_baselines.tex`)
- 9.1 Especificação dos scripts, comandos, hashes
- 9.2 Dados, sinal, modelo (parâmetros/MACs calculados por script próprio)
- 9.3 Resultados *como relatados*, com a ressalva de rótulo inválido; comparação com o artigo
- 9.4 optim_sw (FV): **pendente**

**10. FV — target_hw (histórico) e target_hw_v2** (`10_fv_target_hw.tex`)
- 10.1 target_hw: scripts, poda, hls4ml, relatório csynth; problemas (rótulo, seleção no teste, 1250×1000, procedência)
- 10.2 target_hw_v2: protocolo pré-registrado e resultados — **só quando houver resultados de teste gravados**

**11. Limitações e ameaças à validade** (`11_limitacoes.tex`)

Apêndices: `rastreabilidade.md`, `lacunas.md` e `divergencias_tcc.md` ficam como documentos de trabalho, fora do PDF.
