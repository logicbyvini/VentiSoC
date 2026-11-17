`timescale 1ns / 1ps
`include "uvm_macros.svh"
import uvm_pkg::*;

class fc_slave_seq #(parameter int DATA_WIDTH = 48) extends uvm_sequence #(fc_transaction #(DATA_WIDTH));
    `uvm_object_param_utils(fc_slave_seq #(DATA_WIDTH))

    function new(string name = "fc_slave_seq");
        super.new(name);
    endfunction

    virtual task body();
        // CORREÇÃO: Usar o nome 'trans' para não dar conflito com o 'req' nativo do UVM
        fc_transaction #(DATA_WIDTH) trans;
        
        `uvm_info("SLV_SEQ", "Iniciando injecao de Backpressure (tready randomico)", UVM_LOW)
        
        forever begin
            trans = fc_transaction#(DATA_WIDTH)::type_id::create("trans");
            
            start_item(trans);
            
            if (!trans.randomize() with { 
                delay_cycles dist { 0 := 60, [1:5] := 30, [6:20] := 10 }; 
            }) begin
                `uvm_fatal("SLV_SEQ", "Falha ao randomizar item do slave")
            end
            
            finish_item(trans);
        end
    endtask
endclass
