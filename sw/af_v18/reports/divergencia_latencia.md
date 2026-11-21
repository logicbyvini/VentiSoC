# Divergência aberta D6: latência por janela (242 419 ciclos, +1,04 % sobre a SPEC)

**Status:** ABERTA. É só reportada; nada foi ajustado, e o núcleo continua idêntico ao tape-out (regra 5).
**Impacto funcional:** nenhum. Os resultados são bit-exatos: 57/57 UVM, 48/48 e 32/32 janelas em todos os checkpoints. O impacto é só de timing.

## Números

| Grandeza | Ciclos por janela | Fonte |
|---|---|---|
| Orçamento da SPEC (Table "Cycle Budget", host back-to-back) | 239 925 | SPEC §6.5, `sched_model.py` |
| GLS pós-layout (SPEC §11.3, "first byte to valid_out") | 240 922 (+997) | SPEC §11.3 |
| FPGA, medido pelo wrapper (`m_axis.tdata[31:8]`) | **242 419 (+2 494, +1,04 %)** | TB AXIS, co-sim do SoC |

## Decomposição medida: núcleo × wrapper

Medida com contadores só de simulação nos pinos do núcleo (`sim/tb_afib_axis.sv`, bloco "Latency decomposition"), em VCS e na janela 0 v18. O resultado foi o mesmo em todas as janelas.

```
LATENCY span 242419 = core 240920 + host 1499 (idle 2999, wakes 1500)
```

| Parcela | Ciclos | Origem |
|---|---|---|
| Intrínseco ao núcleo | **240 920 = 239 925 + 995** | RTL do núcleo (ver abaixo) |
| Espera do núcleo pelo host | **1 499** | Wrapper: o núcleo fica 1 ciclo a mais em IDLE por amostra (1500 amostras − 1) |
| Total | 242 419 | |

- **Parcela do wrapper (+1 499):** o wrapper observa `busy = 0` numa borda e apresenta o bit 7 na seguinte. O host ideal da SPEC §3.1 lança na borda de descida e não perde esse ciclo. É consequência da divergência D3 (host síncrono na borda de subida, aprovada). Dá para reduzir a 0 com um caminho combinacional `busy → valid_in` no wrapper, sem tocar o núcleo, se você quiser.
- **Parcela do núcleo (+995):** os bursts de `busy` por amostra batem **exatamente** com o modelo (7 / 31 / 199 / 855 ciclos; histograma medido 10 / 4264 / 1424 / 693 ocorrências em 5 janelas). Toda a diferença está no **fim da janela**: o burst final medido tem 2 575 ciclos, contra 31 + 1 549 = 1 580 do modelo. A diferença é 995.

## Causa da parcela do núcleo (verificada no RTL)

`rtl/afib/afib_pkg.sv`:
```
localparam int unsigned FLUSH_CYCLES = PAD;      // = 2, para as 3 camadas
```
O FSM (`fsm.sv`, estado `FLUSH`) empurra `FLUSH_CYCLES` colunas zero em **cada** camada, ou seja, flush **2/2/2**. A SPEC §6.4 ("Minimal flush 2/0/1") e o F9 especificam **2/0/1**. Os pushes extras custam:

| Extra | Ciclos |
|---|---|
| 3 estados FLUSH a mais (6 em vez de 3) | 3 |
| Conv2, posições 498 e 499 (a SPEC diz "not computed") | 2 × 168 = 336 |
| Conv3, posição 165 (a SPEC diz "not computed") | 656 |
| **Total** | **995** |

Essas posições caem nas fases 0/1 do pooling, então nunca completam um grupo `MaxPool(3,3)`. Por isso não alteram Pool2, Pool3, GAP, logit nem decisão, e os vetores continuam bit-exatos. A SVA F17 do RTL usa o limite `MAX_EOW_CYC`, que já inclui flush 2/2/2, e por isso não acusa a diferença contra os 1 549 ciclos da SPEC.

## Relação com a nota do GLS na SPEC

A SPEC §11.3 atribui os +997 ciclos do GLS ao *busy polling* do host de teste. A medida acima indica outra causa: **995 dos 997 ciclos são do próprio núcleo** (flush 2/2/2). Os 2 restantes são compatíveis com a convenção de contagem do GLS ("first byte to valid_out" contra "IDLE de captura até TX_OUT inclusive"). Ou seja, o polling do host de GLS praticamente não adicionou ciclos.

## O que decidir (fora do escopo deste pacote)

1. **Corrigir a SPEC** (Table "Cycle Budget": 240 920; end-of-window 2 544; F9 = flush 2/2/2; nota do GLS em §11.3), **ou**
2. **Corrigir o RTL** para o flush mínimo 2/0/1, o que exige nova regressão e novo fluxo de backend.

Em nenhum caso o protótipo FPGA é afetado na função. A latência por janela a 50 MHz é 4,85 ms, contra 25 s de aquisição.
