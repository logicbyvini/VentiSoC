`timescale 1ns / 1ps
`include "uvm_macros.svh"
import uvm_pkg::*;

class fc_env extends uvm_env;
    
    `uvm_component_utils(fc_env)

    // Agentes, Scoreboard e Collector
    fc_agent              #(16) agent_in;     // Entrada (já possui um monitor dentro dele)
    fc_slave_agent #(48) agent_out;
    fc_scoreboard         #(16, 48) scb;      // Scoreboard híbrido
    fc_coverage_collector       collector;    // Coletor para os covergroups (Removi o parâmetro #(16) se você não parametrizou a classe do collector)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    // ------------------------------------------------------------------------
    // BUILD PHASE
    // ------------------------------------------------------------------------
    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        
        // Factory Create
        agent_in  = fc_agent#(16)::type_id::create("agent_in", this);
        agent_out = fc_slave_agent#(48)::type_id::create("agent_out", this);
        scb       = fc_scoreboard#(16, 48)::type_id::create("scb", this);
        collector = fc_coverage_collector::type_id::create("collector", this);
    endfunction

    // ------------------------------------------------------------------------
    // CONNECT PHASE (Soldando os fios invisíveis do TLM)
    // ------------------------------------------------------------------------
    virtual function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        
        // 1. Conecta o Agente de Entrada na orelha do Scoreboard
        agent_in.agent_ap.connect(scb.item_in_export);
        
        // 2. Conecta o MESMO Agente de Entrada na orelha do Coverage Collector
        // (Isso é o multicast do UVM: um port alimenta dois subscribers!)
        agent_in.agent_ap.connect(collector.analysis_export);
        
        // 3. Conecta o Agente de Saída na orelha de saída do Scoreboard
        agent_out.agent_ap.connect(scb.item_out_export);

    endfunction

endclass
