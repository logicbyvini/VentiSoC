// =============================================================================
// Válido só para 772D2AC1. No v18, W1/W2 foram refutados (RTL: afib_acc_witness,
// 16bf0d8) e W3–W5 nunca foram provados; ver doc/ml_spec/handoff_cap7.md §10.
// -----------------------------------------------------------------------------
// afib_cov_waivers.el - functional-coverage waivers (vPlan Rev. 2.0 Section 8, waiver policy)
//
// Applied by `make cov` (build/urgReport); build/urgReport_raw is the same
// database without exclusions. Details, evidence and reproduction steps:
// tb/cov/README.md. Valid ONLY for the parameter export AFIB_PARAM_HASH32 =
// 772D2AC1: re-run `make prove-acc` and re-review after any weight change.
//
// cg_acc x_layer_bin bins are 5 % slices of the ANALYTIC interval bound of
// afib_cov::compute_reachable (every operand independently at its extreme).
//
//   ID            Bin               Class                          Reviewer
//   AFIB-COV-W1   conv2/ACC_TOP5    unreachable - PROVEN (MILP)    TBD (pending V3 review)
//   AFIB-COV-W2   conv2/ACC_LOW5    unreachable - PROVEN (MILP)    TBD (pending V3 review)
//   AFIB-COV-W3   conv3/ACC_TOP5    review note - NOT proven       TBD (pending V3 review)
//   AFIB-COV-W4   conv3/ACC_LOW5    review note - NOT proven       TBD (pending V3 review)
//   AFIB-COV-W5   fc/ACC_LOW5       review note - NOT proven       TBD (pending V3 review)
// =============================================================================
CHECKSUM: "2405127445 2057168982"
ANNOTATION: "AFIB-COV-W1/W2 (PROVEN, hash 772D2AC1): Conv2 acc cannot reach the 5% edges (>= 54773 / <= -74958); exact MILP of every cone shape infeasible (make prove-acc). AFIB-COV-W3/W4 (REVIEW NOTE, not proven): Conv3 edges >= 132784 / <= -135933, offline observed [-32348, 70362], exploratory LP bound ch0 138427, tap-MILP 9/21 cones proven (incomplete). Reviewer TBD"
covergroup afib_env_pkg::afib_cov::cg_acc
	coveritem "x_layer_bin"
		bins {{"conv2"}, {"auto_ACC_LOW5","auto_ACC_TOP5"}}, {{"conv3"}, {"auto_ACC_LOW5","auto_ACC_TOP5"}}
CHECKSUM: "2405127445 2057168982"
ANNOTATION: "AFIB-COV-W5 (REVIEW NOTE, not proven, hash 772D2AC1): FC logit edge <= -46277; exploratory witness -39278 (offline tile search), per-Pool3 decomposition MILP open after 3600 s. Reviewer TBD"
covergroup afib_env_pkg::afib_cov::cg_acc
	coveritem "x_layer_bin"
		bins {{"fc"}, {"auto_ACC_LOW5"}}
CHECKSUM: "2405127445 2057168982"
ANNOTATION: "AFIB-COV-W1..W4 (see definition entry above)"
covergroup_instance "afib_env_pkg::tb_afib_top.m_inst.obj.cg_acc"
	coveritem "x_layer_bin"
		bins {{"conv2"}, {"auto_ACC_LOW5","auto_ACC_TOP5"}}, {{"conv3"}, {"auto_ACC_LOW5","auto_ACC_TOP5"}}
CHECKSUM: "2405127445 2057168982"
ANNOTATION: "AFIB-COV-W5 (see definition entry above)"
covergroup_instance "afib_env_pkg::tb_afib_top.m_inst.obj.cg_acc"
	coveritem "x_layer_bin"
		bins {{"fc"}, {"auto_ACC_LOW5"}}
