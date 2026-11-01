`timescale 1ns / 1ps
`include "uvm_macros.svh"
import uvm_pkg::*;

class fc_agent #(parameter int DATA_WIDTH = 16) extends uvm_agent;
    
    `uvm_component_param_utils(fc_agent #(DATA_WIDTH))

    // Componentes filhos
    uvm_sequencer #(fc_transaction #(DATA_WIDTH)) sequencer;
    fc_driver     #(DATA_WIDTH)                   driver;
    fc_monitor    #(DATA_WIDTH)                   monitor;

    // Objeto de configuração
    fc_agent_config #(DATA_WIDTH) cfg;

    // Porta TLM para o Environment (Passa os dados do monitor para fora)
    uvm_analysis_port #(fc_transaction #(DATA_WIDTH)) agent_ap;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        agent_ap = new("agent_ap", this);
    endfunction

    // ------------------------------------------------------------------------
    // BUILD PHASE
    // ------------------------------------------------------------------------
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        // O Agente pega a SUA maleta de configuração no Config DB
        if (!uvm_config_db #(fc_agent_config #(DATA_WIDTH))::get(this, "", "fc_agent_config", cfg)) begin
            `uvm_fatal("AGENT_CFG", "Falha ao obter fc_agent_config do uvm_config_db!")
        end

        // 1. O Monitor SEMPRE é criado (seja ativo ou passivo)
        monitor = fc_monitor#(DATA_WIDTH)::type_id::create("monitor", this);
        
        // Passa a interface do objeto de configuração para o banco de dados interno do monitor
        uvm_config_db#(virtual axis_if #(DATA_WIDTH))::set(this, "monitor", "vif", cfg.vif);

        // 2. Cria Driver e Sequencer APENAS se for um Agente ATIVO
        if (cfg.is_active == UVM_ACTIVE) begin
            sequencer = uvm_sequencer#(fc_transaction #(DATA_WIDTH))::type_id::create("sequencer", this);
            driver    = fc_driver#(DATA_WIDTH)::type_id::create("driver", this);
            
            // Passa a interface para o Driver
            uvm_config_db#(virtual axis_if #(DATA_WIDTH))::set(this, "driver", "vif", cfg.vif);
        end
    endfunction

    // ------------------------------------------------------------------------
    // CONNECT PHASE (Faz a ligação dos fios virtuais / TLM)
    // ------------------------------------------------------------------------
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);

        // Conecta a saída do monitor à saída geral do agente
        monitor.item_collected_port.connect(this.agent_ap);

        // Se for ativo, liga a tomada do Driver (Export) no Sequencer (Port)
        if (cfg.is_active == UVM_ACTIVE) begin
            driver.seq_item_port.connect(sequencer.seq_item_export);
        end
    endfunction

endclass
