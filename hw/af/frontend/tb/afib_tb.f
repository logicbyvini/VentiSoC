// =============================================================================
// afib_tb.f - UVM testbench of afib_target_top (vPlan Rev. 2.0)
// Paths are relative to hw/af/frontend (the Makefile directory).
// =============================================================================
+incdir+./rtl
+incdir+./tb
+incdir+./tb/agent
+incdir+./tb/env
+incdir+./tb/seq
+incdir+./tb/test

// ---- RTL (package first) ----------------------------------------------------
./rtl/afib_pkg.sv
./rtl/afib_clock_gate.sv
./rtl/shift_reg.sv
./rtl/fsm.sv
./rtl/folded_mac.sv
./rtl/out_reg.sv
./rtl/afib_target_top.sv

// ---- Reference model M2 (DPI-C imports) --------------------------------------
./afib_export_ext/afib_ref_pkg.sv

// ---- Interfaces and bind module ----------------------------------------------
./tb/afib_if.sv
./tb/afib_probe_if.sv
./tb/afib_dv_bind.sv

// ---- UVM packages --------------------------------------------------------------
./tb/agent/afib_agent_pkg.sv
./tb/env/afib_env_pkg.sv
./tb/test/afib_test_pkg.sv

// ---- Top -------------------------------------------------------------------------
./tb/tb_afib_top.sv
