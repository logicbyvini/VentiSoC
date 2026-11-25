# =============================================================================
# 04_route.tcl - Stage 5: global/track/detail routing and post-route optimization
# =============================================================================
source [file dirname [info script]]/pnr_common.tcl
set STAGE route
be_open_stage cts $STAGE

set_app_options -name route.global.timing_driven      -value true
set_app_options -name route.track.timing_driven       -value true
set_app_options -name route.detail.timing_driven      -value true
set_app_options -name route.detail.save_after_iterations -value {} -quiet
set_app_options -name time.si_enable_analysis         -value true

redirect -file [be_rpt $STAGE check_routability.rpt] {check_routability}

route_auto -max_detail_route_iterations 40
redirect -file [be_rpt $STAGE check_routes.route_auto.rpt] {check_routes}

route_opt

# ---- Residual electrical DRC (BE-13) ---------------------------------------------
# The first route_opt left two marginal max_capacitance violations (0.07 fF,
# 0.06 fF on HFS/CTS-inserted inverters). Second incremental pass, then an
# explicit upsizing of any remaining violating driver plus ECO routing.
redirect -file [be_rpt $STAGE constraints.route_opt1.rpt] {report_constraints -all_violators -max_capacitance -max_transition}
route_opt

proc be_upsize_drc_drivers {} {
  # Driver pins are taken from report_constraints (the max_capacitance slack
  # attribute is not populated on pins in this release).
  redirect -variable rpt {report_constraints -all_violators -max_capacitance -max_transition -verbose}
  set n 0
  foreach {- pin} [regexp -all -inline {PIN : (\S+)} $rpt] {
    set cell [get_cells -quiet -of_objects [get_pins -quiet $pin]]
    if {[sizeof_collection $cell] == 0} continue
    set ref [get_attribute $cell ref_name]
    # Nangate drive strengths: _X1 _X2 _X4 _X8 _X16 _X32
    if {![regexp {^(.*)_X([0-9]+)$} $ref -> base x]} continue
    foreach nx {2 3 4 8 16 32} {
      if {$nx <= $x} continue
      if {[sizeof_collection [get_lib_cells -quiet */${base}_X$nx]] > 0} {
        size_cell $cell [get_lib_cells */${base}_X$nx]
        puts "BE-13: [get_object_name $cell] $ref -> ${base}_X$nx"
        incr n; break
      }
    }
  }
  return $n
}
if {[be_upsize_drc_drivers] > 0} {
  legalize_placement -incremental
  route_eco -max_detail_route_iterations 20
}

redirect -file [be_rpt $STAGE check_routes.rpt] {check_routes}
redirect -file [be_rpt $STAGE legality.rpt]     {check_legality -verbose}
be_stage_reports $STAGE
be_save_stage $STAGE
exit
