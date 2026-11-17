`timescale 1ns / 1ps
import uvm_pkg::*;
`include "uvm_macros.svh"

// Caso precise incluir os pacotes do seu RTL ou de testes, coloque os `include aqui
// `include "weights_pkg.sv"
// `include "fc_test_base.sv" (e os outros arquivos que você mandou)

module tb_top;

    // =========================================================================
    // 1. GERAÇÃO DE CLOCK E RESET (A correção definitiva está aqui)
    // =========================================================================
    logic clk;
    logic rst_n;

    // Clock de 100MHz (Período 10ns)
    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    // Sequência de Reset Assíncrono (Acorda o DUT e as FSMs!)
    initial begin
        rst_n = 1'b0;      // Inicia o sistema travado em Reset
        #100;              // Segura por 100ns 
        rst_n = 1'b1;      // LIBERA O RESET e deixa a simulação rodar
    end

    // =========================================================================
    // 2. INSTANCIAÇÃO DAS INTERFACES AXI (Passando o clock e o reset corrigido)
    // =========================================================================
    axis_if #(16) axi_in_if  (.clk(clk), .rst_n(rst_n));
    axis_if #(48) axi_out_if (.clk(clk), .rst_n(rst_n));

    // =========================================================================
    // 3. INSTANCIAÇÃO DO RTL (DUT - cnn_top)
    // =========================================================================
    cnn_top #(
        .DATA_WIDTH(16),
        .ACCUM_WIDTH(37),
        .NUM_CLASSES(3)
    ) dut (
        .clk          (clk),
        .rst_n        (rst_n),           // Fio do reset firmemente conectado!

        // Canal de Entrada (ECG)
        .s_axis_tdata (axi_in_if.tdata),
        .s_axis_tvalid(axi_in_if.tvalid),
        .s_axis_tready(axi_in_if.tready),

        // Canal de Saída (Logits/Classes)
        .m_axis_tdata (axi_out_if.tdata),
        .m_axis_tvalid(axi_out_if.tvalid),
        .m_axis_tready(axi_out_if.tready)
    );

    // =========================================================================
    // 4. INICIALIZAÇÃO UVM E BANCO DE DADOS
    // =========================================================================
    initial begin
        // Passando as interfaces virtuais EXATAMENTE com os nomes que o 
        // seu 'fc_base_test' exige nas linhas 26 e 30 do código que você mandou.
        uvm_config_db#(virtual axis_if #(16))::set(null, "uvm_test_top", "vif_in", axi_in_if);
        uvm_config_db#(virtual axis_if #(48))::set(null, "uvm_test_top", "vif_out", axi_out_if);
        
        // Inicia o UVM rodando o teste que você criou
        run_test("fc_base_test");
    end

    // =========================================================================
    // 5. GERAÇÃO DE ONDAS (Opcional, mas útil para debugar no Xcelium/SimVision)
    // =========================================================================
    initial begin
        $dumpfile("sim_waves.vcd");
        $dumpvars(0, tb_top);
    end
// =========================================================================
    // 6. TELEMETRIA E DEBUG (Variáveis no escopo do módulo!)
    // =========================================================================
    int c1_in_cnt   = 0;
    int fc_out_cnt  = 0;

    initial begin
        fork
            // 1. Contador de Amostras Entrando no DUT
            forever @(posedge clk) begin
                if (rst_n && dut.s_axis_tvalid && dut.s_axis_tready) begin
                    c1_in_cnt++;
                    if (c1_in_cnt % 500 == 0)
                        $display("[TELEMETRY @ %0t ps] L1 Input Handshakes: %0d", $time, c1_in_cnt);
                end
            end

            // 2. Contador de Inferências Completas Saindo do DUT
            forever @(posedge clk) begin
                if (rst_n && dut.m_axis_tvalid && dut.m_axis_tready) begin
                    fc_out_cnt++;
                    $display("[TELEMETRY @ %0t ps] *** INFERÊNCIA COMPLETA #%0d NA SAÍDA ***", $time, fc_out_cnt);
                end
            end
        join
    end

    // Imprime o resumo quando a simulação acaba (pelo UVM drop_objection)
    final begin
        $display("\n=======================================================");
        $display("           RESUMO DO FLUXO DO PIPELINE               ");
        $display("=======================================================");
        $display("Entradas (s_axis)    : %0d", c1_in_cnt);
        $display("Saídas AXI Top (FC)  : %0d (Esperado: %0d inferências)", fc_out_cnt, c1_in_cnt / 1000);
        $display("=======================================================\n");
    end
endmodule
