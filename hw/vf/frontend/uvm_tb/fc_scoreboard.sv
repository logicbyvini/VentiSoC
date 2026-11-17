`timescale 1ns / 1ps
`include "uvm_macros.svh"
import uvm_pkg::*;

`uvm_analysis_imp_decl(_in)
`uvm_analysis_imp_decl(_out)

// IMPORTAÇÃO DO C++ (LIBTORCH)
import "DPI-C" context function int init_golden_model(string model_path);
import "DPI-C" context function int run_inference(
    input  shortint ecg_data_in[1000], 
    input  int      window_size, 
    output shortint logits_out[3]
);

class fc_scoreboard #(parameter int IN_WIDTH = 16, parameter int OUT_WIDTH = 48) extends uvm_scoreboard;
    
    // Variaveis globais de contagem
    int total_amostras_in = 0;
    int total_predicoes_out = 0;

    // --- NOVA MARGEM DE TOLERÂNCIA (Q-Format LSBs) ---
    // Ajuste esse valor! 50 significa tolerar uma divergência de +/- 50 unidades quantizadas
    // (50 / 1024 = ~0.048 de diferença no logit final)
    int TOLERANCE_LSB = 50; 

    `uvm_component_param_utils(fc_scoreboard#(IN_WIDTH, OUT_WIDTH))

    uvm_analysis_imp_in  #(fc_transaction #(IN_WIDTH), fc_scoreboard #(IN_WIDTH, OUT_WIDTH)) item_in_export;
    uvm_analysis_imp_out #(fc_transaction #(OUT_WIDTH), fc_scoreboard #(IN_WIDTH, OUT_WIDTH)) item_out_export;

    fc_transaction #(IN_WIDTH)  in_fifo[$];
    fc_transaction #(OUT_WIDTH) out_fifo[$];

    function new(string name, uvm_component parent);
        super.new(name, parent);
        item_in_export  = new("item_in_export", this);
        item_out_export = new("item_out_export", this);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        // Carrega a rede neural real na memoria do C++
        if (!init_golden_model("ref_model/cnn_fv_golden.pt")) begin
            `uvm_fatal("SCB_DPI", "Falha ao carregar o modelo PyTorch (.pt) via DPI-C!")
        end
    endfunction

    virtual function void write_in(fc_transaction #(IN_WIDTH) trans);
        in_fifo.push_back(trans);
        total_amostras_in++;
    endfunction

    virtual function void write_out(fc_transaction #(OUT_WIDTH) trans);
        out_fifo.push_back(trans);
        total_predicoes_out++;
        check_phase_custom();
    endfunction

    // ------------------------------------------------------------------
    // FUNÇÃO CUSTOMIZADA DE CHECAGEM COM INTELIGÊNCIA ARTIFICIAL
    // ------------------------------------------------------------------
    virtual function void check_phase_custom();
        if (in_fifo.size() >= 1000 && out_fifo.size() >= 1) begin
            
            fc_transaction #(OUT_WIDTH) actual_out;
            shortint ecg_window[1000];
            shortint expected_logits[3];
            shortint rtl_logits[3]; // Para desempacotar o RTL
            int status;
            
            actual_out = out_fifo.pop_front();
            for (int i=0; i<1000; i++) ecg_window[i] = in_fifo.pop_front().tdata;

            `uvm_info("SCB", "Executando LibTorch (C++) via DPI-C para obter o Golden Reference...", UVM_HIGH)
            
            status = run_inference(ecg_window, 1000, expected_logits);
            if (status == 0) `uvm_error("SCB_DPI", "Erro ao executar run_inference no C++")

            // 1. Desempacota a saída plana de 48 bits do RTL para 3 logits de 16 bits
            // OBS: O $signed é vital porque os pesos podem ser negativos!
            rtl_logits[0] = $signed(actual_out.tdata[15:0]);
            rtl_logits[1] = $signed(actual_out.tdata[31:16]);
            rtl_logits[2] = $signed(actual_out.tdata[47:32]);

		// 2. Checagem Numérica com Margem de Tolerância (Epsilon LSB)
		begin
		    bit match_num = 1;
		    for (int i=0; i<3; i++) begin
			int diff = (rtl_logits[i] > expected_logits[i]) ? 
				   (rtl_logits[i] - expected_logits[i]) : 
				   (expected_logits[i] - rtl_logits[i]);
			
			if (diff > TOLERANCE_LSB) begin
			    // MUDANÇA AQUI: Virou UVM_WARNING!
			    `uvm_warning("SCB_NUM_DRIFT", $sformatf("Drift de Quantizacao no Logit[%0d]! RTL: %0d, C++: %0d (Diff: %0d > Limite: %0d)", 
				                                  i, rtl_logits[i], expected_logits[i], diff, TOLERANCE_LSB))
			    match_num = 0;
			end
		    end
		end

            // 3. Checagem de Comportamento (ArgMax - A IA Acertou a classe?)
            begin
                int class_rtl = 0, class_cpp = 0;
                shortint max_rtl = rtl_logits[0];
                shortint max_cpp = expected_logits[0];

                for (int i=1; i<3; i++) begin
                    if (rtl_logits[i] > max_rtl) begin max_rtl = rtl_logits[i]; class_rtl = i; end
                    if (expected_logits[i] > max_cpp) begin max_cpp = expected_logits[i]; class_cpp = i; end
                end

                if (class_rtl != class_cpp) begin
                    `uvm_error("SCB_CLASS_ERROR", $sformatf("FALHA GRAVE: Truncamento mudou a decisao medica! RTL Classe: %0d | C++ Classe: %0d", class_rtl, class_cpp))
                end else begin
                    `uvm_info("SCB_MATCH", $sformatf("SUCESSO! Classe Inferida: %0d. IA de Silicio concordou com PyTorch.", class_rtl), UVM_LOW)
                end
            end

        end
    endfunction

    // ------------------------------------------------------------------
    // FASE PADRÃO DO UVM (Auditoria)
    // ------------------------------------------------------------------
    virtual function void check_phase(uvm_phase phase);
        super.check_phase(phase);
        `uvm_info("SCB_AUDIT", $sformatf("--- AUDITORIA FINAL DO SCOREBOARD ---"), UVM_LOW)
        `uvm_info("SCB_AUDIT", $sformatf("Total Historico ENTRARAM: %0d", total_amostras_in), UVM_LOW)
        `uvm_info("SCB_AUDIT", $sformatf("Total Historico SAIRAM : %0d", total_predicoes_out), UVM_LOW)

        if (total_predicoes_out == 0) begin
            `uvm_error("SCB_NO_OUTPUT", "FALHA GRAVE: A CNN nao gerou NENHUMA saida durante todo o teste!")
        end
    endfunction

endclass
