# =============================================================================
# setup.tcl - Common configuration of the AFIB_ASIC backend flow
# Sourced by every Fusion Compiler, Library Manager, Formality and PrimeTime
# script of hw/af/backend. All paths derive from $BE_ROOT (exported by the
# Makefile) so that the flow is relocatable.
# =============================================================================

if {![info exists ::env(BE_ROOT)]} {
  set ::env(BE_ROOT) [file normalize [file dirname [info script]]/../..]
}
set BE_ROOT   $::env(BE_ROOT)
set FE_ROOT   [file normalize $BE_ROOT/../frontend]

# ---- Design -----------------------------------------------------------------
set DESIGN    afib_target_top
set CLK_PORT  clk
set CLK_PERIOD 100.0          ;# ns, 10 MHz (Spec 8.1)

# ---- Technology: Nangate45 Open Cell Library (FreePDK45) ---------------------
# Generic stand-in for the TSMC 65nm LP target of the spec (see doc/).
set TECH_DIR  $BE_ROOT/tech/nangate45
set TECH_TF   $TECH_DIR/tf/NangateOpenCellLibrary.tf
set TECH_LEF  $TECH_DIR/lef/NangateOpenCellLibrary.tech.lef
# Tie-cell output renamed Z->Y to match the pre-compiled .db (issue BE-05).
set CELL_LEF  $TECH_DIR/lef/NangateOpenCellLibrary.macro.mod.tiefix.lef
set CELL_DB   $TECH_DIR/db/NangateOpenCellLibrary_typical.db
set CELL_LIB  $TECH_DIR/lib/NangateOpenCellLibrary_typical.lib
set CELL_GDS  $TECH_DIR/gds/NangateOpenCellLibrary.gds
set TLUP      $TECH_DIR/tlup/NangateOpenCellLibrary.tlup
set TLUP_MAP  $TECH_DIR/tlup/NangateOpenCellLibrary.layermap
set GDS_MAP   $TECH_DIR/gds/stream_out.map
set CELL_CDL  $TECH_DIR/cdl/NangateOpenCellLibrary.cdl
set LEF_SITE  FreePDK45_38x28_10R_NP_162NW_34O
set TF_SITE   unit

# ---- Generated reference library (NDM) ----------------------------------------
set NDM_DIR   $BE_ROOT/work/ndm
set CELL_NDM  $NDM_DIR/NangateOpenCellLibrary.ndm

# ---- RTL ----------------------------------------------------------------------
# The frontend RTL is the verified golden source and is never edited here.
# afib_clock_gate.sv is replaced by the technology-mapped wrapper of
# backend/rtl (same module name and ports, instantiates CLKGATETST_X1).
set RTL_INC   [list $FE_ROOT/rtl]
set RTL_FILES [list \
  $FE_ROOT/rtl/afib_pkg.sv \
  $BE_ROOT/rtl/afib_clock_gate_ng45.sv \
  $FE_ROOT/rtl/shift_reg.sv \
  $FE_ROOT/rtl/fsm.sv \
  $FE_ROOT/rtl/folded_mac.sv \
  $FE_ROOT/rtl/out_reg.sv \
  $FE_ROOT/rtl/afib_target_top.sv ]
# Golden (behavioural) RTL used as Formality reference.
set RTL_REF_FILES [list \
  $FE_ROOT/rtl/afib_pkg.sv \
  $FE_ROOT/rtl/afib_clock_gate.sv \
  $FE_ROOT/rtl/shift_reg.sv \
  $FE_ROOT/rtl/fsm.sv \
  $FE_ROOT/rtl/folded_mac.sv \
  $FE_ROOT/rtl/out_reg.sv \
  $FE_ROOT/rtl/afib_target_top.sv ]

# ---- Constraints ------------------------------------------------------------
set SDC_FILE  $BE_ROOT/constraints/afib_target_top.sdc

# ---- Work / outputs / reports -------------------------------------------------
set WORK_DIR  $BE_ROOT/work
set OUT_DIR   $BE_ROOT/outputs
set RPT_DIR   $BE_ROOT/reports
set FC_LIB    $WORK_DIR/fc/afib_target_top.nlib
foreach d [list $WORK_DIR $OUT_DIR $RPT_DIR] { file mkdir $d }

# ---- Physical-design knobs --------------------------------------------------
set CORE_UTIL      0.55        ;# initial core utilization
set CORE_OFFSET    6.0         ;# um, core-to-die spacing (PG ring lives here)
set MIN_ROUTE_LYR  metal1
set MAX_ROUTE_LYR  metal8      ;# metal9/10 reserved for top-level/PG
set FILLER_CELLS   {FILLCELL_X32 FILLCELL_X16 FILLCELL_X8 FILLCELL_X4 FILLCELL_X2 FILLCELL_X1}
set TIE_CELLS      {LOGIC0_X1 LOGIC1_X1}
set DONT_USE_CELLS {ANTENNA_X1 FILLCELL_*}

proc be_rpt {stage name} {
  global RPT_DIR
  file mkdir $RPT_DIR/$stage
  return $RPT_DIR/$stage/$name
}
