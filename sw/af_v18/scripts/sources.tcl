# =============================================================================
# sources.tcl - single source of truth for the HDL file lists (sourced by the
# other scripts). All paths are relative to the bundle root ($root).
# =============================================================================
# NEORV32: compile order of the official file list (rtl/file_list_core.f),
# library "neorv32". neorv32_imem_image.vhd carries the afib_cosim firmware.
proc neorv32_files {root} {
  set fh [open [file join $root rtl neorv32 file_list.f] r]
  set lst {}
  foreach f [split [read $fh] "\n"] {
    set f [string trim $f]
    if {$f ne ""} { lappend lst [file join $root rtl neorv32 $f] }
  }
  close $fh
  return $lst
}
# Accelerator core (unmodified copy of the tape-out RTL, v18 parameters) + wrapper
proc afib_sv_files {root} {
  set d [file join $root rtl afib]
  return [list [file join $d afib_pkg.sv] [file join $d afib_clock_gate.sv] [file join $d shift_reg.sv] \
               [file join $d folded_mac.sv] [file join $d fsm.sv] [file join $d out_reg.sv] \
               [file join $d afib_target_top.sv] [file join $d afib_axis_wrapper.sv]]
}
proc afib_v_files {root} {
  set d [file join $root rtl afib]
  return [list [file join $d afib_axis_top.v] [file join $d afib_fpga_icg.v]]
}
# FPGA technology view of the core's clock gate (hook in rtl/afib/afib_clock_gate.sv)
set AFIB_DEFINES {AFIB_ICG_CELL=afib_fpga_icg}
set PART xc7a35tcpg236-1
