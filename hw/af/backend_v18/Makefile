# ==============================================================================
# AFIB_ASIC accelerator - RTL-to-GDSII backend flow (Synopsys)
#   Library Manager -> Fusion Compiler -> Formality -> PrimeTime -> VCS (GLS)
#   Technology: Nangate45 Open Cell Library (FreePDK45), generic stand-in for
#   the TSMC 65nm LP target of the spec. Clock: 10 MHz.
#
#   make all          full flow: ndm syn fm_syn pnr fm_pnr sta gls
#   make ndm          NDM reference library (icc2_lm_shell)
#   make syn          RTL synthesis, compile_fusion to logic_opto (fc_shell)
#   make fm_syn       Formality: golden RTL vs synthesized netlist
#   make floorplan | place | cts | route | finish    individual P&R stages
#   make pnr          floorplan .. finish (GDSII, DEF, SPEF, netlists)
#   make fm_pnr       Formality: golden RTL vs post-route netlist
#   make sta          PrimeTime signoff STA + power + SDF
#   make gls          post-layout gate-level simulation with SDF (VCS)
#   make power        PrimeTime power with the SAIF of one simulated window
#   make summary      print the signoff summary from the reports
#   make clean        remove work/, outputs/, reports/
#
# Every tool runs in batch with stdin from /dev/null and a wall-clock timeout
# so that a script error can never leave an interactive prompt waiting (BE-10).
# ==============================================================================

export BE_ROOT := $(abspath .)
LOG   := work/logs
W     := work
RT    := $(BE_ROOT)/scripts/common/run_tool.sh
TMO   := timeout 7200
RUN    = mkdir -p $(LOG) $(W)/$(1) && cd $(W)/$(1) &&

GLS_VEC  ?= $(abspath ../../../ml/af/target_hw/src/tb_vectors)
GLS_NWIN ?= 48
GLS_SAIF ?= 0
# PrimeTime writes (min::max) triples with an EMPTY typical field: annotating
# 'typ' silently keeps the 0.1 ns model defaults (BE-18). max = setup corner,
# min = hold corner (gls_min).
GLS_SDF  ?= max

.PHONY: all ndm syn fm_syn floorplan place cts route finish pnr fm_pnr sta gls gls_zd gls_min power summary clean

all: ndm syn fm_syn pnr fm_pnr sta gls_zd gls gls_min power summary

ndm:
	$(call RUN,run_ndm) $(RT) $(BE_ROOT)/$(LOG)/build_ndm.log icc2_lm_shell -f $(BE_ROOT)/scripts/lib/build_ndm.tcl
	@! grep -E "^Error" $(LOG)/build_ndm.log

syn:
	$(call RUN,run_syn) $(RT) $(BE_ROOT)/$(LOG)/syn.log fc_shell -f $(BE_ROOT)/scripts/syn/syn.tcl
	@! grep -E "^Error|stopped at" $(LOG)/syn.log

fm_syn:
	rm -rf $(W)/run_fm_syn
	$(call RUN,run_fm_syn) FM_IMPL=syn $(RT) $(BE_ROOT)/$(LOG)/fm_syn.log fm_shell -f $(BE_ROOT)/scripts/fm/fm.tcl
	@grep -q "FM_RESULT(syn) = SUCCEEDED" $(LOG)/fm_syn.log

floorplan:
	$(call RUN,run_pnr) $(RT) $(BE_ROOT)/$(LOG)/01_floorplan.log fc_shell -f $(BE_ROOT)/scripts/pnr/01_floorplan.tcl
	@! grep -E "^Error|stopped at" $(LOG)/01_floorplan.log
place:
	$(call RUN,run_pnr) $(RT) $(BE_ROOT)/$(LOG)/02_place.log fc_shell -f $(BE_ROOT)/scripts/pnr/02_place.tcl
	@! grep -E "^Error|stopped at" $(LOG)/02_place.log
cts:
	$(call RUN,run_pnr) $(RT) $(BE_ROOT)/$(LOG)/03_cts.log fc_shell -f $(BE_ROOT)/scripts/pnr/03_cts.tcl
	@! grep -E "^Error|stopped at" $(LOG)/03_cts.log
route:
	$(call RUN,run_pnr) $(RT) $(BE_ROOT)/$(LOG)/04_route.log fc_shell -f $(BE_ROOT)/scripts/pnr/04_route.tcl
	@! grep -E "^Error|stopped at" $(LOG)/04_route.log
finish:
	$(call RUN,run_pnr) $(RT) $(BE_ROOT)/$(LOG)/05_finish.log fc_shell -f $(BE_ROOT)/scripts/pnr/05_finish.tcl
	@! grep -E "^Error|stopped at" $(LOG)/05_finish.log

pnr: floorplan place cts route finish

fm_pnr:
	rm -rf $(W)/run_fm_pnr
	$(call RUN,run_fm_pnr) FM_IMPL=pnr $(RT) $(BE_ROOT)/$(LOG)/fm_pnr.log fm_shell -f $(BE_ROOT)/scripts/fm/fm.tcl
	@grep -q "FM_RESULT(pnr) = SUCCEEDED" $(LOG)/fm_pnr.log

sta:
	$(call RUN,run_sta) $(RT) $(BE_ROOT)/$(LOG)/pt_signoff.log pt_shell -f $(BE_ROOT)/scripts/sta/pt_signoff.tcl
	@grep "PT_SIGNOFF" $(LOG)/pt_signoff.log

# Post-layout GLS: netlist + Nangate Verilog models (tie-cell fix, BE-05) + SDF.
# +define+TETRAMAX removes the ng_xbuf "SDF logic" of the Nangate models, which
# drives the cell's own RN/SN input port and locks async resets at X in VCS (BE-16).
gls:
	rm -rf $(W)/run_gls
	$(call RUN,run_gls) $(TMO) vcs -full64 -sverilog -timescale=1ns/1ps +define+TETRAMAX +neg_tchk -negdelay \
	  +lint=TFIPC-L -debug_access+r \
	  -sdf $(GLS_SDF):tb_gls.dut:$(BE_ROOT)/outputs/sta/afib_target_top.sdf +sdfverbose \
	  -v $(BE_ROOT)/tech/nangate45/verilog/NangateOpenCellLibrary.tiefix.v \
	  $(BE_ROOT)/outputs/pnr/afib_target_top.pnr.v $(BE_ROOT)/scripts/gls/tb_gls.sv \
	  -top tb_gls -o simv_gls -l $(BE_ROOT)/$(LOG)/gls_comp.log > /dev/null 2>&1 < /dev/null
	cd $(W)/run_gls && $(TMO) ./simv_gls +VEC_DIR=$(GLS_VEC) +NWIN=$(GLS_NWIN) +SAIF_WIN=$(GLS_SAIF) \
	  -l $(BE_ROOT)/$(LOG)/gls_sim.log > /dev/null 2>&1 < /dev/null
	@grep -E "GLS (SUMMARY|RESULT)" $(LOG)/gls_sim.log
	@grep -q "GLS RESULT: PASSED" $(LOG)/gls_sim.log

# [v18 only, absent in hw/af/backend] Zero-delay GLS of the post-route netlist:
# no SDF, all cell/specify delays forced to zero, timing checks off. Same netlist,
# models, testbench and vectors as 'gls'; separates function from timing.
GLS_ZD_NWIN ?= $(GLS_NWIN)
gls_zd:
	rm -rf $(W)/run_gls_zd
	$(call RUN,run_gls_zd) $(TMO) vcs -full64 -sverilog -timescale=1ns/1ps +define+TETRAMAX +delay_mode_zero +notimingcheck \
	  -v $(BE_ROOT)/tech/nangate45/verilog/NangateOpenCellLibrary.tiefix.v \
	  $(BE_ROOT)/outputs/pnr/afib_target_top.pnr.v $(BE_ROOT)/scripts/gls/tb_gls.sv \
	  -top tb_gls -o simv_gls -l $(BE_ROOT)/$(LOG)/gls_zd_comp.log > /dev/null 2>&1 < /dev/null
	cd $(W)/run_gls_zd && $(TMO) ./simv_gls +VEC_DIR=$(GLS_VEC) +NWIN=$(GLS_ZD_NWIN) \
	  -l $(BE_ROOT)/$(LOG)/gls_zd_sim.log > /dev/null 2>&1 < /dev/null
	@grep -E "GLS (SUMMARY|RESULT)" $(LOG)/gls_zd_sim.log
	@grep -q "GLS RESULT: PASSED" $(LOG)/gls_zd_sim.log

# Hold-corner GLS: min SDF values, first 4 windows, separate run dir and logs.
gls_min:
	rm -rf $(W)/run_gls_min
	$(call RUN,run_gls_min) $(TMO) vcs -full64 -sverilog -timescale=1ns/1ps +define+TETRAMAX +neg_tchk -negdelay \
	  +lint=TFIPC-L -sdf min:tb_gls.dut:$(BE_ROOT)/outputs/sta/afib_target_top.sdf \
	  -v $(BE_ROOT)/tech/nangate45/verilog/NangateOpenCellLibrary.tiefix.v \
	  $(BE_ROOT)/outputs/pnr/afib_target_top.pnr.v $(BE_ROOT)/scripts/gls/tb_gls.sv \
	  -top tb_gls -o simv_gls -l $(BE_ROOT)/$(LOG)/gls_min_comp.log > /dev/null 2>&1 < /dev/null
	cd $(W)/run_gls_min && $(TMO) ./simv_gls +VEC_DIR=$(GLS_VEC) +NWIN=4 \
	  -l $(BE_ROOT)/$(LOG)/gls_min_sim.log > /dev/null 2>&1 < /dev/null
	@grep -E "GLS (SUMMARY|RESULT)" $(LOG)/gls_min_sim.log
	@grep -q "GLS RESULT: PASSED" $(LOG)/gls_min_sim.log

# Activity-based power of one inference window (SAIF from GLS window GLS_SAIF).
power:
	$(call RUN,run_power) $(RT) $(BE_ROOT)/$(LOG)/pt_power.log pt_shell -f $(BE_ROOT)/scripts/sta/pt_power.tcl
	@grep "PT_POWER" $(LOG)/pt_power.log

summary:
	@echo "== Synthesis";  grep -E "Setup\)|Hold\)|Cell Area \(netlist\)" reports/syn/qor.rpt || true
	@echo "== Formality";  grep -h "FM_RESULT" $(LOG)/fm_syn.log $(LOG)/fm_pnr.log 2>/dev/null || true
	@echo "== Route";      grep -E "Total number of DRCs|open nets" reports/finish/check_routes.rpt || true
	@echo "== LVS";        grep -E "short|open nets|floating" reports/finish/check_lvs.rpt || true
	@echo "== Signoff STA"; grep "PT_SIGNOFF" $(LOG)/pt_signoff.log || true
	@echo "== GLS";        grep -E "GLS (SUMMARY|RESULT)" $(LOG)/gls_sim.log 2>/dev/null || true
	@echo "== GLS min";    grep -E "GLS (SUMMARY|RESULT)" $(LOG)/gls_min_sim.log 2>/dev/null || true
	@echo "== Power";      grep "PT_POWER" $(LOG)/pt_power.log 2>/dev/null || true

clean:
	rm -rf work outputs reports
