# =============================================================================
# program.tcl - program the Basys 3 over USB-JTAG through the local hw_server
#   vivado -mode batch -source scripts/program.tcl
# Volatile programming (SRAM); the design is lost at power-off.
# =============================================================================
set root [file normalize [file join [file dirname [info script]] ..]]
set bit [file join $root build impl soc_top.bit]
if {![file exists $bit]} {
  puts "PROGRAM: $bit not found, run scripts/build.tcl first"
  exit 1
}
open_hw_manager
connect_hw_server
set tgts [get_hw_targets]
if {[llength $tgts] == 0} {
  puts "PROGRAM: no JTAG target found (board connected and powered? cable driver installed?)"
  exit 1
}
current_hw_target [lindex $tgts 0]
open_hw_target
set dev [lindex [get_hw_devices xc7a35t*] 0]
if {$dev eq ""} {
  puts "PROGRAM: no xc7a35t device on [lindex $tgts 0]"
  exit 1
}
current_hw_device $dev
refresh_hw_device -update_hw_probes false $dev
set_property PROBES.FILE {} $dev
set_property PROGRAM.FILE $bit $dev
program_hw_devices $dev
refresh_hw_device $dev
puts "PROGRAM: done ([get_property PART $dev]). Open the serial terminal at 115200 8N1 and press btnC."
close_hw_target
disconnect_hw_server
close_hw_manager
