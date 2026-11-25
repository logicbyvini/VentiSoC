# =============================================================================
# pt_signoff.tcl - Signoff static timing analysis with PrimeTime (pt_shell)
#   Post-route netlist + FC-extracted SPEF (TLU+ based, BE-03), typical corner.
#   Setup, hold, recovery/removal, clock-gating checks, DRVs, power, SDF.
# =============================================================================
source [file dirname [info script]]/../common/setup.tcl
set STAGE sta
set PNR_OUT $OUT_DIR/pnr
set STA_OUT $OUT_DIR/sta
file mkdir $STA_OUT

set_host_options -max_cores 4
set power_enable_analysis true
set timing_remove_clock_reconvergence_pessimism true
set report_default_significant_digits 3

# ---- Libraries / design --------------------------------------------------------
set search_path [list . [file dirname $CELL_DB]]
set link_path   [list * $CELL_DB]
read_verilog $PNR_OUT/$DESIGN.pnr.v
current_design $DESIGN
link_design

# ---- Parasitics ---------------------------------------------------------------
read_parasitics -format spef -keep_capacitive_coupling $PNR_OUT/$DESIGN.nominal_25.spef
redirect -file [be_rpt $STAGE parasitics.rpt] {report_annotated_parasitics -check -list_not_annotated}

# ---- Constraints: golden SDC + post-CTS clocking ---------------------------------
read_sdc $SDC_FILE
set_propagated_clock [all_clocks]
set_clock_uncertainty -setup 0.20 [get_clocks clk]
set_clock_uncertainty -hold  0.05 [get_clocks clk]
remove_clock_transition [get_clocks clk]

update_timing -full

# ---- Checks -----------------------------------------------------------------------
redirect -file [be_rpt $STAGE check_timing.rpt]     {check_timing -verbose}
redirect -file [be_rpt $STAGE analysis_coverage.rpt] {report_analysis_coverage}
redirect -file [be_rpt $STAGE global_timing.rpt]    {report_global_timing}
redirect -file [be_rpt $STAGE qor.rpt]              {report_qor}
redirect -file [be_rpt $STAGE constraint_all_violators.rpt] {report_constraint -all_violators -verbose}
redirect -file [be_rpt $STAGE constraint_summary.rpt] {report_constraint}

# Register-to-register / I/O, setup and hold.
redirect -file [be_rpt $STAGE timing.setup.rpt] {report_timing -delay_type max -max_paths 20 -slack_lesser_than 1000 -nworst 1 -path_type full_clock_expanded -input_pins -nets -transition_time -capacitance}
redirect -file [be_rpt $STAGE timing.hold.rpt]  {report_timing -delay_type min -max_paths 20 -slack_lesser_than 1000 -nworst 1 -path_type full_clock_expanded -input_pins -nets -transition_time}
# Internal register-to-register worst path (MAC datapath).
redirect -file [be_rpt $STAGE timing.reg2reg.rpt] {report_timing -from [all_registers -clock_pins] -to [all_registers -data_pins] -delay_type max -max_paths 1 -slack_lesser_than 1000 -path_type full_clock_expanded -input_pins}
# Half-cycle input interface (Spec 3.1): falling-edge launch at the host.
redirect -file [be_rpt $STAGE timing.inputs.rpt]  {report_timing -from [get_ports {en valid_in data_in}] -delay_type max -max_paths 5 -slack_lesser_than 1000 -path_type full_clock_expanded}
redirect -file [be_rpt $STAGE timing.inputs.hold.rpt] {report_timing -from [get_ports {en valid_in data_in}] -delay_type min -max_paths 5 -slack_lesser_than 1000 -path_type full_clock_expanded}
redirect -file [be_rpt $STAGE timing.outputs.rpt] {report_timing -to [get_ports {valid_out pred_out busy}] -delay_type max -max_paths 5 -slack_lesser_than 1000 -path_type full_clock_expanded}
# Asynchronous reset release (recovery/removal through the synchronizer).
redirect -file [be_rpt $STAGE timing.recovery.rpt] {report_timing -to [get_pins -hier */RN] -delay_type max -max_paths 5 -slack_lesser_than 1000}
redirect -file [be_rpt $STAGE timing.removal.rpt]  {report_timing -to [get_pins -hier */RN] -delay_type min -max_paths 5 -slack_lesser_than 1000}
# Integrated clock-gating enable checks.
redirect -file [be_rpt $STAGE timing.clock_gating.rpt] {report_clock_gating_check -significant_digits 3}
redirect -file [be_rpt $STAGE clock_timing.rpt] {report_clock_timing -type summary}
redirect -file [be_rpt $STAGE clock_skew.rpt]   {report_clock_timing -type skew -nworst 5}

# ---- Power (vectorless, default toggle 0.1 / static probability 0.5) -----------
# Optimistic for this design: the window is processed in 24 ms every 25 s and
# the datapath clock is gated in IDLE (Spec 8.3); see doc for duty-cycle scaling.
set_switching_activity -toggle_rate 0.1 -base_clock clk -static_probability 0.5 [all_inputs]
redirect -file [be_rpt $STAGE power.rpt]       {report_power -hierarchy -levels 2}
redirect -file [be_rpt $STAGE power.summary.rpt] {report_power}

# ---- Outputs -------------------------------------------------------------------
write_sdf -version 3.0 -significant_digits 4 $STA_OUT/$DESIGN.sdf
save_session $WORK_DIR/pt_session

set wns_s [get_attribute [get_timing_paths -delay_type max] slack]
set wns_h [get_attribute [get_timing_paths -delay_type min] slack]
puts "PT_SIGNOFF setup_wns=$wns_s hold_wns=$wns_h"
exit
