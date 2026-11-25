# =============================================================================
# build.tcl - non-project implementation flow of soc_top for the Basys 3
#   vivado -mode batch -source scripts/build.tcl
# read sources -> synth_design -> opt/place/phys_opt/route -> reports -> bitstream
# Outputs: build/impl/soc_top.bit and reports/{utilization,timing}_*.rpt
# Exit code 1 if setup or hold timing is not met (the bitstream is not written).
# Clock: 100 MHz board clock -> MMCM -> 50 MHz (the accelerator core does not
# close 100 MHz on Artix-7 -1; FPGA prototype limitation, not of the ASIC spec).
# =============================================================================
set root [file normalize [file join [file dirname [info script]] ..]]
source [file join $root scripts sources.tcl]
set out [file join $root build impl]
set rpt [file join $root reports]
file mkdir $out
file mkdir $rpt
# Status file read by run_all.bat (does not rely on the vivado.bat exit code):
# FAIL until the bitstream has been written.
set status_file [file join $rpt build_status.txt]
proc write_status {f v} { set fh [open $f w]; puts $fh $v; close $fh }
write_status $status_file FAIL

set_part $PART
read_vhdl -library neorv32 [neorv32_files $root]
read_vhdl [file join $root rtl soc_top.vhd]
read_verilog -sv [afib_sv_files $root]
read_verilog [afib_v_files $root]
read_xdc [file join $root constraints basys3.xdc]

synth_design -top soc_top -part $PART -include_dirs [list [file join $root rtl afib]] \
             -verilog_define $AFIB_DEFINES
write_checkpoint -force [file join $out post_synth.dcp]
report_utilization -file [file join $rpt utilization_synth.rpt]

opt_design
place_design
phys_opt_design
route_design
write_checkpoint -force [file join $out post_route.dcp]

report_utilization -file [file join $rpt utilization_impl.rpt]
report_utilization -hierarchical -hierarchical_depth 2 -file [file join $rpt utilization_hier.rpt]
report_timing_summary -max_paths 10 -report_unconstrained -file [file join $rpt timing_summary.rpt]
report_clock_utilization -file [file join $rpt clock_utilization.rpt]
report_drc -file [file join $rpt drc.rpt]
report_methodology -file [file join $rpt methodology.rpt]

set wns [get_property SLACK [get_timing_paths -max_paths 1 -nworst 1 -setup]]
set whs [get_property SLACK [get_timing_paths -max_paths 1 -nworst 1 -hold]]
puts "BUILD: WNS = $wns ns, WHS = $whs ns"
if {$wns eq "" || $whs eq "" || $wns < 0 || $whs < 0} {
  puts "BUILD RESULT: FAIL (timing not met, see reports/timing_summary.rpt)"
  exit 1
}

write_bitstream -force [file join $out soc_top.bit]
write_status $status_file PASS
puts "BUILD RESULT: PASS -> build/impl/soc_top.bit"
