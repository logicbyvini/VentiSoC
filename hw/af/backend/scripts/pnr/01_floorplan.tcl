# =============================================================================
# 01_floorplan.tcl - Stage 2: floorplan, I/O pins, power grid (fc_shell)
# =============================================================================
source [file dirname [info script]]/pnr_common.tcl
set STAGE floorplan
be_open_stage syn $STAGE

# ---- Core / die ---------------------------------------------------------------
# Core sized from the mapped cell area of the synthesis stage at CORE_UTIL.
# Core-only hard macro: Nangate45 has no I/O pad library, so the pad ring of
# the MPW (8 signal pads, Spec 1) is outside this block (see doc).
initialize_floorplan -shape R -side_ratio {1.0 1.0} -core_utilization $CORE_UTIL \
  -core_offset $CORE_OFFSET -site_def $TF_SITE -use_site_row -flip_first_row true

# ---- I/O pins (Spec Table 1) -------------------------------------------------
# Inputs on the west edge with clk in the middle, outputs on the east edge.
# Pins on metal3/metal4 (above the metal1 rails, below the metal7/8 PG mesh).
remove_individual_pin_constraints
set_block_pin_constraints -self -allowed_layers {metal3 metal4} -sides {1 3}
set_individual_pin_constraints -ports [get_ports {rst_n en valid_in clk data_in}] \
  -sides 1 -allowed_layers {metal3}
set_individual_pin_constraints -ports [get_ports {valid_out pred_out busy}] \
  -sides 3 -allowed_layers {metal3}
place_pins -self -ports [get_ports *]
redirect -file [be_rpt $STAGE pins.rpt] {report_pin_placement}

# ---- Tie cells (needed for the constant SE pin of the ICGs) -------------------
set_attribute [get_lib_cells {*/LOGIC0_X1 */LOGIC1_X1}] dont_use false
set_lib_cell_purpose -include optimization [get_lib_cells {*/LOGIC0_X1 */LOGIC1_X1}]

# ---- Power grid ----------------------------------------------------------------
#   metal1 : standard-cell rails (follow pins)
#   metal8 : vertical straps (mesh), pitch 20 um
#   metal7/metal8 core ring in the 6 um core-to-die channel
connect_pg_net -automatic
remove_pg_strategies -all
remove_pg_patterns   -all
remove_pg_via_master_rules -all

create_pg_ring_pattern ring_pat -horizontal_layer metal7 -vertical_layer metal8 \
  -horizontal_width 1.4 -vertical_width 1.4 -horizontal_spacing 1.5 -vertical_spacing 1.5
set_pg_strategy ring_strat -core -pattern {{name: ring_pat} {nets: {VDD VSS}} {offset: {0.8 0.8}}}

# Vertical-only metal8 mesh (BE-12): a metal7 horizontal strap of the opposite
# net above a metal1 rail blocks the M1->M8 via stack and left 9 rails
# floating. The M1 rails already distribute horizontally; every rail crosses
# every metal8 strap with no PG metal in between.
create_pg_mesh_pattern mesh_pat -layers { \
  {{vertical_layer: metal8} {width: 1.2} {spacing: interleaving} {pitch: 20.0} {offset: 5.0}} }
set_pg_strategy mesh_strat -core -pattern {{name: mesh_pat} {nets: {VDD VSS}}} \
  -extension {{stop: outermost_ring}}

create_pg_std_cell_conn_pattern rail_pat -layers {metal1} -rail_width 0.17
set_pg_strategy rail_strat -core -pattern {{name: rail_pat} {nets: {VDD VSS}}}

compile_pg -strategies {ring_strat mesh_strat rail_strat}

redirect -file [be_rpt $STAGE pg_connectivity.rpt] {check_pg_connectivity -check_std_cell_pins none}
redirect -file [be_rpt $STAGE pg_drc.rpt]          {check_pg_drc}
redirect -file [be_rpt $STAGE pg_missing_vias.rpt] {check_pg_missing_vias}

# Keep the PG mesh and the area between rings clean of signal-pin conflicts.
set_app_options -name plan.pgroute.treat_fat_blockage_as_fat_metal -value true -quiet

redirect -file [be_rpt $STAGE floorplan.rpt] {report_design -floorplan}
redirect -file [be_rpt $STAGE check_design.rpt] {check_design -checks pre_placement_stage}
be_save_stage $STAGE
write_def -compress none $OUT_DIR/$STAGE.def
exit
