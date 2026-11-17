`timescale 1ns / 1ps
`include "uvm_macros.svh"
import uvm_pkg::*;

class fc_base_test extends uvm_test;
    
    `uvm_component_utils(fc_base_test)

    fc_env env;
    fc_agent_config #(16) cfg_in;
    fc_agent_config #(48) cfg_out;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        
        env     = fc_env::type_id::create("env", this);
        cfg_in  = fc_agent_config#(16)::type_id::create("cfg_in");
        cfg_out = fc_agent_config#(48)::type_id::create("cfg_out");

        cfg_in.is_active = UVM_ACTIVE;
        if (!uvm_config_db#(virtual axis_if #(16))::get(this, "", "vif_in", cfg_in.vif))
            `uvm_fatal("TEST", "Nao encontrou vif_in no tb_top!")
            
        cfg_out.is_active = UVM_ACTIVE;
        if (!uvm_config_db#(virtual axis_if #(48))::get(this, "", "vif_out", cfg_out.vif))
            `uvm_fatal("TEST", "Nao encontrou vif_out no tb_top!")

        uvm_config_db#(fc_agent_config #(16))::set(this, "env.agent_in", "fc_agent_config", cfg_in);
        uvm_config_db#(fc_agent_config #(48))::set(this, "env.agent_out", "fc_agent_config", cfg_out);
    endfunction

    virtual task run_phase(uvm_phase phase);
        fc_master_seq      seq_in;
        fc_slave_seq #(48) seq_out; // Instancia a sequence do Slave

        seq_in  = fc_master_seq::type_id::create("seq_in");
        seq_out = fc_slave_seq#(48)::type_id::create("seq_out");

	phase.phase_done.set_drain_time(this, 10000ns); // Dá 2.000 ciclos para esvaziar o pipeline
        phase.raise_objection(this);
        
        #50ns;
        
        // Roda a sequence do Slave em background apontando DIRETO pro sequencer de saída
        fork
            seq_out.start(env.agent_out.sequencer); 
        join_none

        // Inicia a injeção de dados apontando DIRETO pro sequencer de entrada
        seq_in.start(env.agent_in.sequencer);
        
        phase.drop_objection(this);
    endtask

endclass
