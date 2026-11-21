# =============================================================================
# run_cosim.tcl - full-SoC co-simulation in xsim (soc_top + firmware image)
#   vivado -mode batch -source scripts/run_cosim.tcl [-tclargs quick|full|uart115k]
# The firmware detects the simulation via NEORV32 SYSINFO (SOC[31]) and only then
# reads the testbench straps (sim/tb_soc.sv); on the board it always runs all 32
# windows at 115200 baud and ignores the switches.
#   quick    (default): first 4 windows (incl. both 06995 windows), UART 1 Mbaud
#   full     : all 32 windows, UART 1 Mbaud (long run, about 3 h)
#   uart115k : 1 window, UART 115200 baud = the exact UART path of the board
# Reference wall times (Vivado 2023.2, local): see reports/README_reports.md.
# Uses a throw-away project in build/cs only to drive xsim (launch_simulation),
# which behaves the same on Windows and Linux. Exit code 0 = PASS, 1 = FAIL.
# Notes:
#  - SYNTHESIS is defined for the core: xsim does not support its
#    "default disable iff" SVA (XSIM 43-3980); the assertions are covered by
#    the VCS UVM regression of the core (reports/).
#  - The UART output is decoded by sim/tb_soc.sv and written to
#    reports/cosim_uart0_<mode>.log (copy of the xsim run directory file).
# =============================================================================
set root [file normalize [file join [file dirname [info script]] ..]]
source [file join $root scripts sources.tcl]

set mode quick
if {[llength $argv] > 0} { set mode [lindex $argv 0] }
switch -- $mode {
  full     { set sw_def {SIM_FULL=1 SIM_UART115K=0}; set tmo 600 }
  uart115k { set sw_def {SIM_FULL=0 SIM_UART115K=1}; set tmo 150 }
  quick    { set sw_def {SIM_FULL=0 SIM_UART115K=0}; set tmo 150 }
  default  { puts "COSIM: unknown mode '$mode' (quick | full | uart115k)"; exit 1 }
}

# Status file read by run_all.bat (does not rely on the vivado.bat exit code).
file mkdir [file join $root reports]
set status_file [file join $root reports cosim_status.txt]
proc write_status {f v} { set fh [open $f w]; puts $fh $v; close $fh }
write_status $status_file FAIL

set pdir [file join $root build cs]
file delete -force $pdir
create_project -force cs $pdir -part $PART
set_property target_language Verilog [current_project]

set nv [neorv32_files $root]
add_files -norecurse $nv
set_property library neorv32 [get_files $nv]
add_files -norecurse [file join $root rtl soc_top.vhd]
add_files -norecurse [afib_sv_files $root]
add_files -norecurse [afib_v_files $root]
set_property file_type SystemVerilog [get_files [afib_sv_files $root]]
add_files -fileset sim_1 -norecurse [file join $root sim tb_soc.sv]
set_property file_type SystemVerilog [get_files [file join $root sim tb_soc.sv]]

foreach fs {sources_1 sim_1} {
  set_property include_dirs [list [file join $root rtl afib]] [get_filesets $fs]
}
set_property verilog_define [concat SYNTHESIS $AFIB_DEFINES $sw_def TIMEOUT_MS=$tmo] [get_filesets sim_1]
set_property top soc_top [get_filesets sources_1]
set_property top tb_soc [get_filesets sim_1]
set_property top_lib xil_defaultlib [get_filesets sim_1]
set_property -name {xsim.elaborate.debug_level} -value {off} -objects [get_filesets sim_1]
set_property -name {xsim.simulate.runtime} -value {all} -objects [get_filesets sim_1]
set_property -name {xsim.simulate.log_all_signals} -value {false} -objects [get_filesets sim_1]
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1

puts "COSIM: mode $mode, defines [get_property verilog_define [get_filesets sim_1]]"
set t0 [clock seconds]
if {[catch {launch_simulation -simset sim_1 -mode behavioral} err]} {
  puts "COSIM: launch_simulation failed: $err"
  write_status $status_file FAIL
  exit 1
}
catch {close_sim -force}
set dt [expr {[clock seconds] - $t0}]

set rundir [file join $pdir cs.sim sim_1 behav xsim]
file mkdir [file join $root reports]
set ok 0
if {[file exists [file join $rundir uart0_log.txt]]} {
  file copy -force [file join $rundir uart0_log.txt] [file join $root reports cosim_uart0_$mode.log]
}
if {[file exists [file join $rundir simulate.log]]} {
  file copy -force [file join $rundir simulate.log] [file join $root reports cosim_simulate_$mode.log]
  set fh [open [file join $rundir simulate.log] r]
  set log [read $fh]
  close $fh
  if {[string first "COSIM PASS" $log] >= 0} { set ok 1 }
}
puts "COSIM: wall time ${dt} s, UART log reports/cosim_uart0_$mode.log"
if {$ok} {
  puts "COSIM RESULT: PASS"
  write_status $status_file PASS
  exit 0
} else {
  puts "COSIM RESULT: FAIL (see reports/cosim_simulate_$mode.log)"
  write_status $status_file FAIL
  exit 1
}
