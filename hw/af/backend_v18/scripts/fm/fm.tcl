# =============================================================================
# fm.tcl - Logic equivalence checking with Formality (fm_shell)
# Reference     : golden frontend RTL (behavioural afib_clock_gate)
# Implementation: netlist selected by FM_IMPL = syn | pnr
#   syn : outputs/syn/afib_target_top.syn.v  (+ SVF of compile_fusion)
#   pnr : outputs/pnr/afib_target_top.pnr.v  (+ same SVF)
# =============================================================================
source [file dirname [info script]]/../common/setup.tcl
set IMPL [expr {[info exists ::env(FM_IMPL)] ? $::env(FM_IMPL) : "syn"}]
set STAGE fm_$IMPL
set IMPL_NET [expr {$IMPL eq "syn" ? "$OUT_DIR/syn/$DESIGN.syn.v" : "$OUT_DIR/pnr/$DESIGN.pnr.v"}]

set synopsys_auto_setup true
# BE-10: the external datapath solver fm_e1_exec ("Combat"), launched to
# pre-verify the guide_datapath block of the MAC (DP_OP_397_*), exits at once
# and is re-spawned forever (zombie children, fm_shell idle in "Processing
# Guide Commands"), also with a single core. The datapath guidance is
# therefore not used: the 8x8 multiplier + 21-bit adder is proven by the main
# Formality engines without the SVF datapath hint.
set svf_datapath false
set_host_options -max_cores 4
# Tool-inserted integrated clock gates (compile_fusion) and the RTL ICG: the
# gated registers are compared with clock-gating awareness.
set verification_clock_gate_hold_mode COLLAPSE_ALL_CG_CELLS
set hdlin_dwroot /opt/synopsys/fusioncompiler/X-2025.06-SP2

set_svf $OUT_DIR/syn/$DESIGN.svf

read_db -technology_library $CELL_DB

# ---- Reference: golden RTL ------------------------------------------------------
set search_path [concat . $RTL_INC]
read_sverilog -r -define SYNTHESIS $RTL_REF_FILES
set_top r:/WORK/$DESIGN

# ---- Implementation --------------------------------------------------------------
read_verilog -i $IMPL_NET
set_top i:/WORK/$DESIGN

match
redirect -file [be_rpt $STAGE unmatched.rpt] {report_unmatched_points}
set ok [verify]

catch {redirect -file [be_rpt $STAGE status.rpt]       {report_status}}
catch {redirect -file [be_rpt $STAGE failing.rpt]      {report_failing_points}}
catch {redirect -file [be_rpt $STAGE aborted.rpt]      {report_aborted_points}}
catch {redirect -file [be_rpt $STAGE svf.rpt]          {report_guidance -summary}}
puts "FM_RESULT($IMPL) = [expr {$ok ? "SUCCEEDED" : "FAILED"}]"
exit
