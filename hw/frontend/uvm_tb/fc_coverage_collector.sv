`timescale 1ns / 1ps
`include "uvm_macros.svh"
import uvm_pkg::*;

class fc_coverage_collector extends uvm_subscriber #(fc_transaction #(16));
    `uvm_component_utils(fc_coverage_collector)

    // O nosso transaction que será amostrado (enviado pelo Monitor)
    fc_transaction #(16) tr;

    // DEFINIÇÃO DO COVERGROUP
    covergroup cg_ecg_stimulus;
        option.per_instance = 1;
        
        // Cobre todos os cenários baseado EXCLUSIVAMENTE nos dados físicos (tdata)
        cp_physical_data: coverpoint tr.tdata {
            
            // ==========================================
            // CENÁRIO 5: Injeção de Zeros
            // ==========================================
            bins inj_zero      = {16'h0000};
            
            // ==========================================
            // CENÁRIO 4: Toggle / Checkerboard
            // ==========================================
            bins toggle_aaaa   = {16'hAAAA};
            bins toggle_5555   = {16'h5555};
            bins toggle_ffff   = {16'hFFFF};

            // ==========================================
            // CENÁRIO 2: Extremos de Stress (Guard Bits)
            // ==========================================
            bins extremo_pos   = {16'h7FFF}; // Máximo Positivo
            bins extremo_neg   = {16'h8000}; // Máximo Negativo

            // ==========================================
            // CENÁRIO 3: Corte da ReLU
            // ==========================================
            // Garante que uma massa grande de dados negativos aleatórios passou
            // (Excluímos os valores específicos acima para não dar overlap de bin)
            bins relu_cut_1    = {[16'h8001 : 16'hA999]};
            bins relu_cut_2    = {[16'hAAAB : 16'hFFFE]}; 

            // ==========================================
            // CENÁRIO 1: Fluxo Normal de ECG
            // ==========================================
            // Representa os valores "saudáveis" da faixa de Q-Format
            bins normal_pos    = {[16'h0001 : 16'h1FFF]};
            bins normal_neg    = {[16'hE000 : 16'hFFFE]};
        }
    endgroup

    function new(string name, uvm_component parent);
        super.new(name, parent);
        cg_ecg_stimulus = new(); // Instancia o covergroup
    endfunction

    // Método obrigatório do subscriber (recebe os dados do Monitor)
    virtual function void write(fc_transaction #(16) t);
        tr = t;
        cg_ecg_stimulus.sample(); // Dispara o "clique da foto" na cobertura
    endfunction
    
endclass
