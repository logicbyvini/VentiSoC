`timescale 1ns / 1ps

/**
 * @file conv1d_fsm.sv
 * @brief Finite State Machine (FSM) Controller para Convolução 1D (CNN de ECG).
 * 
 * @details Este módulo atua como o "Cérebro" da camada convolucional. Ele gerencia
 * o protocolo AXI4-Stream (Handshake/Backpressure), controla o Sliding Window Buffer
 * e orquestra a unidade MAC iterativa para calcular os produtos ponto-a-ponto do Kernel.
 * 
 * @author Vinícius Eduardo Lopes da Silva / Residente em Microeletrônica
 */
module conv1d_fsm #(
    parameter KERNEL_SIZE = 8  /**< Tamanho do filtro convolucional (Kernel 1D) */
)(
    input  logic clk,
    input  logic rst_n,

    // Interface AXI4-Stream Slave (Entrada de Dados - ex: vindo do DMA)
    input  logic s_axis_tvalid,
    output logic s_axis_tready,

    // Interface com o Sliding Window Buffer
    input  logic window_full,     /**< Flag indicando que o buffer temporal tem amostras suficientes */
    output logic shift_en,        /**< Habilita a inserção de nova amostra e deslocamento da janela */

    // Interface com o Processing Element (Unidade MAC Folded)
    output logic mac_start,       /**< Habilita o acúmulo no MAC */
    output logic mac_clear,       /**< Reseta o acumulador do MAC para uma nova convolução */
    output logic [2:0] weight_idx,/**< Índice do peso a ser buscado na ROM interna do MAC (0 a 7) */

    // Interface AXI4-Stream Master (Saída de Dados - ex: para Max Pooling)
    output logic m_axis_tvalid,
    input  logic m_axis_tready
);

    // Definição dos estados usando Enumeração (Melhor prática em SystemVerilog)
    typedef enum logic [1:0] {
        IDLE = 2'b00,  /**< Aguardando dados, pronto para receber */
        FILL = 2'b01,  /**< Preenchendo a janela deslizante (Buffer não cheio) */
        CALC = 2'b10,  /**< Multiplicação e Acúmulo (MAC) iterativo (Backpressure ativado) */
        DONE = 2'b11   /**< Cálculo concluído, aguardando consumo pela próxima camada */
    } state_t;

    state_t state, next_state;
    logic [2:0] count, next_count;

    // Lógica Sequencial: Atualização de Estado e Contador
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= IDLE;
            count <= 3'd0;
        end else begin
            state <= next_state;
            count <= next_count;
        end
    end

    // Lógica Combinacional: Transição de Estados e Saídas (always_comb previne latches)
    always_comb begin
        // Valores default
        next_state    = state;
        next_count    = count;
        s_axis_tready = 1'b0;
        shift_en      = 1'b0;
        mac_start     = 1'b0;
        mac_clear     = 1'b0;
        weight_idx    = count;
        m_axis_tvalid = 1'b0;

        case (state)
            IDLE: begin
                s_axis_tready = 1'b1; 
                if (s_axis_tvalid) begin
                    shift_en = 1'b1;   
                    if (window_full) begin
                        next_state = CALC;
                        mac_clear  = 1'b1; 
                        next_count = 3'd0;
                    end else begin
                        next_state = FILL;
                    end
                end
            end

            FILL: begin
                s_axis_tready = 1'b1;
                if (s_axis_tvalid) begin
                    shift_en = 1'b1;
                    if (window_full) begin
                        next_state = CALC;
                        mac_clear  = 1'b1;
                        next_count = 3'd0;
                    end
                end
            end

            CALC: begin
                // s_axis_tready é mantido em 0 (Gera backpressure na origem)
                mac_start = 1'b1;
                
                if (count == (KERNEL_SIZE - 1)) begin
                    next_state = DONE;
                end else begin
                    next_count = count + 1'b1;
                end
            end

            DONE: begin
                m_axis_tvalid = 1'b1; 
                // Handshake de saída: Só avança se a próxima camada (m_axis_tready) consumir o dado
                if (m_axis_tready) begin
                    next_state = IDLE;
                end
            end
            
            default: next_state = IDLE;
        endcase
    end

endmodule
