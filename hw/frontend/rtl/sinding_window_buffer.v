`timescale 1ns / 1ps

/**
 * @file sliding_window_buffer.sv
 * @brief Buffer de Janela Deslizante 1D para processamento de sinais de ECG.
 * 
 * @details Este módulo atua como um shift register (registrador de deslocamento) 
 * parametrizável. Ele recebe o fluxo de dados seriais de ECG e disponibiliza, 
 * em paralelo, uma janela completa do tamanho do kernel para a matriz de 
 * elementos de processamento (PEs) da CNN.
 * 
 * @author [Vinícius Eduardo Lopes da Silva]
 * @date [18/09/2026]
 */

module sliding_window_buffer #(
    parameter int DATA_WIDTH  = 16,  /**< Largura do sinal de ECG (Feature map). */
    parameter int KERNEL_SIZE = 11   /**< Tamanho máximo do filtro 1D da CNN. */
)(
    input  logic clk,                                     /**< Clock do sistema. */
    input  logic reset_n,                                 /**< Reset assíncrono (ativo em nível baixo). */
    input  logic shift_en,                                /**< Habilita o deslocamento da janela (Controlado pela FSM). */
    input  logic signed [DATA_WIDTH-1:0] data_in,         /**< Novo dado serial de entrada (amostra de ECG). */
    
    /** Saída em array desempacotado: expõe todos os elementos simultaneamente para o array de MACs. */
    output logic signed [DATA_WIDTH-1:0] window_out [0:KERNEL_SIZE-1]
);

    /** @brief Array de registradores internos que compõem o buffer da janela. */
    logic signed [DATA_WIDTH-1:0] buffer [0:KERNEL_SIZE-1];

    /**
     * @brief Lógica sequencial de atualização do buffer.
     * @details Inferência de Flip-Flops. Quando shift_en é ativo, o dado mais antigo 
     * (posição KERNEL_SIZE-1) é descartado, e a nova amostra é inserida na posição 0.
     */
    always_ff @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            for (int i = 0; i < KERNEL_SIZE; i++) begin
                buffer[i] <= '0;
            end
        end else if (shift_en) begin
            // Desloca dados para posições mais antigas (direita)
            for (int i = KERNEL_SIZE-1; i > 0; i--) begin
                buffer[i] <= buffer[i-1];
            end
            // Insere amostra mais recente
            buffer[0] <= data_in;
        end
    end

    /**
     * @brief Lógica combinacional de roteamento para a saída.
     * @details Conecta diretamente os registradores físicos aos pinos de saída do módulo.
     */
    always_comb begin
        for (int i = 0; i < KERNEL_SIZE; i++) begin
            window_out[i] = buffer[i];
        end
    end

endmodule
