################################################################################
#
# Design name:  afib_target_top
#
# Created by fc write_sdc on Sat Nov 21 15:07:03 2026
#
################################################################################

set sdc_version 2.2
set_units -time ns -resistance MOhm -capacitance fF -voltage V -current mA

################################################################################
#
# Units
# time_unit               : 1e-09
# resistance_unit         : 1000000
# capacitive_load_unit    : 1e-15
# voltage_unit            : 1
# current_unit            : 0.001
# power_unit              : 1e-09
################################################################################


# Mode: func
# Corner: typ
# Scenario: func_typ

# /home/physicsofsemiconductors/Projetos/VentiSoC/hw/af/backend_v18/constraints/afib_target_top.sdc, \
#   line 14
create_clock -name clk -period 100 -waveform {0 50} [get_ports {clk}]
set_propagated_clock [get_clocks {clk}]
# /home/physicsofsemiconductors/Projetos/VentiSoC/hw/af/backend_v18/constraints/afib_target_top.sdc, \
#   line 34
set_false_path -from [get_ports {rst_n}]
set_load -pin_load 20 [get_ports {valid_out}]
set_load -pin_load 20 [get_ports {pred_out}]
set_load -pin_load 20 [get_ports {busy}]
# /home/physicsofsemiconductors/Projetos/VentiSoC/hw/af/backend_v18/scripts/common/fc_tech_setup.tcl, \
#   line 39
set_voltage 1.1 -object_list {VDD}
# /home/physicsofsemiconductors/Projetos/VentiSoC/hw/af/backend_v18/scripts/common/fc_tech_setup.tcl, \
#   line 40
set_voltage 0 -object_list {VSS}
# Warning: Libcell power domain derates are skipped!

# Set latency for io paths.
# -origin useful_skew
set_clock_latency 0.195446 [get_clocks {clk}]
# Set propagated on clock sources to avoid removing latency for IO paths.
set_propagated_clock  [get_ports {clk}]
set_clock_uncertainty -setup 0.2 [get_clocks {clk}]
set_clock_uncertainty -hold 0.05 [get_clocks {clk}]
set_clock_transition 0.2 [get_clocks {clk}]
# /home/physicsofsemiconductors/Projetos/VentiSoC/hw/af/backend_v18/constraints/afib_target_top.sdc, \
#   line 37
set_driving_cell -lib_cell BUF_X2 -pin Z [get_ports {rst_n}]
# /home/physicsofsemiconductors/Projetos/VentiSoC/hw/af/backend_v18/constraints/afib_target_top.sdc, \
#   line 37
set_driving_cell -lib_cell BUF_X2 -pin Z [get_ports {en}]
# /home/physicsofsemiconductors/Projetos/VentiSoC/hw/af/backend_v18/constraints/afib_target_top.sdc, \
#   line 37
set_driving_cell -lib_cell BUF_X2 -pin Z [get_ports {valid_in}]
# /home/physicsofsemiconductors/Projetos/VentiSoC/hw/af/backend_v18/constraints/afib_target_top.sdc, \
#   line 37
set_driving_cell -lib_cell BUF_X2 -pin Z [get_ports {data_in}]
# /home/physicsofsemiconductors/Projetos/VentiSoC/hw/af/backend_v18/constraints/afib_target_top.sdc, \
#   line 33
set_input_delay -clock [get_clocks {clk}] 0 [get_ports {rst_n}]
# /home/physicsofsemiconductors/Projetos/VentiSoC/hw/af/backend_v18/constraints/afib_target_top.sdc, \
#   line 26; \
#   /home/physicsofsemiconductors/Projetos/VentiSoC/hw/af/backend_v18/constraints/afib_target_top.sdc, \
#   line 27
set_input_delay -clock [get_clocks {clk}] -clock_fall -min 1 [get_ports {en}]
set_input_delay -clock [get_clocks {clk}] -clock_fall -max 10 [get_ports {en}]
# /home/physicsofsemiconductors/Projetos/VentiSoC/hw/af/backend_v18/constraints/afib_target_top.sdc, \
#   line 26; \
#   /home/physicsofsemiconductors/Projetos/VentiSoC/hw/af/backend_v18/constraints/afib_target_top.sdc, \
#   line 27
set_input_delay -clock [get_clocks {clk}] -clock_fall -min 1 [get_ports \
    {valid_in}]
set_input_delay -clock [get_clocks {clk}] -clock_fall -max 10 [get_ports \
    {valid_in}]
# /home/physicsofsemiconductors/Projetos/VentiSoC/hw/af/backend_v18/constraints/afib_target_top.sdc, \
#   line 26; \
#   /home/physicsofsemiconductors/Projetos/VentiSoC/hw/af/backend_v18/constraints/afib_target_top.sdc, \
#   line 27
set_input_delay -clock [get_clocks {clk}] -clock_fall -min 1 [get_ports \
    {data_in}]
set_input_delay -clock [get_clocks {clk}] -clock_fall -max 10 [get_ports \
    {data_in}]
# /home/physicsofsemiconductors/Projetos/VentiSoC/hw/af/backend_v18/constraints/afib_target_top.sdc, \
#   line 44; \
#   /home/physicsofsemiconductors/Projetos/VentiSoC/hw/af/backend_v18/constraints/afib_target_top.sdc, \
#   line 45
set_output_delay -clock [get_clocks {clk}] -clock_fall -min 0 [get_ports \
    {valid_out}]
set_output_delay -clock [get_clocks {clk}] -clock_fall -max 5 [get_ports \
    {valid_out}]
# /home/physicsofsemiconductors/Projetos/VentiSoC/hw/af/backend_v18/constraints/afib_target_top.sdc, \
#   line 44; \
#   /home/physicsofsemiconductors/Projetos/VentiSoC/hw/af/backend_v18/constraints/afib_target_top.sdc, \
#   line 45
set_output_delay -clock [get_clocks {clk}] -clock_fall -min 0 [get_ports \
    {pred_out}]
set_output_delay -clock [get_clocks {clk}] -clock_fall -max 5 [get_ports \
    {pred_out}]
# /home/physicsofsemiconductors/Projetos/VentiSoC/hw/af/backend_v18/constraints/afib_target_top.sdc, \
#   line 44; \
#   /home/physicsofsemiconductors/Projetos/VentiSoC/hw/af/backend_v18/constraints/afib_target_top.sdc, \
#   line 45
set_output_delay -clock [get_clocks {clk}] -clock_fall -min 0 [get_ports {busy}]
set_output_delay -clock [get_clocks {clk}] -clock_fall -max 5 [get_ports {busy}]
set_max_transition 0.5 [current_design]
set_max_transition 0.3 [get_clocks {clk}] -clock_path
