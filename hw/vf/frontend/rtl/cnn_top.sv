`default_nettype none // Diretiva mandatória de linting para supressão de fios implícitos.
`timescale 1ns / 1ps

/**
 * @file cnn_top.sv
 * @brief Top-Level Structural Integration da Convolutional Neural Network (CNN) 1D.
 * 
 * @details Este módulo realiza a integração estrutural hierárquica do acelerador de inferência 
 * de ECG. A topologia é implementada através de instanciações parametrizáveis e blocos `generate`, 
 * expandindo o mapeamento de características em 3 estágios espaciais (1->6->12->19 canais), 
 * seguido de serialização temporal e classificação densa.
 * 
 * @note Os parâmetros de pesos e biases são estaticamente importados via package (`weights_pkg`).
 * 
 * @author Vinícius Eduardo Lopes da Silva / Residente em Microeletrônica
 */
module cnn_top #(
    parameter int DATA_WIDTH   = 16, /**< Largura transacional Q-Format (Q6.10). */
    parameter int ACCUM_WIDTH  = 37, /**< Largura do acumulador MAC para prevenção de overflow. */
    parameter int NUM_CLASSES  = 3   /**< Dimensionalidade do vetor Flat de classificação de saída. */
)(
    input  wire logic clk,   /**< Sinal de clock global. */
    input  wire logic rst_n, /**< Sinal de reset assíncrono global (ativo em baixo). */

    /* Interface AXI4-Stream Slave (Entrada Unidimensional - Canal ECG) */
    input  wire logic [DATA_WIDTH-1:0] s_axis_tdata,
    input  wire logic                  s_axis_tvalid,
    output      logic                  s_axis_tready,

    /* Interface AXI4-Stream Master (Vetor de Inferência - Classes) */
    output logic [(NUM_CLASSES*DATA_WIDTH)-1:0] m_axis_tdata,
    output logic                                m_axis_tvalid,
    input  wire logic                           m_axis_tready
);

    // DEPENDÊNCIAS DE PACOTE (WEIGHTS & BIASES)
    import weights_pkg::*; 

    // DATAPATH: BARRAMENTOS DE INTERCONEXÃO DE CANAIS (PIPELINE)
    /* Layer 1: 6 Canais de Características */
    logic [(6*ACCUM_WIDTH)-1:0] c1_acc; logic c1_acc_v, c1_acc_r;
    logic [(6*DATA_WIDTH)-1:0]  c1_bn;  logic c1_bn_v,  c1_bn_r;
    logic [(6*DATA_WIDTH)-1:0]  c1_max; logic c1_max_v, c1_max_r;

    /* Layer 2: 12 Canais de Características */
    logic [(12*ACCUM_WIDTH)-1:0] c2_acc; logic c2_acc_v, c2_acc_r;
    logic [(12*DATA_WIDTH)-1:0]  c2_bn;  logic c2_bn_v,  c2_bn_r;
    logic [(12*DATA_WIDTH)-1:0]  c2_max; logic c2_max_v, c2_max_r;

    /* Layer 3: 19 Canais de Características */
    logic [(19*ACCUM_WIDTH)-1:0] c3_acc; logic c3_acc_v, c3_acc_r;
    logic [(19*DATA_WIDTH)-1:0]  c3_bn;  logic c3_bn_v,  c3_bn_r;
    logic [(19*DATA_WIDTH)-1:0]  c3_avg; logic c3_avg_v, c3_avg_r;

    // HANDSHAKE RESOLUTION LÓGICA (VETORES DUMMY)
    /* Sincronização condicional entre MAC (Single-Channel) e BN/Pool (Multi-Channel) */
    logic [5:0]  l1_bn_s_ready, l1_bn_m_valid, l1_pool_s_ready, l1_pool_m_valid;
    assign c1_acc_r = l1_bn_s_ready[0];
    assign c1_bn_v  = l1_bn_m_valid[0];
    assign c1_bn_r  = l1_pool_s_ready[0];
    assign c1_max_v = l1_pool_m_valid[0];

    logic [11:0] l2_bn_s_ready, l2_bn_m_valid, l2_pool_s_ready, l2_pool_m_valid;
    assign c2_acc_r = l2_bn_s_ready[0];
    assign c2_bn_v  = l2_bn_m_valid[0];
    assign c2_bn_r  = l2_pool_s_ready[0];
    assign c2_max_v = l2_pool_m_valid[0];

    logic [18:0] l3_bn_s_ready, l3_bn_m_valid, l3_pool_s_ready, l3_pool_m_valid;
    assign c3_acc_r = l3_bn_s_ready[0];
    assign c3_bn_v  = l3_bn_m_valid[0];
    assign c3_bn_r  = l3_pool_s_ready[0];
    assign c3_avg_v = l3_pool_m_valid[0];

    // INSTANCIAÇÃO ESTRUTURAL (DATAFLOW TOPOLOGY)
    
    // ESTÁGIO 1: CONVOLUÇÃO & SUBAMOSTRAGEM (1 -> 6 CANAIS)
    conv_layer #(.IN_CHANNELS(1), .OUT_CHANNELS(6), .KERNEL_SIZE(11)) u_conv1 (
        .clk(clk), .rst_n(rst_n), 
        .s_axis_tdata(s_axis_tdata), .s_axis_tvalid(s_axis_tvalid), .s_axis_tready(s_axis_tready),
        .m_axis_tdata(c1_acc), .m_axis_tvalid(c1_acc_v), .m_axis_tready(c1_acc_r), 
        .weights(W_CONV1)
    );

    generate
        for(genvar i1=0; i1<6; i1++) begin : gen_layer1_bn_pool
            folded_batchnorm_relu u_bn1 (
                .clk(clk), .rst_n(rst_n), 
                .s_axis_tdata(c1_acc[i1*ACCUM_WIDTH +: ACCUM_WIDTH]), .s_axis_tvalid(c1_acc_v), .s_axis_tready(l1_bn_s_ready[i1]),
                .m_axis_tdata(c1_bn[i1*DATA_WIDTH +: DATA_WIDTH]),    .m_axis_tvalid(l1_bn_m_valid[i1]), .m_axis_tready(c1_bn_r),
                .w_bn(W_BN1[i1]), .b_bn(B_BN1[i1])
            );
            max_pooling_1d #(.POOL_SIZE(5)) u_max1 (
                .clk(clk), .rst_n(rst_n),
                .s_axis_tdata(c1_bn[i1*DATA_WIDTH +: DATA_WIDTH]),  .s_axis_tvalid(c1_bn_v), .s_axis_tready(l1_pool_s_ready[i1]),
                .m_axis_tdata(c1_max[i1*DATA_WIDTH +: DATA_WIDTH]), .m_axis_tvalid(l1_pool_m_valid[i1]), .m_axis_tready(c1_max_r)
            );
        end
    endgenerate

    // ESTÁGIO 2: CONVOLUÇÃO & SUBAMOSTRAGEM (6 -> 12 CANAIS)
    conv_layer #(.IN_CHANNELS(6), .OUT_CHANNELS(12), .KERNEL_SIZE(7)) u_conv2 (
        .clk(clk), .rst_n(rst_n), 
        .s_axis_tdata(c1_max), .s_axis_tvalid(c1_max_v), .s_axis_tready(c1_max_r),
        .m_axis_tdata(c2_acc), .m_axis_tvalid(c2_acc_v), .m_axis_tready(c2_acc_r), 
        .weights(W_CONV2)
    );

    generate
        for(genvar i2=0; i2<12; i2++) begin : gen_layer2_bn_pool
            folded_batchnorm_relu u_bn2 (
                .clk(clk), .rst_n(rst_n), 
                .s_axis_tdata(c2_acc[i2*ACCUM_WIDTH +: ACCUM_WIDTH]), .s_axis_tvalid(c2_acc_v), .s_axis_tready(l2_bn_s_ready[i2]),
                .m_axis_tdata(c2_bn[i2*DATA_WIDTH +: DATA_WIDTH]),    .m_axis_tvalid(l2_bn_m_valid[i2]), .m_axis_tready(c2_bn_r),
                .w_bn(W_BN2[i2]), .b_bn(B_BN2[i2])
            );
            max_pooling_1d #(.POOL_SIZE(5)) u_max2 (
                .clk(clk), .rst_n(rst_n),
                .s_axis_tdata(c2_bn[i2*DATA_WIDTH +: DATA_WIDTH]),  .s_axis_tvalid(c2_bn_v), .s_axis_tready(l2_pool_s_ready[i2]),
                .m_axis_tdata(c2_max[i2*DATA_WIDTH +: DATA_WIDTH]), .m_axis_tvalid(l2_pool_m_valid[i2]), .m_axis_tready(c2_max_r)
            );
        end
    endgenerate

    // ESTÁGIO 3: CONVOLUÇÃO & AVERAGE POOLING (12 -> 19 CANAIS)
    conv_layer #(.IN_CHANNELS(12), .OUT_CHANNELS(19), .KERNEL_SIZE(5)) u_conv3 (
        .clk(clk), .rst_n(rst_n), 
        .s_axis_tdata(c2_max), .s_axis_tvalid(c2_max_v), .s_axis_tready(c2_max_r),
        .m_axis_tdata(c3_acc), .m_axis_tvalid(c3_acc_v), .m_axis_tready(c3_acc_r), 
        .weights(W_CONV3)
    );

    generate
        for(genvar i3=0; i3<19; i3++) begin : gen_layer3_bn_pool
            folded_batchnorm_relu u_bn3 (
                .clk(clk), .rst_n(rst_n), 
                .s_axis_tdata(c3_acc[i3*ACCUM_WIDTH +: ACCUM_WIDTH]), .s_axis_tvalid(c3_acc_v), .s_axis_tready(l3_bn_s_ready[i3]),
                .m_axis_tdata(c3_bn[i3*DATA_WIDTH +: DATA_WIDTH]),    .m_axis_tvalid(l3_bn_m_valid[i3]), .m_axis_tready(c3_bn_r),
                .w_bn(W_BN3[i3]), .b_bn(B_BN3[i3])
            );
            average_pooling_1d #(.POOL_SIZE(40)) u_avg (
                .clk(clk), .rst_n(rst_n),
                .s_axis_tdata(c3_bn[i3*DATA_WIDTH +: DATA_WIDTH]),  .s_axis_tvalid(c3_bn_v), .s_axis_tready(l3_pool_s_ready[i3]),
                .m_axis_tdata(c3_avg[i3*DATA_WIDTH +: DATA_WIDTH]), .m_axis_tvalid(l3_pool_m_valid[i3]), .m_axis_tready(c3_avg_r),
                .reciprocal_val(16'd25)
            );
        end
    endgenerate
    
    // CONVERSÃO DE DOMÍNIO PARALELO-SERIAL
    logic [DATA_WIDTH-1:0] serial_data; logic serial_valid, serial_ready;

    axis_parallel_to_serial #(.DATA_WIDTH(DATA_WIDTH), .NUM_FEATURES(19)) u_p2s (
        .clk(clk), .rst_n(rst_n),
        .s_axis_tdata(c3_avg), .s_axis_tvalid(c3_avg_v), .s_axis_tready(c3_avg_r),
        .m_axis_tdata(serial_data), .m_axis_tvalid(serial_valid), .m_axis_tready(serial_ready)
    );

    // CAMADA DENSA (CLASSIFICAÇÃO)
    fully_connected_layer u_fc (
        .clk(clk), .rst_n(rst_n),
        .s_axis_tdata(serial_data), .s_axis_tvalid(serial_valid), .s_axis_tready(serial_ready),
        .m_axis_tdata(m_axis_tdata), .m_axis_tvalid(m_axis_tvalid), .m_axis_tready(m_axis_tready),
        .weight_matrix(W_FC), .bias_array(B_FC)
    );

endmodule
`default_nettype wire
