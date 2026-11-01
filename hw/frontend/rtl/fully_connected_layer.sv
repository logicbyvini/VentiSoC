`timescale 1ns / 1ps

/**
  * @file fully_connected_layer.sv
  * @brief Camada Totalmente Conectada (Dense Layer) para classificação final de ECG.
  * 
  * @details Este módulo atua como o classificador final da CNN. Ele recebe 19
  * features sequenciais da camada de Average Pooling, multiplica por uma matriz de pesos
  * pré-treinada (3 classes x 19 features), acumula os resultados e soma o bias.
  * A saída é um barramento achatado (Flat Vector) de 48 bits disponibilizando
  * os Logits das 3 classes simultaneamente para o processador host.
  * 
  * @author [Vinícius Eduardo Lopes da Silva]
  * @date [19/09/2026] 
  */

module fully_connected_layer #(
    parameter int DATA_WIDTH = 16,   /**< Largura do dado (Formato Q6.10). */
    parameter int WEIGHT_WIDTH = 16, /**< Largura dos pesos sinápticos. */
    parameter int ACCUM_WIDTH = 37,  /**< Acumulador com 5 bits de guarda para MACs seguros. */
    parameter int NUM_FEATURES = 19, /**< Quantidade de características da subamostragem (Time steps). */
    parameter int NUM_CLASSES = 3    /**< Quantidade de classes de saída (Ex: Normal, AFib, Ruído). */
)(
    input  logic clk,
    input  logic rst_n,

    /* Interface AXI4-Stream Slave (Recebe as Features) */
    input  logic signed [DATA_WIDTH-1:0] s_axis_tdata,
    input  logic                         s_axis_tvalid,
    output logic                         s_axis_tready,

    /* Interface AXI4-Stream Master (Envia os 3 Logits paralelamente) */
    output logic [(NUM_CLASSES*DATA_WIDTH)-1:0] m_axis_tdata,
    output logic                                m_axis_tvalid,
    input  logic                                m_axis_tready,

    /* Pesos e Bias (Memórias/ROMs inferidas) */
    input  logic signed [WEIGHT_WIDTH-1:0] weight_matrix [0:NUM_CLASSES-1][0:NUM_FEATURES-1],
    input  logic signed [WEIGHT_WIDTH-1:0] bias_array    [0:NUM_CLASSES-1]
);

    /** @brief Registradores de acumulação para cada classe (MAC units paralelas). */
    logic signed [ACCUM_WIDTH-1:0] accum_regs [0:NUM_CLASSES-1];

    /** @brief Contador/Índice da feature atual recebida (Log2 de 19 = 5 bits). */
    logic [$clog2(NUM_FEATURES)-1:0] feature_idx;

    /** @brief Controle de fluxo (Skid buffer logic). Ocupado apenas se a saída não puder escoar. */
    assign s_axis_tready = !m_axis_tvalid || m_axis_tready;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            feature_idx   <= '0;
            m_axis_tvalid <= 1'b0;
            m_axis_tdata  <= '0;
            for (int i = 0; i < NUM_CLASSES; i++) begin
                accum_regs[i] <= '0;
            end
        end else if (s_axis_tvalid && s_axis_tready) begin
            
            // Loop Desdobrado: Instancia fisicamente NUM_CLASSES (3) multiplicadores trabalhando em paralelo
            for (int i = 0; i < NUM_CLASSES; i++) begin
                if (feature_idx == 0) begin
                    accum_regs[i] <= s_axis_tdata * weight_matrix[i][feature_idx];
                end else begin
                    accum_regs[i] <= accum_regs[i] + (s_axis_tdata * weight_matrix[i][feature_idx]);
                end
            end

            // Se processou a última feature, finaliza o cálculo e disponibiliza na saída
            if (feature_idx == NUM_FEATURES - 1) begin
                feature_idx   <= '0; 
                m_axis_tvalid <= 1'b1;
                
                for (int i = 0; i < NUM_CLASSES; i++) begin
                    logic signed [ACCUM_WIDTH-1:0] full_mac_q20;
                    logic signed [DATA_WIDTH-1:0]  truncated_mac_q10;
                    logic signed [DATA_WIDTH:0]    final_logit_q10; // 1 bit extra para evitar overflow na soma final
                    
                    // 1. Calcula o MAC final em Q.20 (20 bits fracionários)
                    full_mac_q20 = accum_regs[i] + (s_axis_tdata * weight_matrix[i][feature_idx]);
                    
                    // 2. Arredonda o MAC de volta para Q.10 (Descarta os 10 bits LSB e soma o bit 9 para Rounding)
                    truncated_mac_q10 = full_mac_q20[DATA_WIDTH+9 : 10] + full_mac_q20[9];

                    // 3. AGORA SIM! Soma o MAC (Q.10) com o Bias (Q.10)
                    final_logit_q10 = truncated_mac_q10 + bias_array[i];
                    
                    // 4. Mapeia para o barramento de saída (Pegando apenas os 16 bits)
                    m_axis_tdata[(i*DATA_WIDTH) +: DATA_WIDTH] <= final_logit_q10[DATA_WIDTH-1:0];
                end
            end else begin
                feature_idx   <= feature_idx + 1'b1;
                m_axis_tvalid <= 1'b0; 
            end
            
        end else if (m_axis_tready && m_axis_tvalid) begin
            m_axis_tvalid <= 1'b0; // Limpa o valid assim que o host consumiu a saída
        end
    end

endmodule
