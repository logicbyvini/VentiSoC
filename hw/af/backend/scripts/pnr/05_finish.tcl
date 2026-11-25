# =============================================================================
# 05_finish.tcl - Stage 6: chip finishing, physical verification, outputs
#   fillers -> PG reconnect -> DRC / LVS / legality checks -> netlists, DEF,
#   SPEF, SDC, LEF abstract, GDSII (merged with the Nangate45 cell GDS)
# =============================================================================
source [file dirname [info script]]/pnr_common.tcl
set STAGE finish
be_open_stage route $STAGE
set PNR_OUT $OUT_DIR/pnr
file mkdir $PNR_OUT

# ---- Filler cells ---------------------------------------------------------------
set fillers {}
foreach f $FILLER_CELLS { lappend fillers */$f }
create_stdcell_fillers -lib_cells [get_lib_cells $fillers]
connect_pg_net -automatic
remove_stdcell_fillers_with_violation

# ---- Physical verification (Fusion Compiler internal checks) -------------------
redirect -file [be_rpt $STAGE check_routes.rpt]   {check_routes}
redirect -file [be_rpt $STAGE check_lvs.rpt]      {check_lvs -max_errors 0}
redirect -file [be_rpt $STAGE check_legality.rpt] {check_legality -verbose}
redirect -file [be_rpt $STAGE pg_connectivity.rpt] {check_pg_connectivity}
redirect -file [be_rpt $STAGE pg_drc.rpt]         {check_pg_drc}
redirect -file [be_rpt $STAGE check_design.rpt]   {check_design -checks {netlist routes legality}}

# ---- Final QoR --------------------------------------------------------------------
be_stage_reports $STAGE
redirect -file [be_rpt $STAGE cell_usage.rpt] {report_reference -nosplit}
redirect -file [be_rpt $STAGE design.rpt]     {report_design -all}
be_save_stage $STAGE

# ---- Outputs ----------------------------------------------------------------------
# Logical netlist (no PG, no physical-only cells): Formality / PrimeTime / GLS.
# (BE-14: -hierarchy all also wrote empty module stubs of the 43 used library
#  cells, which shadowed the .db cells in PrimeTime: 0 leaf cells linked.)
write_verilog -exclude {pg_objects physical_only_cells empty_modules leaf_module_declarations} \
  $PNR_OUT/$DESIGN.pnr.v
# Physical netlist with PG connections and fillers: LVS-style hand-off.
write_verilog -exclude {empty_modules leaf_module_declarations} $PNR_OUT/$DESIGN.pnr.pg.v
write_def -compress none $PNR_OUT/$DESIGN.def
write_sdc -output $PNR_OUT/$DESIGN.sdc
write_parasitics -format spef -output $PNR_OUT/$DESIGN
write_lef -design ${DESIGN}/$STAGE $PNR_OUT/$DESIGN.lef
write_gds -design ${DESIGN}/$STAGE -hierarchy all -long_names \
  -layer_map $GDS_MAP -keep_data_type \
  -merge_files [list $CELL_GDS] -lib_cell_view frame \
  -output_pin all -units 10000 \
  $PNR_OUT/$DESIGN.gds
exit
