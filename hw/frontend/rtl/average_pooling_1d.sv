`timescale 1ns / 1ps

/**
 * @file average_pooling_1d.sv
 * @brief Módulo de Average Pooling 1D para redução de dimensionalidade.
 * 
 * @details Realiza a soma de POOL_SIZE amostras (50) e multiplica pelo valor 
 * recíproco (1/POOL_SIZE) para obter a média. Implementado com pipeline de 2 
 * estágios e suporte completo ao protocolo AXI4-Stream (Backpressure).
 * Utiliza aritmética de ponto fixo com arredondamento convergente.
 * 
 * @author [Vinícius Eduardo Lopes da Silva]
 * @date [18/09/2026]
 */

module average_pooling_1d #(
    parameter int DATA_WIDTH  = 16, /**< Largura do dado (Ex: Q6.10 - 6 inteiros, 10 fração). */
    parameter int POOL_SIZE   = 50, /**< Tamanho da janela de pooling. */
    parameter int ACCUM_WIDTH = 22, /**< Largura do acumulador (16 + 6 bits de guarda = log2(50)). */
    parameter int MULT_WIDTH  = 16  /**< Largura da constante recíproca (1/50). */
)(
    input  logic clk,
    input  logic rst_n,

    /* Interface AXI4-Stream Slave (Entrada de amostras) */
    input  logic signed [DATA_WIDTH-1:0] s_axis_tdata,
    input  logic                         s_axis_tvalid,
    output logic                         s_axis_tready,

    /* Interface AXI4-Stream Master (Saída da média) */
    output logic signed [DATA_WIDTH-1:0] m_axis_tdata,
    output logic                         m_axis_tvalid,
    input  logic                         m_axis_tready,

    /* Constante de 0.02 implementada visando a economia de DSPs e FFs */
    input  logic signed [MULT_WIDTH-1:0] reciprocal_val /**< Constante quantizada de 1/POOL_SIZE. */
);

/** @brief Registradores do estágio de acumulação */
    logic signed [ACCUM_WIDTH-1:0] accum_reg;
    logic signed [ACCUM_WIDTH-1:0] sum_to_mult; // Registrador de barreira de pipeline
    logic [$clog2(POOL_SIZE)-1:0]  count;
    
    /** @brief Registradores do estágio de cálculo e pipeline */
    logic signed [ACCUM_WIDTH+MULT_WIDTH-1:0] mult_result;
    logic calc_ready;

    assign s_axis_tready = (count < POOL_SIZE) && (!calc_ready || m_axis_tready);

    /** ESTÁGIO 1: Acumulação */
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            accum_reg   <= '0;
            sum_to_mult <= '0;
            count       <= '0;
            calc_ready  <= 1'b0;
        end else if (s_axis_tvalid && s_axis_tready) begin
            
            if (count == POOL_SIZE - 1) begin
                calc_ready  <= 1'b1;
                count       <= '0;
                sum_to_mult <= accum_reg + s_axis_tdata; // Fecha a soma final
                accum_reg   <= '0; // Zera o acumulador principal
            end else begin
                accum_reg  <= accum_reg + s_axis_tdata;
                count      <= count + 1'b1;
                calc_ready <= 1'b0;
            end
        end else begin
            calc_ready <= 1'b0;
        end
    end

    /** ESTÁGIO 2: Escalonamento e Quantização */
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            m_axis_tdata  <= '0;
            m_axis_tvalid <= 1'b0;
        end else begin
            if (calc_ready) begin
                mult_result = sum_to_mult * reciprocal_val; // Multiplica a soma real
                
                m_axis_tdata  <= mult_result[DATA_WIDTH+9 : 10] + mult_result[9]; 
                m_axis_tvalid <= 1'b1;
            end else if (m_axis_tready) begin
                m_axis_tvalid <= 1'b0;
            end
        end
    end
endmodule
