# =============================================================================
# 03_cts.tcl - Stage 4: clock tree synthesis and post-CTS optimization
#   One clock (clk), gated by u_dp_cg/u_icg and the 56 tool-inserted ICGs.
# =============================================================================
source [file dirname [info script]]/pnr_common.tcl
set STAGE cts
be_open_stage place $STAGE

# ---- CTS cell set: clock buffers / inverters only ------------------------------
set cts_cells [get_lib_cells {*/CLKBUF_X1 */CLKBUF_X2 */CLKBUF_X3 */BUF_X4 */BUF_X8 \
                              */INV_X1 */INV_X2 */INV_X4 */INV_X8}]
set_lib_cell_purpose -exclude cts [get_lib_cells */*]
set_lib_cell_purpose -include cts $cts_cells
set_lib_cell_purpose -include cts [get_lib_cells */CLKGATETST_X*]

set_clock_tree_options -target_skew 0.10 -clocks [get_clocks clk]
set_max_transition 0.30 -clock_path [get_clocks clk]

# Clock routing: double-width / double-spacing non-default rule on metal3-metal6.
create_routing_rule clk_ndr -default_reference_rule -multiplier_width 2 -multiplier_spacing 2
set_clock_routing_rules -clocks [get_clocks clk] -rules clk_ndr \
  -min_routing_layer metal3 -max_routing_layer metal6

# Post-CTS: real propagated latencies, residual jitter budget only.
set_clock_uncertainty -setup 0.20 [get_clocks clk]
set_clock_uncertainty -hold  0.05 [get_clocks clk]

redirect -file [be_rpt $STAGE check_clock_trees.pre.rpt] {check_clock_trees}

clock_opt -from build_clock -to route_clock
clock_opt -from final_opto  -to final_opto

redirect -file [be_rpt $STAGE clock_qor.rpt]      {report_clock_qor}
redirect -file [be_rpt $STAGE clock_qor.skew.rpt] {report_clock_qor -type local_skew}
redirect -file [be_rpt $STAGE clock_timing.rpt]   {report_clock_timing -type summary}
redirect -file [be_rpt $STAGE clock_gating_check.rpt] {report_timing -to [get_pins -hier */E -filter "full_name=~*icg*||full_name=~*clock_gate*"] -max_paths 5}
redirect -file [be_rpt $STAGE legality.rpt]       {check_legality -verbose}
be_stage_reports $STAGE
be_save_stage $STAGE
exit
