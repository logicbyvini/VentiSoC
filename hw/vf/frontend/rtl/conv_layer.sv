`timescale 1ns / 1ps

/**
 * @file conv_layer.sv
 * @brief Camada Convolucional 1D com Máquina de Estados Híbrida e Instanciação Paralela.
 * 
 * @details Este módulo é o coração de extração de características da CNN. 
 * Ele é dividido em três blocos físicos: (1) O Sliding Window Buffer para 
 * memória temporal local, (2) A FSM para controle do fluxo do Kernel, e 
 * (3) O array gerado dinamicamente de Processing Elements (PEs) para 
 * cálculo espacial e temporal das convoluções.
 * 
 * @author [Vinícius Eduardo Lopes da Silva]
 * @date [19/09/2026]
 */

module conv_layer #(
    parameter int DATA_WIDTH   = 16, /**< Largura do dado de entrada. */
    parameter int ACCUM_WIDTH  = 37, /**< Largura do acumulador (previne overflow). */
    parameter int IN_CHANNELS  = 1,  /**< Profundidade do volume de entrada (Features in). */
    parameter int OUT_CHANNELS = 6,  /**< Quantidade de filtros/kernels aplicados (Features out). */
    parameter int KERNEL_SIZE  = 11  /**< Tamanho do campo receptivo (Janela 1D). */
)(
    input  logic clk,
    input  logic rst_n,

    /* Interface de Entrada (Flat Bus) */
    input  logic [(IN_CHANNELS*DATA_WIDTH)-1:0] s_axis_tdata,
    input  logic                                s_axis_tvalid,
    output logic                                s_axis_tready,

    /* Interface de Saída (Flat Bus) */
    output logic [(OUT_CHANNELS*ACCUM_WIDTH)-1:0] m_axis_tdata,
    output logic                                  m_axis_tvalid,
    input  logic                                  m_axis_tready,

    /* Pesos: [Filtro/Out][Kernel][Canal_In] (Geralmente mapeado para ROMs) */
    input  logic signed [15:0] weights [0:OUT_CHANNELS-1][0:KERNEL_SIZE-1][0:IN_CHANNELS-1]
);

    /** @brief Array desempacotado 2D atuando como shift register [Tempo][Canal] */
    logic signed [DATA_WIDTH-1:0] window_buf [0:KERNEL_SIZE-1][0:IN_CHANNELS-1];
    
    /** @brief Contador de passos da convolução (baseado no KERNEL_SIZE) */
    logic [$clog2(KERNEL_SIZE)-1:0] count;
    
    /** @brief Definição segura dos estados da FSM (Fortemente tipado) */
    typedef enum logic [1:0] {IDLE, CALC, DONE} state_t;
    state_t state, next_state;

    /** @brief Sinais de controle roteados da FSM para o Datapath */
    logic shift_en, mac_start;

    // =========================================================================
    // 1. Sliding Window Buffer (Deslocamento Temporal)
    // =========================================================================
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (int k = 0; k < KERNEL_SIZE; k++) begin
                for (int c = 0; c < IN_CHANNELS; c++) window_buf[k][c] <= '0;
            end
        end else if (shift_en) begin
            // Desloca histórico de tempo para todos os canais simultaneamente
            for (int k = KERNEL_SIZE-1; k > 0; k--) begin
                for (int c = 0; c < IN_CHANNELS; c++) window_buf[k][c] <= window_buf[k-1][c];
            end
            // Amostra a nova entrada (desempacotando o Flat Bus)
            for (int c = 0; c < IN_CHANNELS; c++) begin
                window_buf[0][c] <= s_axis_tdata[(c*DATA_WIDTH) +: DATA_WIDTH];
            end
        end
    end

    // =========================================================================
    // 2. Máquina de Estados (FSM) Híbrida de Controle
    // =========================================================================
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= IDLE;
            count <= '0;
        end else begin
            state <= next_state;
            if (state == CALC) count <= count + 1'b1;
            else count <= '0;
        end
    end

    /** Lógica combinacional de próximo estado e saídas de controle (Mealy/Moore) */
    always_comb begin
        next_state    = state;
        s_axis_tready = 1'b0;
        shift_en      = 1'b0;
        mac_start     = 1'b0;
        m_axis_tvalid = 1'b0;

        case (state)
            IDLE: begin
                s_axis_tready = 1'b1; // Aguarda dados
                if (s_axis_tvalid) begin
                    shift_en   = 1'b1;
                    next_state = CALC; 
                end
            end
            CALC: begin
                mac_start = 1'b1; // Habilita multiplicadores
                if (count == KERNEL_SIZE - 1) next_state = DONE;
            end
            DONE: begin
                m_axis_tvalid = 1'b1; // Sinaliza que o Flat Bus de saída está pronto
                if (m_axis_tready) next_state = IDLE;
            end
            default: next_state = IDLE; // Proteção contra falhas de radiação/SEU
        endcase
    end

    // =========================================================================
    // 3. Array de Processing Elements (Datapath Paralelo)
    // =========================================================================
    genvar oc;
    generate
        for (oc = 0; oc < OUT_CHANNELS; oc++) begin : gen_pe
            logic signed [ACCUM_WIDTH-1:0] acc_reg;
            logic signed [ACCUM_WIDTH-1:0] partial_sum;
            
            // INTEGRAÇÃO ESPACIAL: Árvore de soma combinacional dos canais de entrada
            always_comb begin
                partial_sum = '0;
                for (int ic = 0; ic < IN_CHANNELS; ic++) begin
                    partial_sum += window_buf[count][ic] * weights[oc][count][ic];
                end
            end

            // INTEGRAÇÃO TEMPORAL: Acumulador sequencial do Kernel
            always_ff @(posedge clk or negedge rst_n) begin
                if (!rst_n) acc_reg <= '0;
                else if (mac_start) begin
                    if (count == 0) acc_reg <= partial_sum; // Zera e inicia nova janela
                    else            acc_reg <= acc_reg + partial_sum;
                end
            end
            
            // Empacota o registrador local na fatia correta do Flat Bus Master
            assign m_axis_tdata[(oc*ACCUM_WIDTH) +: ACCUM_WIDTH] = acc_reg;
        end
    endgenerate

endmodule
