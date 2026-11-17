`timescale 1ns / 1ps

/**
 * @file axis_parallel_to_serial.sv
 * @brief Serializador de Barramento com Interface AXI4-Stream.
 * 
 * @details Converte uma palavra paralela proveniente da última camada convolucional
 * em um fluxo serial de dados segmentados. Projetado para resolver problemas de 
 * congestionamento de roteamento (routing congestion) e sincronização de domínio temporal 
 * anterior à camada Fully Connected.
 * 
 * @author Vinícius Eduardo Lopes da Silva / Residente em Microeletrônica
 */
module axis_parallel_to_serial #(
    parameter int DATA_WIDTH   = 16, /**< Largura de banda de cada palavra (Feature) */
    parameter int NUM_FEATURES = 19  /**< Quantidade de features mapeadas no barramento de entrada */
)(
    input  logic clk,
    input  logic rst_n,

    // Interface Slave AXI4-Stream (Recepção Paralela)
    input  logic [(DATA_WIDTH * NUM_FEATURES)-1:0] s_axis_tdata,
    input  logic                                   s_axis_tvalid,
    output logic                                   s_axis_tready,

    // Interface Master AXI4-Stream (Transmissão Serial)
    output logic [DATA_WIDTH-1:0]                  m_axis_tdata,
    output logic                                   m_axis_tvalid,
    input  logic                                   m_axis_tready
);

    // =========================================================================
    // SINAIS INTERNOS E REGISTRADORES
    // =========================================================================
    logic [(DATA_WIDTH * NUM_FEATURES)-1:0] shift_reg; 
    logic [$clog2(NUM_FEATURES):0]          features_sent_count;
    
    typedef enum logic {
        IDLE    = 1'b0, 
        SENDING = 1'b1
    } state_t;
    
    state_t state;

    // =========================================================================
    // LÓGICA COMBINACIONAL (Atribuição Contínua de Saídas)
    // =========================================================================
    assign s_axis_tready = (state == IDLE);
    assign m_axis_tvalid = (state == SENDING);
    assign m_axis_tdata  = shift_reg[DATA_WIDTH-1:0];

    // =========================================================================
    // LÓGICA SEQUENCIAL (FSM e Datapath)
    // =========================================================================
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state               <= IDLE;
            shift_reg           <= '0;
            features_sent_count <= '0;
        end else begin
            case (state)
                IDLE: begin
                    if (s_axis_tvalid && s_axis_tready) begin
                        shift_reg           <= s_axis_tdata; 
                        features_sent_count <= '0;
                        state               <= SENDING;
                    end
                end

                SENDING: begin
                    if (m_axis_tready) begin                         
                        if (features_sent_count == (NUM_FEATURES - 1)) begin
                            state <= IDLE;
                        end else begin
                            shift_reg           <= shift_reg >> DATA_WIDTH; 
                            features_sent_count <= features_sent_count + 1'b1;
                        end
                    end
                end

                default: begin
                    state <= IDLE;
                end
            endcase
        end
    end

endmodule
