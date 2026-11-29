---
marp: true
theme: ventisoc
paginate: true
size: 16:9
lang: pt-BR
title: VentiSoC — Detecção de arritmias em silício
footer: VentiSoC · Vinícius Eduardo Lopes da Silva
---

<!-- _class: capa -->
<!-- _paginate: false -->
<!-- _footer: '' -->

<div class="capa-grid">
<div>

<p class="marca"><span class="marca-q"></span>VentiSoC</p>

<p class="capa-kicker">Residência em CI Digital · TCC</p>

<h1 class="capa-titulo">Detecção de fibrilação<br>atrial e ventricular<br><span class="grad">em silício</span></h1>

<p class="capa-sub">Uma CNN de 921 parâmetros levada do ECG ao GDSII, verificada bit a bit e validada numa FPGA.</p>

<div class="provas">
<div><b>57/57</b><span>UVM PASS</span></div>
<div><b>4,61 µJ</b><span>por inferência</span></div>
<div><b>6 638/6 638</b><span>janelas na FPGA</span></div>
</div>

</div>
<div class="capa-direita">

<svg class="capa-arte" viewBox="0 0 520 340" xmlns="http://www.w3.org/2000/svg" role="img" aria-label="ECG entrando num chip de 8 pinos e saindo como decisão digital">
<defs>
<linearGradient id="g" x1="0" x2="1" y1="0" y2="0"><stop offset="0" stop-color="#6a12a8"/><stop offset="1" stop-color="#4b3fd8"/></linearGradient>
<pattern id="dots" width="20" height="20" patternUnits="userSpaceOnUse"><circle cx="2" cy="2" r="1.4" fill="#dcd8f4"/></pattern>
</defs>
<rect x="0" y="0" width="520" height="340" fill="url(#dots)"/>
<path d="M6 165 H40 Q46 154 52 165 H62 L67 172 L74 104 L81 190 L86 165 H104 Q116 146 128 165 H182" fill="none" stroke="url(#g)" stroke-width="3.2" stroke-linecap="round" stroke-linejoin="round"/>
<g fill="#1d1838"><rect x="184" y="121" width="18" height="8" rx="2"/><rect x="184" y="161" width="18" height="8" rx="2"/><rect x="184" y="201" width="18" height="8" rx="2"/><rect x="184" y="241" width="18" height="8" rx="2"/>
<rect x="352" y="121" width="18" height="8" rx="2"/><rect x="352" y="161" width="18" height="8" rx="2"/><rect x="352" y="201" width="18" height="8" rx="2"/><rect x="352" y="241" width="18" height="8" rx="2"/></g>
<rect x="202" y="100" width="150" height="170" rx="12" fill="#ffffff" stroke="url(#g)" stroke-width="3"/>
<circle cx="220" cy="118" r="4" fill="#dcd8f4"/>
<text x="277" y="178" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="17" font-weight="700" fill="#1d1838">AFib CNN</text>
<text x="277" y="202" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="13" fill="#6e6a92">921 params · INT8</text>
<path d="M370 205 H398 V175 H440 V205 H458 V175 H514" fill="none" stroke="#6a12a8" stroke-width="3.2" stroke-linejoin="round" stroke-linecap="round"/>
<text x="6" y="215" font-family="JetBrains Mono, monospace" font-size="13" fill="#6e6a92">ECG · 60 Hz</text>
<text x="514" y="232" text-anchor="end" font-family="JetBrains Mono, monospace" font-size="13" fill="#6e6a92">pred_out</text>
<text x="277" y="300" text-anchor="middle" font-family="JetBrains Mono, monospace" font-size="12" letter-spacing="2" fill="#8a80ec">8 PINOS · 10 MHz</text>
</svg>

<div class="capa-autor"><b>Vinícius Eduardo Lopes da Silva</b><span>Engenharia Eletrônica · Universidade de Brasília</span><span>Novembro de 2026</span></div>

</div>
</div>

<div class="logos">
<img class="lg-ci" src="assets/ci_digital.png" alt="CI Digital">
<img class="lg-hbr" src="assets/hbr.png" alt="Instituto Hardware BR">
<img class="lg-softex" src="assets/softex.png" alt="Softex">
<img class="lg-mcti" src="assets/mcti.png" alt="Ministério da Ciência, Tecnologia e Inovação">
</div>

<!--
⏱ 0:15 · acumulado 0:15
"Bom dia. Vou mostrar como levei uma rede neural de ECG até o silício, e como garanti que cada número que eu mostrar vem de um arquivo do projeto."
Coloque a data real da banca em "Novembro de 2026".
-->

---

### O problema

## A arritmia sustentada mais comum pede um detector que caiba num wearable

<div class="cols r60">
<div class="center">
<div class="kpi forte"><b>52,5 mi</b><span>casos de fibrilação ou flutter atrial no mundo em 2021</span></div>
</div>
<div>

- *Latência determinística:* uma decisão por janela de ECG, sempre no mesmo número de ciclos
- *Energia e área mínimas:* bateria pequena e silício caro, cada flip-flop conta
- *Robustez a ruído clínico:* linha de base, ruído muscular, eletrodo e rede elétrica

</div>
</div>

<div class="fonte">Li et al., Front. Cardiovasc. Med., 2025 (Global Burden of Disease 2021)</div>

<!--
⏱ 0:45 · acumulado 1:00
Três requisitos. Não ler os bullets: dizer "latência fixa, pouca energia, robustez a ruído" e passar.
-->

---

### Primeira lição

## Na replicação do estado da arte, a acurácia caiu de 99 % para 91 % quando o teste passou a usar outros pacientes

<div class="kpis" style="--n:2">
<div class="kpi"><b>99,3 %</b><span>Divisão aleatória das janelas: o mesmo paciente aparece no treino e no teste</span></div>
<div class="kpi forte"><b>90,6 %</b><span>Divisão por paciente: nenhum paciente do teste foi visto no treino</span></div>
</div>

<div class="destaque">Daqui em diante, toda métrica vem de pacientes que o modelo não viu no treino.</div>

<p style="margin-top:16px;font-size:19px">A auditoria dos rótulos também achou janelas "FV" fora do trecho anotado de FV. O modelo de FV foi retreinado com rótulos corrigidos.</p>

<div class="fonte">Replicação de Phukan et al., 2025 · rótulos corrigidos, 5 sementes · <code>ml/vf/baseline_rotulos</code></div>

<!--
⏱ 0:50 · acumulado 1:50
Mensagem: vazamento de paciente infla o número. 99,3 ± 0,2 % contra 90,6 ± 0,6 %.
Se perguntarem sobre o slide antigo (100 % → 92 %): aquele par usava os rótulos antigos, que marcavam o registro CUDB inteiro como FV.
-->

---

### Método

## Um fluxo de CI digital completo, do banco de ECG à placa

<div class="flow" style="--n:7">
<div class="step"><b>1 · Dados</b>AFDB, 23 pacientes, divisão 15/3/5 por paciente</div>
<div class="step"><b>2 · Treino</b>PyTorch, SAM, EMA, limiar calibrado na validação</div>
<div class="step"><b>3 · Exportação</b>BN folding, INT8 simétrico, parâmetros com hash</div>
<div class="step"><b>4 · Golden</b>Modelos bit-true em Python e C, 10 checkpoints</div>
<div class="step"><b>5 · RTL</b>SystemVerilog, um MAC multiplexado no tempo</div>
<div class="step"><b>6 · Verificação</b>UVM no VCS, scoreboard bit a bit</div>
<div class="step forte"><b>7 · Back-end e FPGA</b>GDSII em Nangate45 e protótipo na Basys 3</div>
</div>

<div class="cols l60">
<div>

**Fonte única de verdade:** o RTL, o modelo em C e o testbench leem o mesmo `afib_params.svh` gerado. O hash `4EBF3FF6` impede que fiquem fora de sincronia.

</div>
<div class="aviso">O alvo é TSMC 65 nm LP (MPW). O fluxo físico foi fechado com a biblioteca aberta Nangate45 (FreePDK45), usada como substituta.</div>
</div>

<!--
⏱ 0:50 · acumulado 2:40
Percorrer as 7 caixas com o dedo, sem ler. Frisar a fonte única de verdade, que é o diferencial.
-->

---

### Duas aplicações

## A fibrilação ventricular ensinou o método; a fibrilação atrial virou chip

|  | Fibrilação ventricular (FV) | Fibrilação atrial (FA) |
| :--- | :--- | :--- |
| Tarefa | 3 classes: não-FV, FV, ruído | Binária: normal, FA |
| Modelo | Poda estruturada 16/32/48 → 6/12/19 canais, 1 875 parâmetros | 4/8/16 canais, **921 parâmetros** |
| Aritmética | Ponto fixo Q6.10 (hardware legado) | INT8, acumulador de 21 bits |
| Datapath | PEs paralelos, AXI4-Stream | **Um MAC 8×8** multiplexado no tempo, 8 pinos |
| Estado | Retreino pré-registrado, teste FP32 aberto uma vez. Hardware do novo modelo pendente | RTL, UVM 57/57, back-end e FPGA concluídos |

<div class="fonte">FV: <code>ml/vf/target_hw_v2/PROTOCOLO.md</code> · FA: <code>af_spec</code> rev. 1.6</div>

<!--
⏱ 0:45 · acumulado 3:25
Dizer com clareza: o hardware antigo da FV foi feito para um modelo treinado com rótulos inválidos, então ele é histórico. O resto da apresentação é a FA.
-->

---

### Particionamento HW/SW

## O processador condiciona o sinal; o acelerador faz o trabalho pesado

<div class="cards" style="--n:2">
<div class="card"><h4>Host · RISC-V NEORV32</h4>Passa-altas 0,5 Hz e passa-baixas 28 Hz, reamostragem 250 → 60 Hz, z-score por janela e quantização INT8.<br><em>Hoje em Python; firmware de DSP ainda não existe.</em></div>
<div class="card forte"><h4>Acelerador · ASIC</h4>3 blocos convolucionais, média global e uma camada densa: <strong>216 256 MACs</strong> por janela de 25 s, entrada serial INT8.</div>
</div>

<p style="margin:28px 0 10px 0;font-size:18px;color:var(--mudo)">A rede, camada por camada (canais × amostras)</p>

<div class="net">
<span class="t">1 × 1500</span><span class="a">→</span>
<span class="t">4 × 500</span><span class="a">→</span>
<span class="t">8 × 166</span><span class="a">→</span>
<span class="t">16 × 55</span><span class="a">→</span>
<span class="t">GAP 16</span><span class="a">→</span>
<span class="t forte">logit ≥ 0 ?</span>
</div>

<div class="fonte"><code>af_spec</code> rev. 1.6, tabela Workload (flush 2/2/2)</div>

<!--
⏱ 0:45 · acumulado 4:10
216 256 MACs são os tensores que o RTL executa, incluindo o flush 2/2/2.
Se perguntarem pelo 215 296: é o agendamento mínimo 2/0/1, registrado como otimização futura.
-->

---

### Microarquitetura e custo

## Um único MAC reaproveitado pela rede inteira: o chip passa 99,9 % do tempo ocioso

<div class="kpis" style="--n:4">
<div class="kpi"><b>8</b><span>pinos de sinal no total</span></div>
<div class="kpi"><b>942</b><span>flip-flops no layout final (+57 clock gates)</span></div>
<div class="kpi"><b>≈24 ms</b><span>por janela de 25 s a 10 MHz (240 920 ciclos)</span></div>
<div class="kpi forte"><b>0,096 %</b><span>de duty cycle</span></div>
</div>

<div class="cards" style="--n:3">
<div class="card"><h4>MAC 8×8 → 21 bits</h4>Bias pré-carregado, pesos fixos no RTL gerado pelo exportador.</div>
<div class="card"><h4>Line buffers em cascata</h4>A saída de cada pooling vira entrada da camada seguinte.</div>
<div class="card"><h4>Clock gating</h4>O datapath fica sem clock em IDLE, que é quase todo o tempo.</div>
</div>

<div class="fonte"><code>af_spec</code> rev. 1.6 · FF: <code>reports/finish/qor.full.rpt</code> · latência no fim da janela: 2 544 ciclos (254 µs)</div>

<!--
⏱ 0:55 · acumulado 5:05
Narrativa: 1500 amostras chegam a 60 Hz; entre uma amostra e outra o chip calcula em microssegundos e desliga o clock.
A spec estimava ≈957 flip-flops; o layout final tem 942 flip-flops e 57 clock gates (999 células sequenciais).
-->

---

### Treino: 18 versões

## O modelo final é a 18ª versão, e as versões anteriores não permitem atribuir causa a cada técnica

<div class="cols l60">
<div>
<div class="bars">
<div class="bar" style="--v:64.5" data-v="64,5"></div>
<div class="bar" style="--v:84.7" data-v="84,7"></div>
<div class="bar" style="--v:73.7" data-v="73,7"></div>
<div class="bar" style="--v:70.0" data-v="70,0"></div>
<div class="bar" style="--v:36.9" data-v="36,9"></div>
<div class="bar" style="--v:83.4" data-v="83,4"></div>
<div class="bar" style="--v:66.0" data-v="66,0"></div>
<div class="bar" style="--v:64.7" data-v="64,7"></div>
<div class="bar" style="--v:84.4" data-v="84,4"></div>
<div class="bar" style="--v:79.6" data-v="79,6"></div>
<div class="bar" style="--v:74.8" data-v="74,8"></div>
<div class="bar ref" style="--v:88.4" data-v="88,4"></div>
<div class="bar forte" style="--v:89.1" data-v="89,1"></div>
</div>
<div class="bars-x"><span>v06</span><span>v07</span><span>v08</span><span>v09</span><span>v10</span><span>v11</span><span>v12</span><span>v13</span><span>v14</span><span>v15</span><span>v16</span><span>v17b</span><span class="forte">v18</span></div>
<p style="font-size:15px;color:var(--mudo);margin-top:8px">G-Mean FP32 no teste (%), mesmas 6 638 janelas, limiar de cada relatório</p>
</div>
<div style="font-size:20px">

- **v18:** a derivação ECG2 dos pacientes de treino entra como dado extra
- O gap de validação do v17b vinha de um paciente taquicárdico (frequência cardíaca como fator de confusão)
- A variância entre sementes é grande, então só comparo configurações com várias sementes

</div>
</div>

<div class="fonte"><code>doc/ml_spec/dados/af_iteracoes.csv</code> · cap. 5 da especificação de ML</div>

<!--
⏱ 0:45 · acumulado 5:50
Ser honesto: a sequência não é monótona (v10 cai para 36,9). Os nomes das versões dizem a intenção, não a causa.
O ganho do v18 está na validação (perda 1,74 → 0,28); no teste, o G-Mean vai de 88,4 para 89,1.
-->

---

### Resultado INT8 bit-true

## No teste, o modelo INT8 detecta 93 % das janelas com FA

<div class="kpis" style="--n:4">
<div class="kpi"><b>93,1 %</b><span>sensibilidade (FA)</span></div>
<div class="kpi"><b>85,1 %</b><span>especificidade</span></div>
<div class="kpi"><b>95,7 %</b><span>ROC-AUC</span></div>
<div class="kpi forte"><b>89,0 %</b><span>G-Mean</span></div>
</div>

<div class="cards" style="--n:3">
<div class="card"><h4>99,53 % de concordância</h4>Decisão INT8 igual à do FP32 (G-Mean FP32: 89,07 %)</div>
<div class="card"><h4>6 638 logits idênticos</h4>Entre os golden models bit-true em PyTorch e NumPy</div>
<div class="card"><h4>18 de 21 bits</h4>Pior caso analítico do acumulador: não há overflow</div>
</div>

<div class="aviso" style="margin-top:18px">O teste foi consultado durante as iterações e na escolha do v18, então estes números são otimistas. A estimativa sem viés é o teste externo (LTAFDB/NSRDB), ainda pendente.</div>

<div class="fonte">AFDB · treino 15, validação 3, teste 5 pacientes · 6 638 janelas de 25 s · <code>export_v18.log</code></div>

<!--
⏱ 1:00 · acumulado 6:50
É o slide mais importante. Pausa depois de "93 %".
Dizer a ressalva em voz alta antes que a banca pergunte: isso mostra maturidade.
-->

---

### Treino ciente do hardware

## O treino já sabe que o modelo vai virar silício

<div class="cols">
<div style="font-size:21px">

- *Logits limitados a ±4:* uma bounded KL loss mantém a saída dentro da faixa do acumulador
- *O limiar vira bias:* τ = +0,1495 é calibrado na validação e incorporado como −τ ao bias da camada densa, então o chip só testa o bit de sinal
- *INT8 com BN folding:* quantização pós-treino simétrica, shifts de requantização 7/7/6

</div>
<div>

![w:540](../../ml/af/target_hw/metrics/v18_DualLead_ApplesToApples/logit_calibration_distribution.png)

</div>
</div>

<div class="fonte">Distribuição FP32 dos logits no teste (v18) · shifts em <code>afib_params.svh</code></div>

<!--
⏱ 0:40 · acumulado 7:30
Apontar no gráfico: a linha preta é o limiar; as linhas pontilhadas são a margem de ±4.
-->

---

### Verificação

## Cada janela no RTL é comparada bit a bit com o modelo de referência

<div class="cols r60">
<div class="center">
<div class="kpi forte"><b>57/57</b><span>testes PASS: 19 testes × 3 sementes</span></div>
<div class="kpi" style="margin-top:16px"><b>95,25 %</b><span>cobertura funcional bruta</span></div>
</div>
<div style="font-size:21px">

- Checkpoints internos CP0 a CP9 comparados com o modelo bit-true em **77 janelas clínicas** distintas do teste
- Vetores sintéticos de borda e janelas reais do AFDB
- Asserções SVA por bind e cobertura funcional no VCS
- A mesma regressão passa na cópia do RTL usada na FPGA

</div>
</div>

<div class="fonte">Plano de verificação <code>af_vplan</code> rev. 2.0 · Synopsys VCS/Verdi · <code>doc/ml_spec/evidencias/regress_v18</code></div>

<!--
⏱ 0:50 · acumulado 8:20
A cobertura de 95,25 % é a bruta. Não citar números com waiver: os waivers W1/W2 valiam para o v17 e foram refutados no v18.
O modelo em C (DPI-C) é conferido por hash; quem compara as janelas clínicas é o modelo Python bit-true.
-->

---

### Back-end

## Do RTL ao GDSII: 4,61 µJ por inferência

<div class="cols r60">
<div>

![w:400](../hw_docs/backend_af/img/layout_gds.png)

</div>
<div>

| Métrica (Nangate45, 10 MHz) | v18 |
| :--- | ---: |
| Área de células pós-rota | 8 580,91 µm² |
| Setup WNS | +39,3 ns |
| Formality RTL ≡ netlist | 945 / 945 |
| GLS pós-layout com SDF | 48 / 48 janelas |
| Potência na janela | 191,3 µW |
| **Energia por inferência** | **4,61 µJ** |

<p style="font-size:16px;color:var(--mudo);margin-top:12px">Fusion Compiler, Formality, PrimeTime. Corner único <code>typ</code>; o hold fechou sem folga.</p>

</div>
</div>

<div class="fonte"><code>hw/af/backend_v18/README_v18.md</code> · cap. 7 da especificação de ML, tabela de back-end v17 × v18</div>

<!--
⏱ 0:50 · acumulado 9:10
Formality prova a equivalência bit a bit; o GLS compara só a decisão (pred_out) das 48 janelas clínicas.
Limite honesto: o Nangate45 só tem o corner típico.
-->

---

### Protótipo em FPGA

## O teste inteiro rodou na placa: 6 638 de 6 638 janelas idênticas ao modelo INT8

<div class="kpis" style="--n:4">
<div class="kpi forte"><b>6 638</b><span>janelas bit-exatas na Basys 3, 0 erros</span></div>
<div class="kpi"><b>89,0 %</b><span>G-Mean na placa, igual à exportação INT8</span></div>
<div class="kpi"><b>50 MHz</b><span>SoC NEORV32 + acelerador, WNS +6,84 ns</span></div>
<div class="kpi"><b>3 147</b><span>LUTs (15 %), 0 DSP</span></div>
</div>

<div class="cards" style="--n:3">
<div class="card"><h4>Mesmo núcleo do tape-out</h4>RTL sem alteração, provado por manifesto sha256 de 1 542 arquivos</div>
<div class="card"><h4>AXI4-Stream ↔ SLINK</h4>Wrapper liga o núcleo ao NEORV32; 242 419 ciclos por janela</div>
<div class="card"><h4>Modo stream</h4>PC envia as janelas pela UART e confere cada decisão</div>
</div>

<div class="fonte"><code>sw/af_v18_stream/results</code> · recursos: <code>sw/af_v18/reports</code> (mesmo SoC) · relatório <code>AFIB_FPGA_SW</code> rev. 1.0 · Vivado 2023.2</div>

<!--
⏱ 0:50 · acumulado 10:00
O núcleo não fecha 100 MHz no Artix-7 (WNS −1,82 ns), por isso 50 MHz. Esse limite é do protótipo, não do ASIC de 10 MHz.
Os 1 499 ciclos a mais são do wrapper, uma divergência aprovada.
-->

---

### Entregas

## Do modelo à placa, com cada número rastreável até um arquivo

<div class="cards" style="--n:4">
<div class="card"><h4>Modelo</h4><ul><li>CNN de FA, 921 parâmetros</li><li>Avaliação por paciente</li><li>INT8 bit-true com hash</li></ul></div>
<div class="card"><h4>Front-end</h4><ul><li>RTL com um MAC</li><li>UVM 57/57</li><li>Cobertura bruta 95,25 %</li></ul></div>
<div class="card"><h4>Back-end</h4><ul><li>GDSII em Nangate45</li><li>Formality 945/945</li><li>GLS 48/48, 4,61 µJ</li></ul></div>
<div class="card forte"><h4>FPGA</h4><ul><li>Basys 3 + NEORV32</li><li>6 638/6 638 na placa</li></ul></div>
</div>

<p style="margin:26px 0 8px 0;font-weight:700;color:var(--tinta)">Próximos passos</p>

<div class="tags">
<span class="tag">Teste externo da FA (LTAFDB / NSRDB)</span>
<span class="tag">Firmware de DSP no NEORV32</span>
<span class="tag">Hardware do novo modelo de FV</span>
<span class="tag">Tape-out em MPW TSMC 65 nm LP</span>
</div>

<!--
⏱ 0:40 · acumulado 10:40
Fechar com a frase do título. Os próximos passos já respondem "o que falta?".
-->

---

<!-- _class: capa fim -->
<!-- _paginate: false -->
<!-- _footer: '' -->

<div class="capa-grid">
<div>

<p class="capa-kicker">Obrigado</p>

<h1 class="capa-titulo">Do ECG à placa,<br><span class="grad">eu cuido do fluxo inteiro.</span></h1>

<div class="tags" style="margin:26px 0 0 0">
<span class="tag">PyTorch</span><span class="tag">Quantização INT8</span><span class="tag">SystemVerilog</span><span class="tag">UVM</span><span class="tag">DPI-C</span><span class="tag">Fusion Compiler</span><span class="tag">Formality</span><span class="tag">PrimeTime</span><span class="tag">Vivado</span><span class="tag">RISC-V SoC</span>
</div>

</div>
<div class="capa-direita contato">

<p class="perguntas">Perguntas?</p>

<div class="capa-autor"><b>Vinícius Eduardo Lopes da Silva</b>
<span>viniedulopes@icloud.com</span>
<span>linkedin.com/in/vinícius-l-282937151</span>
<span>github.com/logicbyvini</span></div>

</div>
</div>

<div class="logos">
<img class="lg-ci" src="assets/ci_digital.png" alt="CI Digital">
<img class="lg-hbr" src="assets/hbr.png" alt="Instituto Hardware BR">
<img class="lg-softex" src="assets/softex.png" alt="Softex">
<img class="lg-mcti" src="assets/mcti.png" alt="Ministério da Ciência, Tecnologia e Inovação">
</div>

<!--
⏱ 0:10 · acumulado 10:50
Folga de ~1 min para os 12 min.
-->
