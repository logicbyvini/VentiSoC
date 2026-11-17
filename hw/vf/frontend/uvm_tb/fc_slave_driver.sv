`timescale 1ns / 1ps
`include "uvm_macros.svh"
import uvm_pkg::*;

class fc_slave_driver #(parameter int DATA_WIDTH = 48) extends uvm_driver #(fc_transaction #(DATA_WIDTH));
    `uvm_component_param_utils(fc_slave_driver #(DATA_WIDTH))

    virtual axis_if #(DATA_WIDTH) vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual axis_if #(DATA_WIDTH))::get(this, "", "vif", vif)) begin
            `uvm_fatal("NO_VIF", "Interface Virtual nao encontrada para o Slave Driver!")
        end
    endfunction

    virtual task run_phase(uvm_phase phase);
        // 1. Estado de Reset Seguro (Esperar reset ser liberado)
        vif.tready <= 1'b0;
        wait (vif.rst_n === 1'b1);
        @(posedge vif.clk);

        // 2. Loop Principal
        forever begin
            // Pede a próxima instrução para a Sequence (que decide se há backpressure)
            seq_item_port.get_next_item(req);
            
            // Aplica Delay (Backpressure / tready em ZERO)
            if (req.delay_cycles > 0) begin
                vif.tready <= 1'b0;
                repeat(req.delay_cycles) @(posedge vif.clk);
            end

            // Levanta o tready sinalizando que o Slave quer consumir o dado
            vif.tready <= 1'b1;
            
            // Aguarda o DUT (Master) levantar o tvalid para completar o handshake
            do begin
                @(posedge vif.clk);
            end while (vif.tvalid !== 1'b1);
            
            // Handshake concluído! Abaixa o tready momentaneamente (se a sequence exigir depois)
            // e avisa a sequence que finalizou.
            seq_item_port.item_done();
        end
    endtask
endclass
