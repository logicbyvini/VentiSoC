`timescale 1ns / 1ps
`include "uvm_macros.svh"
import uvm_pkg::*;

class fc_driver #(parameter int DATA_WIDTH = 16) extends uvm_driver #(fc_transaction #(DATA_WIDTH));
    `uvm_component_param_utils(fc_driver #(DATA_WIDTH))

    virtual axis_if #(DATA_WIDTH) vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual axis_if #(DATA_WIDTH))::get(this, "", "vif", vif)) begin
            `uvm_fatal("NO_VIF", "Interface Virtual nao encontrada para o Driver!")
        end
    endfunction

    virtual task run_phase(uvm_phase phase);
        // Inicialização limpa dos sinais
        vif.tdata  <= '0;
        vif.tvalid <= 1'b0;

        // Aguarda a liberação do Reset
        wait(vif.rst_n === 1'b1);
        @(posedge vif.clk);

        forever begin
            seq_item_port.get_next_item(req);

            // Injeta o delay configurado na sequence (se houver)
            if (req.delay_cycles > 0) begin
                vif.tvalid <= 1'b0;
                repeat(req.delay_cycles) @(posedge vif.clk);
            end

            // Coloca o dado no barramento
            vif.tdata  <= req.tdata;
            vif.tvalid <= 1'b1;

            // Aguarda o handshake: o DUT (cnn_top) aceitar o dado com tready == 1
            do begin
                @(posedge vif.clk);
            end while (vif.tready !== 1'b1);

            // Dado aceito! Desce o valid
            vif.tvalid <= 1'b0;
            vif.tdata  <= '0;

            seq_item_port.item_done();
        end
    endtask
endclass
