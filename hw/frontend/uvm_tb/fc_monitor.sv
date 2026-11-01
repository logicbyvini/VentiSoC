`timescale 1ns / 1ps
`include "uvm_macros.svh"
import uvm_pkg::*;

// Certifique-se de que o fc_transaction foi compilado antes deste arquivo!

class fc_monitor #(parameter int DATA_WIDTH = 16) extends uvm_monitor;
    
    // Sem ponto e vírgula, correto!
    `uvm_component_param_utils(fc_monitor#(DATA_WIDTH))

    virtual axis_if #(DATA_WIDTH) vif;
    uvm_analysis_port #(fc_transaction #(DATA_WIDTH)) item_collected_port;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        item_collected_port = new("item_collected_port", this);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual axis_if #(DATA_WIDTH))::get(this, "", "vif", vif)) begin
            `uvm_fatal("NO_VIF", {"Interface Virtual nao encontrada para: ", get_full_name()})
        end
    endfunction

    task run_phase(uvm_phase phase);
        // A declaração da variável deve ficar no topo da task!
        fc_transaction #(DATA_WIDTH) trans;
        
        forever begin
            // Sincroniza com a borda de subida do clock
            @(posedge vif.clk);
            
            // Se ocorreu o handshake (Master enviou e Slave aceitou)
            if (vif.tvalid === 1'b1 && vif.tready === 1'b1) begin
                trans = fc_transaction#(DATA_WIDTH)::type_id::create("trans");
                trans.tdata = vif.tdata; // Captura o dado
                
                // Envia para o Scoreboard / Coverage collector
                item_collected_port.write(trans);
                
                `uvm_info("MONITOR", $sformatf("Dado AXI coletado: 0x%0h", trans.tdata), UVM_HIGH)
            end
        end
    endtask

endclass
