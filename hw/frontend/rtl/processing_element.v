`timescale 1ns / 1ps

/**
 * @file processing_element.v
 * @brief Elemento de Processamento (PE) para uma Rede Neural Convolucional (CNN).
 * 
 * @details Este módulo implementa a operação MAC (Multiply-Accumulate), que é a 
 * base das convoluções em uma CNN. Ele multiplica uma feature de entrada por um peso 
 * e acumula o resultado ao longo de vários ciclos. Projetado com bits de guarda 
 * para prevenir overflow durante acumulações longas. Otimizado para síntese em 
 * tecnologia 65nm.
 * 
 * @author [Vinícius Eduardo Lopes da Silva]
 * @date [18/09/2026]
 */

module processing_element #(
    parameter DATA_WIDTH   = 8,   /**< Largura do dado de entrada (Feature). Assumido signed. */
    parameter WEIGHT_WIDTH = 8,   /**< Largura do peso (Kernel). Assumido signed. */
    parameter ACCUM_WIDTH  = 24   /**< Largura do acumulador. 24 bits permite acumular até ~256 operações máximas sem overflow (8 bits de guarda). */
)(
    input  wire clk,                                  /**< Clock principal do sistema. */
    input  wire rst_n,                                /**< Reset assíncrono, ativo em nível baixo. */
    input  wire start_mac,                            /**< Enable da operação MAC. Se alto, multiplica e soma. */
    input  wire clear_acc,                            /**< Limpa o acumulador de forma síncrona para iniciar nova janela de convolução. */
    
    input  wire signed [DATA_WIDTH-1:0]   data_in,    /**< Dado/Feature de entrada. */
    input  wire signed [WEIGHT_WIDTH-1:0] weight_in,  /**< Peso/Kernel de entrada correspondente. */
    
    output reg  signed [ACCUM_WIDTH-1:0]  accum_out   /**< Resultado do acumulador. */
);

    /** @brief Fio combinacional interno para segurar o resultado da multiplicação. */
    wire signed [(DATA_WIDTH + WEIGHT_WIDTH)-1:0] mult_result;

    /* A síntese lógica (ex: Cadence Genus) mapeará automaticamente o operador '*' 
     * para o multiplicador mais eficiente na biblioteca de 65nm, baseado no timing. */
    assign mult_result = data_in * weight_in;

    /** 
     * @brief Bloco sequencial de acumulação.
     * @details Segue a prioridade: Reset assíncrono > Clear Síncrono > Accumulate.
     */
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            accum_out <= {ACCUM_WIDTH{1'b0}};
        end
        else if (clear_acc) begin
            accum_out <= {ACCUM_WIDTH{1'b0}};
        end
        else if (start_mac) begin
            // O cast implícito cuida da extensão de sinal (sign extension) do mult_result 
            // de 16 bits para os 24 bits do accum_out.
            accum_out <= accum_out + mult_result;
        end
    end

endmodule
