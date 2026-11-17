`timescale 1ns / 1ps
import uvm_pkg::*;
`include "uvm_macros.svh"

interface axis_if #(parameter int DATA_WIDTH = 16) (
    input logic clk,
    input logic rst_n
);

    // Sinais limpos como logic (sem clocking blocks brigando por direção)
    logic [DATA_WIDTH-1:0] tdata;
    logic                  tvalid;
    logic                  tready;

    // SYSTEMVERILOG ASSERTIONS (SVAs mantidas intactas)

    property p_no_x_z;
        @(posedge clk) disable iff (!rst_n)
        (!$isunknown(tvalid)) && (!$isunknown(tready));
    endproperty

    assert property (p_no_x_z) else 
        `uvm_error("SVA_AXI_ERR", "Violacao: tvalid ou tready estao com valor X ou Z!")

    property p_valid_stable;
        @(posedge clk) disable iff (!rst_n)
        (tvalid && !tready) |=> tvalid;
    endproperty

    assert property (p_valid_stable) else 
        `uvm_error("SVA_AXI_ERR", "Violacao: tvalid caiu antes do tready aceitar o dado!")

    property p_data_stable;
        @(posedge clk) disable iff (!rst_n)
        (tvalid && !tready) |=> $stable(tdata);
    endproperty

    assert property (p_data_stable) else 
        `uvm_error("SVA_AXI_ERR", "Violacao: tdata mudou enquanto aguardava o tready!")

endinterface
