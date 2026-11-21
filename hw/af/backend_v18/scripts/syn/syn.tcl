# =============================================================================
# syn.tcl - Stage 1: RTL synthesis with Fusion Compiler (fc_shell)
#   RTL read/elaborate -> constraints -> compile_fusion (to logic_opto)
#   Outputs: mapped netlist, SVF (for Formality), DDC-equivalent block "syn".
# =============================================================================
source [file dirname [info script]]/../common/setup.tcl
set STAGE syn
file mkdir $OUT_DIR/$STAGE

set_host_options -max_cores 8

# ---- Design library ---------------------------------------------------------
file delete -force $FC_LIB
file mkdir [file dirname $FC_LIB]
create_lib -technology $TECH_TF -ref_libs [list $CELL_NDM] $FC_LIB

# Formality guidance (constant-register removal, merging, retiming info).
set_svf $OUT_DIR/$STAGE/$DESIGN.svf

# ---- RTL -----------------------------------------------------------------------
set_app_options -name hdlin.elaborate.ff_infer_async_set_reset -value true
set search_path [concat . $RTL_INC $search_path]
analyze -format sverilog -define SYNTHESIS $RTL_FILES
elaborate $DESIGN
set_top_module $DESIGN

# ---- Technology / MCMM / SDC -------------------------------------------------
source $BE_ROOT/scripts/common/fc_tech_setup.tcl

# Technology ICG wrapper: keep the CLKGATETST_X1 instance (BE-06).
set_dont_touch [get_cells -hierarchical -filter "ref_name==CLKGATETST_X1"] true

# ---- Pre-compile checks -------------------------------------------------------
redirect -file [be_rpt $STAGE check_design.pre.rpt] {check_design -checks {netlist timing unbound}}
redirect -file [be_rpt $STAGE check_timing.pre.rpt] {check_timing}
redirect -file [be_rpt $STAGE app_options.clockgate.rpt] {report_app_options *clock_gat*}

# ---- Initial floorplan (BE-08) ------------------------------------------------
# compile_fusion is physically aware and refuses to map without site rows
# ("No site rows found in floorplan (LGL-397)" -> "cannot find minimum
# required gates (OPT-1006)"). A provisional square core sized from the RTL
# estimate (~12 000 um^2 of cells at 55 %) is created here; the floorplan stage
# re-initialises it from the mapped cell area.
# (core_utilization would use the unmapped GTECH area, 1 905 um^2: too small.)
initialize_floorplan -shape R -side_length {150 150} \
  -core_offset $CORE_OFFSET -site_def $TF_SITE -use_site_row
redirect -file [be_rpt $STAGE floorplan.initial.rpt] {report_design -floorplan}

# ---- Synthesis -----------------------------------------------------------------
compile_fusion -to logic_opto

save_block -as ${DESIGN}/syn
save_lib

# ---- Reports ------------------------------------------------------------------
redirect -file [be_rpt $STAGE qor.rpt]            {report_qor -summary}
redirect -file [be_rpt $STAGE area.rpt]           {report_area -hierarchy}
redirect -file [be_rpt $STAGE reference.rpt]      {report_reference -hierarchical}
redirect -file [be_rpt $STAGE timing.setup.rpt]   {report_timing -delay_type max -max_paths 10 -transition_time -input_pins -nets}
redirect -file [be_rpt $STAGE timing.hold.rpt]    {report_timing -delay_type min -max_paths 10}
redirect -file [be_rpt $STAGE constraints.rpt]    {report_constraints -all_violators}
redirect -file [be_rpt $STAGE clock_gating.rpt]   {report_clock_gating}
redirect -file [be_rpt $STAGE power.rpt]          {report_power}
redirect -file [be_rpt $STAGE registers.rpt]      {foreach_in_collection c [get_flat_cells -filter "is_sequential==true"] {puts "[get_object_name $c] [get_attribute $c ref_name]"}}
redirect -file [be_rpt $STAGE check_design.post.rpt] {check_design -checks {netlist timing}}

# ---- Outputs --------------------------------------------------------------------
write_verilog -exclude {pg_objects physical_only_cells} $OUT_DIR/$STAGE/$DESIGN.syn.v
write_sdc -output $OUT_DIR/$STAGE/$DESIGN.syn.sdc
set_svf -off

exit
