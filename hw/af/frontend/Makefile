# ==============================================================================
# AFib accelerator - UVM verification flow (Synopsys VCS / Verdi)
# vPlan: doc/hw_docs/vplan_af/af_vplan.tex (AFIB_ASIC_VERIF_PLAN Rev. 2.0)
#
#   make vectors                 C header (M2) + synthetic M1 vector set from rtl/afib_params.svh
#   make comp                    compile RTL + TB + DPI-C model
#   make sim TEST=<name> [SEED=<n>] [VEC_DIR=<dir>] [PLUSARGS="..."]
#   make regress [SEEDS="1 2 3"] [JOBS=n]  V1 / V2 / V3 regression, summary in build/regress.log
#   make cov                     URG reports of build/cov.vdb: build/urgReport_raw and build/urgReport (waivers applied)
#   make verdi                   open waves (compile/sim with DUMP=1)
#   make verdi-cov               open build/cov.vdb in Verdi with the waivers of build/urgReport
#   make prove-acc               reachability proofs of the cg_acc 5 % bins (waiver evidence, needs scipy;
#                                exit != 0 if a PROVEN waiver is not proven)
#
# Clinical vectors (TP03 / TP05 / TP17): exported by afib_export_ext/export_weights.py from the
# labeled test split. When CLIN_VEC_DIR exists, `regress` runs CLIN_TESTS against it (TP05 needs the
# dataset label for cg_classifier TP/TN/FP/FN, TP17 needs windows mined for logit in {-1, 0, +1});
# the other tests keep the synthetic set. Override with CLIN_VEC_DIR=<dir> or CLIN_VEC_DIR= to disable.
# ==============================================================================

BUILD    ?= build
GEN      := $(BUILD)/gen
VEC_DIR  ?= $(GEN)/tb_vectors
SIMV     := $(BUILD)/simv
TEST     ?= afib_smoke_zero_window
SEED     ?= 1
SEEDS    ?= 1 2 3
VERB     ?= UVM_LOW
COV      ?= 1
DUMP     ?= 0
PLUSARGS ?=
PYTHON   ?= python3
CLIN_VEC_DIR ?= ../../../ml/af/target_hw/src/tb_vectors
CLIN_TESTS   := afib_smoke_ecg_window afib_golden_ecg afib_logit_boundary

V1_TESTS := static_param_check param_consistency afib_smoke_byte afib_deser_patterns \
            afib_smoke_zero_window afib_smoke_ecg_window
V2_TESTS := afib_golden_ecg afib_random_window afib_extreme_window afib_pad_flush_impulse \
            afib_pool_remainder afib_inter_byte_gap afib_valid_in_while_busy afib_en_ctrl \
            afib_reset_any_state afib_multi_window afib_clock_gating afib_latency_budget
V3_TESTS := afib_logit_boundary
TESTS    := $(V1_TESTS) $(V2_TESTS) $(V3_TESTS)

VCS_FLAGS := -full64 -sverilog -ntb_opts uvm-ieee-2020 -timescale=1ns/1ps -lca -kdb \
             -debug_access+all -assert svaext -f tb/afib_tb.f -top tb_afib_top \
             afib_export_ext/afib_ref_model.c -CFLAGS "-I$(abspath $(GEN)) -std=c99 -O2" \
             -Mdir=$(BUILD)/csrc -o $(SIMV) -l $(BUILD)/comp.log
ifeq ($(COV),1)
VCS_FLAGS += -cm line+cond+fsm+tgl+branch+assert -cm_dir $(BUILD)/cov.vdb
endif
ifeq ($(DUMP),1)
VCS_FLAGS += +define+AFIB_DUMP
endif

RUN_DIR   = $(BUILD)/run/$(TEST)_$(SEED)
SIM_FLAGS = +UVM_TESTNAME=$(TEST) +ntb_random_seed=$(SEED) +UVM_VERBOSITY=$(VERB) \
            +AFIB_VEC_DIR=$(abspath $(VEC_DIR)) $(PLUSARGS)
ifeq ($(COV),1)
SIM_FLAGS += -cm line+cond+fsm+tgl+branch+assert -cm_dir $(abspath $(BUILD)/cov.vdb) -cm_name $(TEST)_$(SEED)
endif

.PHONY: all vectors comp sim regress cov verdi verdi-cov prove-acc clean

all: comp sim

$(GEN)/afib_params.h: rtl/afib_params.svh tb/scripts/gen_tb_vectors.py afib_export_ext/afib_golden.py
	$(PYTHON) tb/scripts/gen_tb_vectors.py --svh rtl/afib_params.svh --golden afib_export_ext --out $(GEN)
	@# VCS does not track afib_params.h: drop its incremental cache so comp rebuilds the DPI model
	@rm -rf $(BUILD)/csrc $(BUILD)/simv.daidir $(SIMV)

vectors: $(GEN)/afib_params.h

comp: $(GEN)/afib_params.h
	@mkdir -p $(BUILD)
	vcs $(VCS_FLAGS)

sim:
	@mkdir -p $(RUN_DIR)
	@rm -f $(RUN_DIR)/sim.log
	cd $(RUN_DIR) && $(abspath $(SIMV)) $(SIM_FLAGS) -l sim.log

# Runs every test with every seed; one line per run in build/regress.log. A run whose UVM test never
# started (simulator / license failure, stdout kept in build/run/<test>_<seed>.stdout.log) is retried
# once and reported as INFRA, never as a test result. JOBS=<n> runs n sims in
# parallel (each writes its own test into build/cov.vdb). Coverage of previous regressions is
# discarded first so `make cov` reports exactly this regression.
JOBS ?= 1
regress: comp
	@rm -f $(BUILD)/regress.log
	@rm -rf $(BUILD)/cov.vdb/snps/coverage/db/testdata
	@mkdir -p $(BUILD)/run
	@for t in $(TESTS); do for s in $(SEEDS); do echo "$$t $$s"; done; done | \
	 xargs -P $(JOBS) -n 2 sh -c ' \
	  t=$$0; s=$$1; vd=$(VEC_DIR); \
	  case " $(CLIN_TESTS) " in *" $$t "*) [ -n "$(CLIN_VEC_DIR)" ] && [ -f "$(CLIN_VEC_DIR)/windows.list" ] && vd=$(CLIN_VEC_DIR);; esac; \
	  rd=$(BUILD)/run/$${t}_$$s; \
	  for try in 1 2; do \
	    $(MAKE) --no-print-directory sim TEST=$$t SEED=$$s VERB=UVM_NONE VEC_DIR=$$vd > $$rd.stdout.log 2>&1; \
	    grep -q "UVM/RELNOTES" $$rd/sim.log 2>/dev/null && break; sleep 30; \
	  done; \
	  if grep -q "TEST PASSED" $$rd/sim.log 2>/dev/null; then r=PASS; \
	  elif grep -q "UVM/RELNOTES" $$rd/sim.log 2>/dev/null; then r=FAIL; else r=INFRA; fi; \
	  echo "$$r $$t seed=$$s vec=$$vd" | tee -a $(BUILD)/regress.log'
	@echo "passed: $$(grep -c ^PASS $(BUILD)/regress.log) / $$(wc -l < $(BUILD)/regress.log)"

# Two reports of the same merged database: raw (no exclusions) and sign-off (reviewed waivers of
# tb/cov/afib_cov_waivers.el applied; every waiver carries ID, reason, evidence, reviewer).
WAIVERS ?= tb/cov/afib_cov_waivers.el
# Guard: the waivers are applied only when every "hash XXXXXXXX" of $(WAIVERS) equals AFIB_PARAM_HASH32
# of rtl/afib_params.svh. Otherwise only the raw report is written and a previous build/urgReport is
# moved to build/urgReport.STALE, so no old waived report is left behind.
SVH_HASH   = $(shell sed -n "s/.*AFIB_PARAM_HASH32 *= *32'h\([0-9A-Fa-f_]*\).*/\1/p" rtl/afib_params.svh | tr -d _ | tr a-f A-F)
EL_HASHES  = $(if $(WAIVERS),$(shell grep -o 'hash [0-9A-Fa-f]\{8\}' $(WAIVERS) | cut -d' ' -f2 | tr a-f A-F | sort -u))
WAIVERS_OK = $(if $(and $(WAIVERS),$(SVH_HASH),$(EL_HASHES)),$(if $(filter-out $(SVH_HASH),$(EL_HASHES)),,1))
cov:
	urg -dir $(BUILD)/cov.vdb -format both -report $(BUILD)/urgReport_raw
ifeq ($(WAIVERS_OK),1)
	urg -dir $(BUILD)/cov.vdb -elfile $(WAIVERS) -format both -report $(BUILD)/urgReport
else
	@echo "WAIVERS GUARD: '$(WAIVERS)' is for [$(EL_HASHES)], svh is $(SVH_HASH): waivers NOT applied, only the raw report"
	@if [ -d $(BUILD)/urgReport ]; then rm -rf $(BUILD)/urgReport.STALE; mv $(BUILD)/urgReport $(BUILD)/urgReport.STALE; \
	  echo "WAIVERS GUARD: previous $(BUILD)/urgReport moved to $(BUILD)/urgReport.STALE"; fi
endif
	@echo "raw    : $$(grep -A2 'Total Groups Coverage Summary' $(BUILD)/urgReport_raw/dashboard.txt | tail -1)"
ifeq ($(WAIVERS_OK),1)
	@echo "waived : $$(grep -A2 'Total Groups Coverage Summary' $(BUILD)/urgReport/dashboard.txt | tail -1)"
endif

verdi:
	verdi -ssf $(RUN_DIR)/afib_waves.fsdb &

# Same waivers and same hash guard as build/urgReport (WAIVERS= to open the raw database).
verdi-cov:
ifneq ($(WAIVERS_OK),1)
	@echo "WAIVERS GUARD: '$(WAIVERS)' is for [$(EL_HASHES)], svh is $(SVH_HASH): opening the raw database"
endif
	verdi -cov -covdir $(BUILD)/cov.vdb $(if $(WAIVERS_OK),-elfile $(WAIVERS)) &

# Evidence of the cg_acc waivers (tb/env/afib_cov.sv, AFIB-COV-W*): exact MILP / LP bounds of the
# Conv2 / Conv3 / FC accumulator cones against the 5 % bin edges of afib_cov::acc_bin.
# Exit != 0 unless every PROVEN waiver of $(WAIVERS) (header table) is proven for this svh (hash).
# PROVE_FLAGS: extra options, e.g. --attempt-conv3, --require-proven <bins> (override).
PROVE_FLAGS ?=
prove-acc:
	@mkdir -p $(BUILD)
	$(PYTHON) tb/scripts/prove_acc_reach.py --svh rtl/afib_params.svh --out $(BUILD)/acc_reach.json \
	  $(if $(WAIVERS),--waivers $(WAIVERS)) $(PROVE_FLAGS)

clean:
	rm -rf $(BUILD) simv* csrc *.log ucli.key vc_hdrs.h DVEfiles verdiLog novas* *.vpd *.fsdb
