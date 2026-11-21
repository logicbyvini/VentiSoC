# =============================================================================
# build_bd.tcl - OPTIONAL IP Integrator view (not the validation path)
#   vivado -mode batch -source scripts/build_bd.tcl      (then open build/bd/bd.xpr)
# 1. Packages afib_axis_top (Verilog-2001 top of the SV wrapper + core) as IP.
# 2. Packages the NEORV32 (neorv32_vivado_ip.vhd + core files with the
#    afib_cosim IMEM image) as IP.
# 3. Builds block design "soc_bd": clk_wiz (100 -> 50 MHz) + proc_sys_reset +
#    NEORV32 (SLINK s0_axis -> afib s_axis, afib m_axis -> s1_axis), UART0,
#    16 GPIO (LEDs / switches); validates it and generates the HDL wrapper.
# Same configuration as rtl/soc_top.vhd. No bitstream is produced here; the BD IPs
# use global synthesis with AFIB_ICG_CELL=afib_fpga_icg (BUFGCE clock gate) if you
# run synthesis from the GUI.
# =============================================================================
set root [file normalize [file join [file dirname [info script]] ..]]
source [file join $root scripts sources.tcl]
set bdir   [file join $root build bd]
set ipdir  [file join $bdir ip_repo]
set tmpdir [file join $bdir tmp]
file delete -force $bdir
file mkdir $ipdir

# ---------------------------------------------------------------- afib IP ----
create_project -force p_afib [file join $tmpdir p_afib] -part $PART
add_files -norecurse [concat [list [file join $root rtl afib afib_params.svh]] [afib_sv_files $root] [afib_v_files $root]]
set_property file_type SystemVerilog [get_files [afib_sv_files $root]]
set_property file_type {Verilog Header} [get_files [file join $root rtl afib afib_params.svh]]
set_property include_dirs [list [file join $root rtl afib]] [get_filesets sources_1]
set_property top afib_axis_top [current_fileset]
# Define the FPGA clock-gate view also here, so that afib_fpga_icg.v is part of the
# packaged hierarchy (otherwise IP Packager drops it as unreferenced).
set_property verilog_define $AFIB_DEFINES [get_filesets sources_1]
update_compile_order -fileset sources_1
ipx::package_project -root_dir [file join $ipdir afib] -vendor ventisoc -library user \
                     -taxonomy /UserIP -import_files -force
set core [ipx::current_core]
set_property name afib_axis $core
set_property display_name "AFib 1D-CNN accelerator (AXI4-Stream)" $core
set_property description "Unmodified AFIB_ASIC core (v18 weights) behind an AXI4-Stream wrapper" $core
foreach b {s_axis m_axis} { ipx::associate_bus_interfaces -busif $b -clock aclk $core }
set_property core_revision 1 $core
ipx::create_xgui_files $core
ipx::update_checksums $core
ipx::check_integrity $core
ipx::save_core $core
close_project

# ------------------------------------------------------------- NEORV32 IP ----
create_project -force p_nv [file join $tmpdir p_nv] -part $PART
set nv [concat [neorv32_files $root] [list [file join $root rtl neorv32_ip xbus2axi4_bridge.vhd] \
                                           [file join $root rtl neorv32_ip neorv32_vivado_ip.vhd]]]
add_files -norecurse $nv
set_property library neorv32 [get_files $nv]
set_property top neorv32_vivado_ip [current_fileset]
update_compile_order -fileset sources_1
ipx::package_project -root_dir [file join $ipdir neorv32] -vendor ventisoc -library user \
                     -taxonomy /UserIP -import_files -force
set core [ipx::current_core]
set_property name neorv32_afib $core
set_property display_name "NEORV32 (afib_cosim image)" $core
foreach b [list s0_axis s1_axis m_axi] {
  if {[llength [ipx::get_bus_interfaces $b -of_objects $core]]} {
    ipx::associate_bus_interfaces -busif $b -clock clk $core
  }
}
set_property core_revision 1 $core
ipx::create_xgui_files $core
ipx::update_checksums $core
ipx::check_integrity $core
ipx::save_core $core
close_project

# ---------------------------------------------------------- block design ----
create_project -force bd $bdir -part $PART
set_property ip_repo_paths [list $ipdir] [current_project]
update_ip_catalog -rebuild
create_bd_design soc_bd

create_bd_port -dir I -type clk -freq_hz 100000000 clk
create_bd_port -dir I -type rst btnC
set_property CONFIG.POLARITY ACTIVE_HIGH [get_bd_ports btnC]
create_bd_port -dir I RsRx
create_bd_port -dir O RsTx
create_bd_port -dir I -from 15 -to 0 sw
create_bd_port -dir O -from 15 -to 0 led

set clkw [create_bd_cell -type ip -vlnv xilinx.com:ip:clk_wiz clk_wiz_0]
set_property -dict [list CONFIG.PRIM_IN_FREQ {100.000} CONFIG.CLKOUT1_REQUESTED_OUT_FREQ {50.000} \
                         CONFIG.USE_RESET {false} CONFIG.USE_LOCKED {true}] $clkw
set rst [create_bd_cell -type ip -vlnv xilinx.com:ip:proc_sys_reset rst_0]

set cpu [create_bd_cell -type ip -vlnv ventisoc:user:neorv32_afib:1.0 neorv32_0]
set_property -dict [list CONFIG.CLOCK_FREQUENCY {50000000} CONFIG.BOOT_MODE_SELECT {2} \
  CONFIG.RISCV_ISA_C {true} CONFIG.RISCV_ISA_M {true} CONFIG.RISCV_ISA_Zicntr {true} \
  CONFIG.IMEM_EN {true} CONFIG.IMEM_SIZE {65536} CONFIG.DMEM_EN {true} CONFIG.DMEM_SIZE {16384} \
  CONFIG.IO_GPIO_EN {true} CONFIG.IO_GPIO_IN_NUM {16} CONFIG.IO_GPIO_OUT_NUM {16} \
  CONFIG.IO_UART0_EN {true} CONFIG.IO_UART0_TX_FIFO {16} \
  CONFIG.IO_SLINK_EN {true} CONFIG.IO_SLINK_RX_FIFO {4} CONFIG.IO_SLINK_TX_FIFO {4}] $cpu
set acc [create_bd_cell -type ip -vlnv ventisoc:user:afib_axis:1.0 afib_0]

connect_bd_net [get_bd_ports clk] [get_bd_pins clk_wiz_0/clk_in1]
connect_bd_net [get_bd_pins clk_wiz_0/clk_out1] [get_bd_pins rst_0/slowest_sync_clk] \
               [get_bd_pins neorv32_0/clk] [get_bd_pins afib_0/aclk]
connect_bd_net [get_bd_pins clk_wiz_0/locked] [get_bd_pins rst_0/dcm_locked]
connect_bd_net [get_bd_ports btnC] [get_bd_pins rst_0/ext_reset_in]
connect_bd_net [get_bd_pins rst_0/peripheral_aresetn] [get_bd_pins neorv32_0/resetn] [get_bd_pins afib_0/aresetn]
connect_bd_intf_net [get_bd_intf_pins neorv32_0/s0_axis] [get_bd_intf_pins afib_0/s_axis]
connect_bd_intf_net [get_bd_intf_pins afib_0/m_axis] [get_bd_intf_pins neorv32_0/s1_axis]
connect_bd_net [get_bd_ports RsRx] [get_bd_pins neorv32_0/uart0_rxd_i]
connect_bd_net [get_bd_ports RsTx] [get_bd_pins neorv32_0/uart0_txd_o]
connect_bd_net [get_bd_ports sw]   [get_bd_pins neorv32_0/gpio_i]
connect_bd_net [get_bd_ports led]  [get_bd_pins neorv32_0/gpio_o]

regenerate_bd_layout
validate_bd_design
save_bd_design
set bdf [get_files soc_bd.bd]
# Global (not out-of-context) synthesis of the BD IPs, so that the FPGA clock-gate
# view selected by AFIB_ICG_CELL (defined below on the top synthesis run) reaches the
# accelerator core inside the packaged IP. Same define as build.tcl.
set_property synth_checkpoint_mode None $bdf
set_property verilog_define $AFIB_DEFINES [get_filesets sources_1]
make_wrapper -files $bdf -top
add_files -norecurse [file join $bdir bd.gen sources_1 bd soc_bd hdl soc_bd_wrapper.v]
set_property top soc_bd_wrapper [current_fileset]
add_files -fileset constrs_1 -norecurse [file join $root constraints basys3.xdc]
update_compile_order -fileset sources_1
puts "BUILD_BD: done. Open [file join $bdir bd.xpr] in the Vivado GUI (Open Block Design soc_bd)."
close_project
