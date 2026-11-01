`timescale 1ns / 1ps

/**
 * @file max_pooling_1d.sv
 * @brief Unidade de Subamostragem Espacial (Max Pooling 1D) com Interface AXI4-Stream.
 *
 * @details Este módulo implementa a camada de Max Pooling para redução de dimensionalidade
 * do Feature Map na CNN. Utiliza uma arquitetura serial (Folded) para minimizar área (PPA).
 * BUGFIX (Rev 2): Lógica de handshake AXI separada da máquina de estados sequencial 
 * para evitar sobrescrita de sinais (Race Condition) no mesmo ciclo de clock.
 *
 * @author Vinícius Eduardo Lopes da Silva / Residente em Microeletrônica
 */
module max_pooling_1d #(
    parameter int DATA_WIDTH = 16,  /**< Largura de banda transacional de entrada/saída (Q-Format). */
    parameter int POOL_SIZE  = 5    /**< Tamanho da janela de subamostragem (Decimation Factor). */
)(
    input  logic clk,               
    input  logic rst_n,             

    /* Interface AXI4-Stream Slave */
    input  logic signed [DATA_WIDTH-1:0] s_axis_tdata,  
    input  logic                         s_axis_tvalid, 
    output logic                         s_axis_tready, 

    /* Interface AXI4-Stream Master */
    output logic signed [DATA_WIDTH-1:0] m_axis_tdata,  
    output logic                         m_axis_tvalid, 
    input  logic                         m_axis_tready  
);

    // =========================================================================
    // SINAIS INTERNOS E REGISTRADORES
    // =========================================================================
    logic signed [DATA_WIDTH-1:0] max_reg;
    logic [$clog2(POOL_SIZE)-1:0] count;
    logic                         calc_ready;
    
    // =========================================================================
    // LÓGICA DE CONTROLE DE FLUXO (AXI Handshake Combinacional)
    // =========================================================================
    
    // Aceita dados se não terminou a conta, ou se terminou mas a saída já está sendo lida
    assign s_axis_tready = (count < POOL_SIZE) && (!calc_ready || m_axis_tready);

    // Saída válida apenas quando o cálculo da janela terminar
    assign m_axis_tvalid = calc_ready;
    assign m_axis_tdata  = max_reg;

    // =========================================================================
    // DATAPATH E FSM IMPLÍCITA CORRIGIDA (Zero Drops)
    // =========================================================================
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            max_reg       <= {1'b1, {(DATA_WIDTH-1){1'b0}}}; 
            count         <= '0;
            calc_ready    <= 1'b0;
        end else begin
            
            // 1. ESCOAMENTO (Saída para o Master)
            if (calc_ready && m_axis_tready) begin
                calc_ready <= 1'b0;
                max_reg    <= {1'b1, {(DATA_WIDTH-1){1'b0}}}; // Reseta para o menor valor possível
            end
            
            // 2. RECEPÇÃO (Sem o 'else if' destrutivo!)
            if (s_axis_tvalid && s_axis_tready) begin
                
                // Lógica Folded: Pega o dado novo. 
                // Obs: Se m_axis_tready esvaziou o max_reg logo acima, 
                // a atribuição abaixo sobrescreve e salva a 1ª amostra corretamente!
                if (count == '0) begin
                    max_reg <= s_axis_tdata; 
                end else if (s_axis_tdata > max_reg) begin
                    max_reg <= s_axis_tdata;
                end

                // Controle de Janela
                if (count == (POOL_SIZE - 1)) begin
                    calc_ready <= 1'b1; 
                    count      <= '0;
                end else begin
                    count <= count + 1'b1;
                end
            end
        end
    end
endmodule
