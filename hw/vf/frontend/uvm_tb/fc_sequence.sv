`timescale 1ns / 1ps
`include "uvm_macros.svh"
import uvm_pkg::*;

class fc_master_seq extends uvm_sequence #(fc_transaction #(16));
    `uvm_object_utils(fc_master_seq)

    function new(string name = "fc_master_seq");
        super.new(name);
    endfunction

virtual task body();
        `uvm_info("SEQ", "=== INICIANDO MASTER SEQUENCE (CDV) ===", UVM_LOW)

        // 1. ECG Normal (Aumentado para garantir janelas completas!)
        `uvm_info("SEQ", "-> Disparando TEST_NORMAL", UVM_LOW)
        repeat(2000) begin // <<-- Aumentado de 500 para 2000
            req = fc_transaction#(16)::type_id::create("req");
            start_item(req);
            if (!req.randomize() with { scenario == TEST_NORMAL; }) begin
                `uvm_fatal("SEQ_ERR", "Falha ao randomizar TEST_NORMAL")
            end
            finish_item(req);
        end

        // 2. Ataque na ReLU
        `uvm_info("SEQ", "-> Disparando TEST_BN_03_RELU", UVM_LOW)
        repeat(500) begin  // <<-- Aumentado de 100 para 500
            req = fc_transaction#(16)::type_id::create("req");
            start_item(req);
            if (!req.randomize() with { scenario == TEST_BN_03_RELU; }) begin
                `uvm_fatal("SEQ_ERR", "Falha ao randomizar TEST_BN_03_RELU")
            end
            finish_item(req);
        end

        // 3. Stress de Máximos
        `uvm_info("SEQ", "-> Disparando TEST_PE_05_MAX", UVM_LOW)
        repeat(500) begin  // <<-- Aumentado de 100 para 500
            req = fc_transaction#(16)::type_id::create("req");
            start_item(req);
            if (!req.randomize() with { scenario == TEST_PE_05_MAX; delay_cycles > 5; }) begin
                `uvm_fatal("SEQ_ERR", "Falha ao randomizar TEST_PE_05_MAX")
            end
            finish_item(req);
        end

        // 4. Ataque Toggle
        `uvm_info("SEQ", "-> Disparando TEST_FC_05_TOGGLE", UVM_LOW)
        repeat(1000) begin // <<-- Aumentado de 200 para 1000
            req = fc_transaction#(16)::type_id::create("req");
            start_item(req);
            if (!req.randomize() with { scenario == TEST_FC_05_TOGGLE; delay_cycles == 0; }) begin
                `uvm_fatal("SEQ_ERR", "Falha ao randomizar TEST_FC_05_TOGGLE")
            end
            finish_item(req);
        end

	// 5. Injeção de Zeros
        `uvm_info("SEQ", "-> Disparando TEST_ZERO_IDLE", UVM_LOW)
        repeat(100) begin
            req = fc_transaction#(16)::type_id::create("req");
            start_item(req);
            if (!req.randomize() with { scenario == TEST_ZERO_IDLE; }) begin
                `uvm_fatal("SEQ_ERR", "Falha ao randomizar TEST_ZERO_IDLE")
            end
            finish_item(req);
        end

        `uvm_info("SEQ", "=== MASTER SEQUENCE FINALIZADA ===", UVM_LOW)
    endtask

endclass
