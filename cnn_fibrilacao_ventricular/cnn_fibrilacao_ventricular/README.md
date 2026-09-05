# CNN Fibrilacao Ventricular

Pasta simples para trabalhar com os arquivos relacionados a ECG, fibrilacao
ventricular e CNN.

## Estrutura

- `codigo/`: scripts Python encontrados sobre sinais ECG.
- `dados/`: arquivos de dados encontrados, por exemplo `mit_ecg_data.h`.
- `modelos/`: modelos treinados ou historicos, caso sejam adicionados depois.
- `referencias/`: artigos, figuras, diagramas e PDFs.
- `brutos/`: copias dos arquivos originais encontrados em Downloads.
- `extraidos/`: conteudo extraido do ZIP original.
- `resultados/`: espaco para graficos e saidas geradas depois.

## Observacao

Nao encontrei em Downloads nenhum arquivo de modelo treinado para fibrilacao
ventricular, como `.h5`, `.keras` ou `.history`, nem script com TensorFlow,
Keras ou PyTorch para essa CNN.

O material encontrado parece ser composto por:

- scripts de ECG: `sinais_ecg.py` e `gerar_ecg_real.py`;
- dados em C/header: `mit_ecg_data.h`;
- PDFs e figuras de referencia;
- relatorio/projeto em LaTeX extraido do ZIP.

## Como acessar pelo Terminal

```bash
cd /Users/macbookpro/Documents/Codex/cnn_fibrilacao_ventricular
```

Para listar os scripts:

```bash
ls codigo
```

Para listar os dados:

```bash
ls dados
```

## Treinar a CNN e gerar metricas

O codigo original enviado foi salvo em:

```bash
codigo/cnn_fv_forward_pass_original.py
```

Ele define a CNN e faz um teste de passagem pela rede, mas nao treina.
Para treinar e gerar metricas, use:

```bash
conda activate cnn-digits
cd /Users/macbookpro/Documents/Codex/cnn_fibrilacao_ventricular
python codigo/treinar_cnn_fv.py --epochs 25 --batch-size 32
```

Versao recomendada apos os ajustes contra overfitting:

```bash
python codigo/treinar_cnn_fv.py --epochs 40 --batch-size 32 --lr 0.0003 --patience 8
```

Os graficos antigos mostravam overfitting: a acuracia de treino subia para
quase 100%, enquanto a validacao ficava perto de 60-65% e a loss de validacao
aumentava. O script atual reduz esse problema com:

- mais registros de treino e teste;
- treino/teste separados por registro;
- BatchNorm;
- dropout;
- weight decay;
- aumentos artificiais pequenos no sinal ECG;
- amostragem balanceada por classe;
- reducao automatica da taxa de aprendizado;
- early stopping pela loss de validacao.

Arquivos gerados:

- `modelos/cnn_fv_pytorch.pt`: pesos treinados da CNN.
- `resultados/metricas_desempenho.csv`: acuracia, precisao, sensibilidade,
  especificidade, F1-score e matriz TP/TN/FP/FN.
- `resultados/acuracia_treinamento_validacao.png`: grafico de acuracia.
- `resultados/loss_treinamento_validacao.png`: grafico de loss.

Observacao: o script baixa dados do PhysioNet usando `wfdb`, entao precisa de
internet na primeira execucao.
