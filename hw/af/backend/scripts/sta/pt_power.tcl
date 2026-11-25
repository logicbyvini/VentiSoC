# =============================================================================
# pt_power.tcl - Activity-based power analysis (PrimeTime / PrimePower)
#   Post-route netlist + SPEF + SAIF recorded by the GLS over one complete
#   inference window (1500 samples, ~24 ms at 10 MHz, Spec 6.5).
# =============================================================================
source [file dirname [info script]]/../common/setup.tcl
set STAGE power
set PNR_OUT $OUT_DIR/pnr
set SAIF $WORK_DIR/run_gls/afib_window.saif

set power_enable_analysis true
set power_analysis_mode averaged
set search_path [list . [file dirname $CELL_DB]]
set link_path   [list * $CELL_DB]
read_verilog $PNR_OUT/$DESIGN.pnr.v
current_design $DESIGN
link_design
read_parasitics -format spef $PNR_OUT/$DESIGN.nominal_25.spef
read_sdc $SDC_FILE
set_propagated_clock [all_clocks]

read_saif -strip_path tb_gls/dut $SAIF
redirect -file [be_rpt $STAGE saif_annotation.rpt] {report_switching_activity -list_not_annotated}
update_power
redirect -file [be_rpt $STAGE power.window.rpt]      {report_power}
redirect -file [be_rpt $STAGE power.window.hier.rpt] {report_power -hierarchy -levels 2}
redirect -file [be_rpt $STAGE power.window.clock.rpt] {report_power -groups {clock_network register combinational sequential}}

set p [get_attribute [current_design] total_power]
set l [get_attribute [current_design] leakage_power]
puts "PT_POWER window_avg_total_W=$p leakage_W=$l"
exit
