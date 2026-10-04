```markdown
# Root Cause Analysis (RCA) - BUG #005: AXI-Stream Deadlock no Max Pooling

**Data:** Outubro/2026 
**Módulo Afetado:** `max_pooling_1d.sv` / `cnn_top.sv`  
**Sintoma:** Durante a simulação RTL, a Camada 1 processava os dados normalmente, mas a Camada 2 permanecia permanentemente no estado de `IDLE`. O sinal `m_axis_tvalid` na saída do Max Pooling da Camada 1 ficava travado em nível lógico baixo (`0`), apesar da Camada 2 sinalizar prontidão (`m_axis_tready = 1`).

### 1. Descrição do Problema
O fluxo de dados da CNN sofria um *Stall* (bloqueio) total na interface entre a Camada 1 e a Camada 2. A ferramenta de verificação indicava que o handshake AXI4-Stream não estava sendo completado devido à ausência do sinal de validade (`tvalid`), causando um efeito cascata (backpressure) que travava todo o pipeline do acelerador.

### 2. Análise da Causa Raiz (Root Cause)
A investigação no nível de RTL revelou um problema de **Race Condition (Múltiplas atribuições não-bloqueantes)** no bloco sequencial (`always_ff`) responsável pelo controle do `m_axis_tvalid`.

No código original, quando o cálculo da janela terminava (`calc_ready = 1`) e a próxima camada já estava pronta (`m_axis_tready = 1`), o código executava duas atribuições conflitantes no mesmo ciclo de clock:
1. `m_axis_tvalid <= 1'b1;` (No escopo externo do IF)
2. `m_axis_tvalid <= 1'b0;` (No escopo interno do IF de handshake)

Pelas regras de simulação do SystemVerilog, a última atribuição sobrepõe a anterior. Como resultado, o registrador `m_axis_tvalid` recebia `0` perpetuamente, impedindo que o pulso lógico chegasse à próxima camada.

### 3. Solução Implementada (Fix)
A lógica de Handshake AXI Master foi desacoplada da máquina de estados sequencial. Os sinais `m_axis_tvalid` e `m_axis_tdata` foram refatorados para lógica **combinacional**, sendo diretamente guiados pela flag interna de cálculo completo (`calc_ready`).

**Código Anterior (Com Bug):**
```systemverilog
if (calc_ready) begin
    m_axis_tvalid <= 1'b1; // Sobrescrito
    if (m_axis_tready) begin
        m_axis_tvalid <= 1'b0; 
    end
end
```
**Código Corrigido (Fix):**
```systemverilog
assign m_axis_tvalid = calc_ready;
// always_ff block
if (calc_ready) begin
    if (m_axis_tready) begin
        calc_ready <= 1'b0; 
    end
end
```

### 4. Lições Aprendidas
* Em interfaces de protocolo de handshake (como AXI), atrelar os sinais de saída (`valid` e `data`) de forma combinacional aos estados/flags internos previne latências de 1 ciclo e evita condições de corrida em blocos sequenciais complexos.
```

---

### 3. Por que a sua Cobertura está "Morta" nos outros cenários?

Lembra que eu falei que o bug que a gente corrigiu responde isso? Preste atenção no fluxo:

1. Sua `fc_master_seq` manda o primeiro teste: `TEST_NORMAL`. Ela tem um loop de **2000 repetições**.
2. O driver injeta os primeiros dados no DUT.
3. Os dados passam pela Conv1 e chegam no Max Pooling.
4. **O BUG ACONTECE:** O Max Pooling não gera o `valid`. A Conv2 fica em IDLE.
5. Como os dados não saem do Max Pooling, o pipeline enche.
6. O Max Pooling abaixa o `s_axis_tready` para a Conv1. A Conv1 abaixa o `s_axis_tready` para o seu **Driver UVM**.
7. Olhe para o seu Driver: `do begin @(posedge vif.clk); end while (vif.tready !== 1'b1);`
8. **DEADLOCK!** O seu driver fica preso para sempre num loop infinito esperando o `tready` voltar para 1. 

**Resultado:** A sua simulação UVM congela no meio das transações do `TEST_NORMAL`. Ela nunca chega a terminar as 2000 execuções. O simulador eventualmente bate no limite de tempo máximo e encerra o teste. Por isso o coverage collector só vê o `TEST_NORMAL` (porque a simulação morreu dentro dele) e não vê os outros.
