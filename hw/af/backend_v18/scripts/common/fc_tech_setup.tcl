# =============================================================================
# fc_tech_setup.tcl - Fusion Compiler technology, parasitics and MCMM setup
# Sourced once, right after the design library/block is created (synthesis).
# The settings are stored in the block and inherited by all later stages.
# =============================================================================

# ---- Routing layer directions / limits (FreePDK45: metal1 horizontal) ---------
foreach {lyr dir} {metal1 horizontal metal2 vertical metal3 horizontal metal4 vertical
                   metal5 horizontal metal6 vertical metal7 horizontal metal8 vertical
                   metal9 horizontal metal10 vertical} {
  set_attribute [get_layers $lyr] routing_direction $dir
}
set_ignored_layers -min_routing_layer $MIN_ROUTE_LYR -max_routing_layer $MAX_ROUTE_LYR

# ---- Parasitic technology (TLU+, BE-03) --------------------------------------
read_parasitic_tech -tlup $TLUP -layermap $TLUP_MAP -name nominal

# ---- Single mode / single corner scenario -------------------------------------
# One functional mode; the enablement provides only the typical corner
# (1.10 V, 25 C), used for both setup and hold.
remove_scenarios -all
remove_corners   -all
remove_modes     -all
create_mode   func
create_corner typ
create_scenario -name func_typ -mode func -corner typ
current_scenario func_typ

set_parasitic_parameters -early_spec nominal -late_spec nominal -corners typ
set_process_number  1.0 -corners typ
set_temperature 25 -corners typ

# ---- Supply nets (single always-on domain, no UPF) ---------------------------
# Without explicit supplies the block voltage is undefined and every cell is
# rejected for "supply net voltage mismatch (PVT-1202)" -> OPT-1006 (BE-09).
if {[sizeof_collection [get_nets -quiet VDD]] == 0} { create_net -power  VDD }
if {[sizeof_collection [get_nets -quiet VSS]] == 0} { create_net -ground VSS }
connect_pg_net -automatic
set_voltage 1.10 -object_list [get_supply_nets VDD] -corners typ
set_voltage 0.00 -object_list [get_supply_nets VSS] -corners typ

read_sdc $SDC_FILE

set_scenario_status func_typ -active true -setup true -hold true \
  -max_transition true -max_capacitance true -min_capacitance false \
  -leakage_power true -dynamic_power true

# ---- Library cell usage ----------------------------------------------------------
foreach c $DONT_USE_CELLS {
  set_dont_use [get_lib_cells -quiet */$c]
}
set_lib_cell_purpose -include none [get_lib_cells -quiet */ANTENNA_X1]

# ---- Max fanout (BE-15) ----------------------------------------------------------
# set_max_fanout of the SDC is ignored by Fusion Compiler ("not supported in
# this program", CSTR-011); HFS used its default limit of 40 and CTS none, so
# PrimeTime reported 57 max_fanout violations (ICG GCK pins up to 140).
set_app_options -name opt.common.max_fanout -value 24
set_app_options -name cts.common.max_fanout -value 24
