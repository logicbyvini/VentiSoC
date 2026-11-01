`timescale 1ns / 1ps

/**
 * @file folded_batchnorm_relu.sv
 * @brief Módulo de Batch Normalization e ReLU fundidos (Folded) com pipeline de 2 estágios.
 * 
 * @details Este módulo recebe os dados do acumulador (PE), aplica a escala (peso) e 
 * o deslocamento (bias) referentes à Batch Normalization, passa o resultado pela 
 * função de ativação ReLU (zerando negativos) e quantiza/satura o dado de volta 
 * para a largura de saída especificada. 
 * 
 * BUGFIX (Rev 2): Alinhamento de Radix corrigido para (Q.20 * Q.10 = Q.30).
 * Adicionado Safe Rounding para evitar overflow de bit de sinal no limite da escala.
 * 
 * @author [Vinícius Eduardo Lopes da Silva] / Revisor Sênior
 * @date [Atualizado]
 */

module folded_batchnorm_relu #(
    parameter int ACCUM_WIDTH  = 37, /**< Largura do dado vindo do acumulador (Q.20). */
    parameter int WEIGHT_WIDTH = 16, /**< Largura dos parâmetros de BN (Q.10). */
    parameter int OUT_WIDTH    = 16  /**< Largura do dado de saída quantizado (Q.10). */
)(
    input  logic clk,
    input  logic rst_n,
    
    /* Interface AXI4-Stream Slave (Entrada) */
    input  logic signed [ACCUM_WIDTH-1:0] s_axis_tdata,
    input  logic                          s_axis_tvalid,
    output logic                          s_axis_tready,
    
    /* Interface AXI4-Stream Master (Saída) */
    output logic signed [OUT_WIDTH-1:0]   m_axis_tdata,
    output logic                          m_axis_tvalid,
    input  logic                          m_axis_tready,
    
    /* Parâmetros fixos/configuráveis da Rede Neural */
    input  logic signed [WEIGHT_WIDTH-1:0] w_bn, /**< Peso (Scale) da Batch Normalization. */
    input  logic signed [WEIGHT_WIDTH-1:0] b_bn  /**< Bias (Shift) da Batch Normalization. */
);

    // =========================================================================
    // DEFINIÇÕES DE RADIX FIXED-POINT (Math Design for Synthesis)
    // =========================================================================
    localparam int MAC_FRAC_BITS   = 20; // O PE entrega acumulador em QX.20
    localparam int BN_FRAC_BITS    = 10; // Pesos e Bias da BN são Q6.10
    localparam int TOTAL_FRAC_BITS = MAC_FRAC_BITS + BN_FRAC_BITS; // Resultado da Mult = Q.30
    localparam int TOTAL_WIDTH     = ACCUM_WIDTH + WEIGHT_WIDTH;   // 37 + 16 = 53 bits

    // =========================================================================
    // SINAIS INTERNOS
    // =========================================================================
    logic signed [TOTAL_WIDTH-1:0] scaled_data; 
    logic signed [TOTAL_WIDTH-1:0] shifted_data;
    logic valid_stage1;

    /* O Slave está pronto se o Master também estiver (propagação de backpressure) */
    assign s_axis_tready = m_axis_tready;

    // =========================================================================
    // ESTÁGIO 1: ESCALONAMENTO (MULTIPLICAÇÃO)
    // =========================================================================
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            scaled_data  <= '0;
            valid_stage1 <= 1'b0;
        end else if (s_axis_tready) begin
            scaled_data  <= s_axis_tdata * w_bn; // Q.20 * Q.10 = Q.30
            valid_stage1 <= s_axis_tvalid;
        end
    end

    // =========================================================================
    // ESTÁGIO 2: BIAS, RELU, SATURAÇÃO E ROUNDING
    // =========================================================================
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            m_axis_tdata  <= '0;
            m_axis_tvalid <= 1'b0;
        end else if (m_axis_tready) begin
            
            // 1. Alinhamento de Radix: b_bn é Q.10. Deslocamos << 20 para alinhar com Q.30
            shifted_data = scaled_data + signed'({b_bn, {MAC_FRAC_BITS{1'b0}}});

            // 2. Função de Ativação ReLU
            if (shifted_data <= 0) begin
                m_axis_tdata <= '0; 
            end else begin
                // 3. Verificação de Saturação (Clamp)
                // Queremos extrair bits [35:20] de shifted_data para obter Q6.10.
                // Como passou pelo ReLU, o número é positivo. O bit 35 será o bit de sinal de saída.
                // Se qualquer bit de [51:35] for '1', o número estourou a capacidade de 15 bits positivos.
                if (|shifted_data[TOTAL_WIDTH-2 : (TOTAL_FRAC_BITS + OUT_WIDTH - 1)]) begin
                    m_axis_tdata <= {1'b0, {(OUT_WIDTH-1){1'b1}}}; // Clamp em Saturação Máxima (+32767)
                end else begin
                    // 4. Safe Rounding (Evita overflow 0x7FFF -> 0x8000)
                    // Usamos um bit extra na variável intermediária para capturar overflow da soma.
                    logic signed [OUT_WIDTH:0] rounded_val; 
                    
                    // Extrai [35:20] e soma bit [19]
                    rounded_val = shifted_data[(TOTAL_FRAC_BITS - 10) +: OUT_WIDTH] 
                                  + shifted_data[TOTAL_FRAC_BITS - 11];
                                  
                    if (rounded_val > {1'b0, {(OUT_WIDTH-1){1'b1}}}) begin
                        m_axis_tdata <= {1'b0, {(OUT_WIDTH-1){1'b1}}}; // Satura se o arredondamento causar overflow
                    end else begin
                        m_axis_tdata <= rounded_val[OUT_WIDTH-1:0];
                    end
                end
            end
            
            // Propaga a flag de validade do estágio 1 para a saída
            m_axis_tvalid <= valid_stage1;
        end
    end
endmodule
