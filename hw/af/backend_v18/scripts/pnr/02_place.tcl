# =============================================================================
# 02_place.tcl - Stage 3: physical synthesis / placement (compile_fusion)
#   initial_place -> initial_drc -> initial_opto -> final_place -> final_opto
# =============================================================================
source [file dirname [info script]]/pnr_common.tcl
set STAGE place
be_open_stage floorplan $STAGE

# Do not place cells under the I/O pins or on the PG ring.
set_app_options -name place.coarse.continue_on_missing_scandef -value true
set_app_options -name opt.tie_cell.max_fanout -value 8 -quiet

compile_fusion -from initial_place -to final_opto

redirect -file [be_rpt $STAGE legality.rpt] {check_legality -verbose}
be_stage_reports $STAGE
be_save_stage $STAGE
exit
