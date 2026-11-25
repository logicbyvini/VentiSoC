# =============================================================================
# pnr_common.tcl - helpers shared by the Fusion Compiler P&R stages
# =============================================================================
source [file dirname [info script]]/../common/setup.tcl
set_host_options -max_cores 8

# Open the design library and start stage $to from the saved block of $from.
proc be_open_stage {from to} {
  global FC_LIB DESIGN
  open_lib $FC_LIB
  if {[sizeof_collection [get_blocks -quiet ${DESIGN}/$to]] > 0} {
    remove_blocks -force ${DESIGN}/$to
  }
  copy_block -from ${DESIGN}/$from -to ${DESIGN}/$to
  current_block ${DESIGN}/$to
  link_block
}

proc be_save_stage {to} {
  global DESIGN
  save_block
  save_lib
}

# Standard QoR report set of a stage.
proc be_stage_reports {stage} {
  redirect -file [be_rpt $stage qor.rpt]          {report_qor -summary}
  redirect -file [be_rpt $stage qor.full.rpt]     {report_qor}
  redirect -file [be_rpt $stage timing.setup.rpt] {report_timing -delay_type max -max_paths 10 -transition_time -nets -input_pins}
  redirect -file [be_rpt $stage timing.hold.rpt]  {report_timing -delay_type min -max_paths 10 -transition_time}
  redirect -file [be_rpt $stage constraints.rpt]  {report_constraints -all_violators -max_transition -max_capacitance}
  redirect -file [be_rpt $stage utilization.rpt]  {report_utilization}
  redirect -file [be_rpt $stage area.rpt]         {report_area}
  redirect -file [be_rpt $stage power.rpt]        {report_power}
  redirect -file [be_rpt $stage congestion.rpt]   {report_congestion}
}
