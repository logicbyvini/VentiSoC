`timescale 1ns / 1ps
`include "uvm_macros.svh"
import uvm_pkg::*;

class fc_slave_agent #(parameter int DATA_WIDTH = 48) extends uvm_agent;
    `uvm_component_param_utils(fc_slave_agent #(DATA_WIDTH))

    // CORREÇÃO: Faltava instanciar o sequencer no Slave Agent!
    uvm_sequencer #(fc_transaction #(DATA_WIDTH)) sequencer;
    fc_slave_driver #(DATA_WIDTH) driver;
    fc_monitor      #(DATA_WIDTH) monitor;
    fc_agent_config #(DATA_WIDTH) cfg;

    uvm_analysis_port #(fc_transaction #(DATA_WIDTH)) agent_ap;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        agent_ap = new("agent_ap", this);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db #(fc_agent_config #(DATA_WIDTH))::get(this, "", "fc_agent_config", cfg)) begin
            `uvm_fatal("AGENT_CFG", "Falha ao obter config para o Slave Agent!")
        end

        monitor = fc_monitor#(DATA_WIDTH)::type_id::create("monitor", this);
        uvm_config_db#(virtual axis_if #(DATA_WIDTH))::set(this, "monitor", "vif", cfg.vif);

        if (cfg.is_active == UVM_ACTIVE) begin
            // CORREÇÃO: Construindo o sequencer e o driver
            sequencer = uvm_sequencer#(fc_transaction #(DATA_WIDTH))::type_id::create("sequencer", this);
            driver = fc_slave_driver#(DATA_WIDTH)::type_id::create("driver", this);
            uvm_config_db#(virtual axis_if #(DATA_WIDTH))::set(this, "driver", "vif", cfg.vif);
        end
    endfunction

    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        monitor.item_collected_port.connect(this.agent_ap);
        
        // CORREÇÃO: Ligando a porta do Driver no Export do Sequencer
        if (cfg.is_active == UVM_ACTIVE) begin
            driver.seq_item_port.connect(sequencer.seq_item_export);
        end
    endfunction
endclass
