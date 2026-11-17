`timescale 1ns / 1ps
`include "uvm_macros.svh"
import uvm_pkg::*;

// Knoobs para mapear os testes do Testplan
typedef enum {
    TEST_NORMAL,       // Fluxo normal de dados (ECG padrão)
    TEST_PE_05_MAX,    // Extremos Positivos/Negativos (Stress de Guard Bits)
    TEST_BN_03_RELU,   // Forçar valores negativos para testar o corte da ReLU
    TEST_FC_05_TOGGLE, // Padrão Checkerboard (0xAAAA / 0x5555)
    TEST_ZERO_IDLE     // Injeção de Zeros
} test_scenario_e;

class fc_transaction #(parameter int DATA_WIDTH = 16) extends uvm_sequence_item;
    
    rand bit [DATA_WIDTH-1:0] tdata;
    rand int                  delay_cycles; 
    
    // Variável de controle do cenário
    rand test_scenario_e      scenario;

    `uvm_object_param_utils_begin(fc_transaction #(DATA_WIDTH))
        `uvm_field_int(tdata, UVM_ALL_ON | UVM_HEX)
        `uvm_field_int(delay_cycles, UVM_ALL_ON | UVM_DEC)
        `uvm_field_enum(test_scenario_e, scenario, UVM_ALL_ON)
    `uvm_object_utils_end

    // =====================================================================
    // CONSTRAINTS: A alma do Coverage-Driven Verification (CDV)
    // =====================================================================
    
    // Constraint 1: Atrasos para testar backpressure na entrada
    constraint c_delay {
        delay_cycles dist { 0 := 70, [1:3] := 20, [4:10] := 10 }; 
    }

    // Constraint 2: Direciona o tdata com base no cenário escolhido!
    constraint c_scenario_data {
        if (scenario == TEST_PE_05_MAX) {
            // Extremos (0x7FFF ou 0x8000)
            tdata inside { 16'h7FFF, 16'h8000 };
        }
        else if (scenario == TEST_BN_03_RELU) {
            // Apenas valores negativos (Bit 15 é 1)
            tdata[15] == 1'b1;
        }
        else if (scenario == TEST_FC_05_TOGGLE) {
            // Checkerboards para forçar Toggle
            tdata inside { 16'hAAAA, 16'h5555, 16'hFFFF, 16'h0000 };
        }
        else if (scenario == TEST_ZERO_IDLE) {
            tdata == 16'h0000;
        }
	else { // TEST_NORMAL
            // Faixa de ECG normal sem estourar limites
            tdata inside { [0 : 8191], [57344 : 65535] }; 
        }
    }

    function new(string name = "fc_transaction");
        super.new(name);
    endfunction

endclass
