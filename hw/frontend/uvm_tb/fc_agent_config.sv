`timescale 1ns / 1ps
`include "uvm_macros.svh"
import uvm_pkg::*;

class fc_agent_config #(parameter int DATA_WIDTH = 16) extends uvm_object;
    
    // Registro na Factory
    `uvm_object_param_utils(fc_agent_config #(DATA_WIDTH))

    // A interface virtual do AXI-Stream
    virtual axis_if #(DATA_WIDTH) vif;

    // Enum nativo do UVM: UVM_ACTIVE (tem driver) ou UVM_PASSIVE (só monitor)
    uvm_active_passive_enum is_active = UVM_ACTIVE;

    // Flag para habilitar/desabilitar a coleta de cobertura neste agente
    bit has_coverage = 1;

    function new(string name = "fc_agent_config");
        super.new(name);
    endfunction

endclass
