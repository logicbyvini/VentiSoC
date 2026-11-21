// =============================================================================
// Copyright (c) 2026 VentiSoC Project
// SPDX-License-Identifier: Apache-2.0
// =============================================================================
// Module: afib_axis_top
//   Verilog-2001 shell around <afib_axis_wrapper> (SystemVerilog) so that the
//   accelerator can be packaged as IP / used as a module in IP Integrator,
//   which does not accept a SystemVerilog top. Ports follow the AXI4-Stream
//   naming convention so that IP Packager infers s_axis / m_axis and aclk /
//   aresetn automatically.
// =============================================================================
`timescale 1ns / 1ps
module afib_axis_top (
  input  wire        aclk,
  input  wire        aresetn,
  input  wire [31:0] s_axis_tdata,
  input  wire        s_axis_tvalid,
  input  wire        s_axis_tlast,
  output wire        s_axis_tready,
  output wire [31:0] m_axis_tdata,
  output wire        m_axis_tvalid,
  output wire        m_axis_tlast,
  input  wire        m_axis_tready
);

  afib_axis_wrapper u_wrapper (
    .aclk          (aclk),
    .aresetn       (aresetn),
    .s_axis_tdata  (s_axis_tdata),
    .s_axis_tvalid (s_axis_tvalid),
    .s_axis_tlast  (s_axis_tlast),
    .s_axis_tready (s_axis_tready),
    .m_axis_tdata  (m_axis_tdata),
    .m_axis_tvalid (m_axis_tvalid),
    .m_axis_tlast  (m_axis_tlast),
    .m_axis_tready (m_axis_tready)
  );

endmodule
