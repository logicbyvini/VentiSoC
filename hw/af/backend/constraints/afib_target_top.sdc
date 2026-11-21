# =============================================================================
# afib_target_top.sdc - Timing constraints of the AFIB_ASIC accelerator
# Spec references: Table 1 (pins), 3.1 (interface timing), 8.1 (10 MHz),
# 8.2 (reset), 8.3 (inferred clock gating).
# Units follow the library: ns, fF (NangateOpenCellLibrary_typical).
# =============================================================================

# ---- Clock -------------------------------------------------------------------
# 10 MHz system clock sourced by the host (Spec 8.1). The datapath clock clk_dp
# is produced by the integrated clock-gating cell u_dp_cg/u_icg (CLKGATETST_X1);
# the clock propagates through the ICG, so no generated clock is declared and
# the tool performs the clock-gating setup/hold check on its E pin.
set CLK_PERIOD 100.0
create_clock -name clk -period $CLK_PERIOD [get_ports clk]

# Pre-CTS budgets (overridden by propagated clocks after CTS).
set_clock_uncertainty -setup 0.50 [get_clocks clk]
set_clock_uncertainty -hold  0.10 [get_clocks clk]
set_clock_transition 0.20 [get_clocks clk]

# ---- Inputs (Spec 3.1) -------------------------------------------------------
# The host launches en / valid_in / data_in on the FALLING edge of clk and the
# ASIC captures them on the rising edge: half a period (50 ns) of margin.
# Host clock-to-output + board: 10 ns max, 1 ns min, referenced to the fall.
set DATA_INPUTS [get_ports {en valid_in data_in}]
set_input_delay -clock clk -clock_fall -max 10.0 $DATA_INPUTS
set_input_delay -clock clk -clock_fall -min  1.0 $DATA_INPUTS

# rst_n: asynchronous assertion, synchronous release through the 2-flop
# synchronizer rst_sync_q (Spec 8.2). rst_n reaches only the asynchronous clear
# of the two synchronizer flops, so it is not timed. The internal synchronized
# reset rst_core_n remains fully timed (recovery/removal on ~950 flops).
set_input_delay -clock clk 0.0 [get_ports rst_n]
set_false_path -from [get_ports rst_n]

# Input drive strength: a 2x buffer as stand-in for the input pad driver.
set_driving_cell -lib_cell BUF_X2 -pin Z [get_ports {en valid_in data_in rst_n}]

# ---- Outputs (Spec 3.1) ------------------------------------------------------
# valid_out / pred_out / busy are driven directly by rising-edge flops. The host
# samples them on its next falling edge: model a 5 ns host setup time relative
# to the falling edge (worst case of "next falling or rising edge").
set DATA_OUTPUTS [get_ports {valid_out pred_out busy}]
set_output_delay -clock clk -clock_fall -max 5.0 $DATA_OUTPUTS
set_output_delay -clock clk -clock_fall -min 0.0 $DATA_OUTPUTS
set_load 20.0 $DATA_OUTPUTS

# ---- Design rules ------------------------------------------------------------
set_max_transition 0.50 [current_design]
set_max_fanout     24   [current_design]
