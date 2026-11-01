`timescale 1ns / 1ps

module conv1d_top #(
    parameter int DATA_WIDTH   = 16,
    parameter int WEIGHT_WIDTH = 16,
    parameter int ACCUM_WIDTH  = 37,
    parameter int KERNEL_SIZE  = 11
)(
    input  logic clk,
    input  logic rst_n,

    // Interface de Entrada (AXI4-Stream Slave)
    input  logic signed [DATA_WIDTH-1:0] s_axis_tdata,
    input  logic                         s_axis_tvalid,
    output logic                         s_axis_tready,

    // Interface de Saída (AXI4-Stream Master)
    output logic signed [ACCUM_WIDTH-1:0] m_axis_tdata,
    output logic                          m_axis_tvalid,
    input  logic                          m_axis_tready,

    // Array com os pesos da camada (alimentado por registradores/ROM externa)
    input  logic signed [WEIGHT_WIDTH-1:0] kernel_weights [0:KERNEL_SIZE-1]
);

    // --- Sinais Internos de Controle (FSM -> Datapath) ---
    logic shift_en;
    logic window_full;
    logic mac_start;
    logic mac_clear;
    logic [$clog2(KERNEL_SIZE)-1:0] weight_idx;

    // --- Sinais Internos de Dados ---
    logic signed [DATA_WIDTH-1:0]   window_data [0:KERNEL_SIZE-1];
    logic signed [DATA_WIDTH-1:0]   selected_data;
    logic signed [WEIGHT_WIDTH-1:0] selected_weight;

    // =========================================================================
    // 1. Instanciação da Máquina de Estados (FSM)
    // =========================================================================
    conv1d_fsm #(
        .KERNEL_SIZE(KERNEL_SIZE)
    ) u_fsm (
        .clk             (clk),
        .rst_n           (rst_n),
        .data_valid_in   (s_axis_tvalid),
        .data_ready_out  (s_axis_tready),
        .window_full     (window_full),
        .shift_en        (shift_en),
        .mac_start       (mac_start),
        .mac_clear       (mac_clear),
        .weight_idx      (weight_idx),
        .result_valid    (m_axis_tvalid),
        .next_layer_ready(m_axis_tready)
    );

    // =========================================================================
    // 2. Instanciação do Sliding Window Buffer
    // =========================================================================
    sliding_window_buffer #(
        .DATA_WIDTH (DATA_WIDTH),
        .KERNEL_SIZE(KERNEL_SIZE)
    ) u_buffer (
        .clk        (clk),
        .rst_n      (rst_n),
        .shift_en   (shift_en),
        .data_in    (s_axis_tdata),
        .window_out (window_data),
        .window_full(window_full) // Flag de preenchimento da janela
    );

    // =========================================================================
    // 3. Multiplexadores de Seleção de Operandos
    // =========================================================================
    // Seleciona a amostra do buffer e o peso atual com base no índice da FSM
    always_comb begin
        selected_data   = window_data[weight_idx];
        selected_weight = kernel_weights[weight_idx];
    end

    // =========================================================================
    // 4. Instanciação do Processing Element (MAC)
    // =========================================================================
    processing_element #(
        .DATA_WIDTH  (DATA_WIDTH),
        .WEIGHT_WIDTH(WEIGHT_WIDTH),
        .ACCUM_WIDTH (ACCUM_WIDTH)
    ) u_pe (
        .clk        (clk),
        .rst_n      (rst_n),
        .start_mac  (mac_start),
        .clear_acc  (mac_clear),
        .data_in    (selected_data),
        .weight_in  (selected_weight),
        .accum_out  (m_axis_tdata)
    );

endmodule
