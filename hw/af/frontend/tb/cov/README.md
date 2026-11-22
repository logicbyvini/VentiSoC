> **Aviso (2026-11-21):** número de 17/11 (v17, `772D2AC1`; hash inferido de `hw/af/frontend/build/acc_reach_smoke.json:2`, arquivo local não versionado, e do svh no commit `53afa85`, pois o log da regressão não grava o hash). Número vigente (v18, `4EBF3FF6`): 95,25 % bruto. Os waivers abaixo valem só para 772D2AC1. No v18, W1/W2 foram refutados (`doc/ml_spec/evidencias/prove_acc/`) e W3–W5 nunca foram provados; não há número com waivers. Ver `doc/ml_spec/handoff_cap7.md` §9 e §10.

# Functional-coverage waivers — `afib_cov` (vPlan Rev. 2.0, Sections 7 and 8)

`make cov` writes two URG reports of the same merged database `build/cov.vdb`:

| Report                | Exclusions                         | Use                    |
|-----------------------|------------------------------------|------------------------|
| `build/urgReport_raw` | none                               | raw closure            |
| `build/urgReport`     | `tb/cov/afib_cov_waivers.el`       | sign-off (V3 review)   |

The waivers are valid **only** for the parameter export `AFIB_PARAM_HASH32 = 772D2AC1`.
After any change of weights, biases or shifts: re-run `make prove-acc`, re-run the regression and
re-review every entry below.

## Background

`cg_acc.x_layer_bin` puts the final 21-bit accumulator of every Conv output and the FC logit into
`LOW5 / NEG / ZERO / POS / TOP5`. LOW5 and TOP5 are the bottom and top 5 % of the *analytic interval
bound* computed by `afib_cov::compute_reachable()`, which treats every operand of a layer as an
independent variable. Through the pins, however, the Conv2 / Conv3 / FC operands are coupled: they share
the same upstream input samples and pass through ReLU, clamp and MaxPool. So parts of the interval bound
may be structurally unreachable. vPlan 7: *"Bins that remain unreachable are excluded with a written
justification"*. vPlan 8: the evidence is a static computation, a formal proof or a review note.

The bin definitions were **not** changed. Every reachable bin is closed by stimulus:
- Conv1 LOW5/TOP5 are closed by `PAT_W_MATCHED`.
- FC TOP5 is closed by the mined `extreme` window `win_019`, logit +62918 against the edge +62811.
  `tb/scripts/gen_tb_vectors.py` generates that window, and TP07 runs it in file mode.

## Waivers

| ID | Bin | Edge | Interval bound | Best observed (offline¹) | Class | Evidence | Reviewer |
|----|-----|------|----------------|-------------------------|-------|----------|----------|
| AFIB-COV-W1 | conv2 / ACC_TOP5 | ≥ +54773 | +61980 | +24872 | **Unreachable — proven** | Exact MILP of each Conv2 cone of influence. Every channel whose interval bound crosses the edge is checked, over every distinct cone shape: positions 0, 1, 2, 3, interior, 496–499. For each cone, either the LP relaxation bound is below the edge, or `acc ≥ edge` is infeasible (HiGHS). Reproduce with `make prove-acc` → `build/acc_reach.json`. | TBD (pending V3) |
| AFIB-COV-W2 | conv2 / ACC_LOW5 | ≤ −74958 | −82165 | −40603 | **Unreachable — proven** | Same method as W1, with `acc ≤ edge` infeasible. | TBD (pending V3) |
| AFIB-COV-W3 | conv3 / ACC_TOP5 | ≥ +132784 | +147712 | +70362 | **Review note — NOT proven** | Exploratory² LP relaxation for ch0 interior gives 138427, above the edge, so it is not conclusive. Tap decomposition with budgeted infeasibility: 9 of 21 executed tap cones proven, 12 open, the rest of the planned stage-B cones not run, and 4 channel/sense pairs never reached stage B (no MILP dual bound in stage A). Best observed is 53 % of the edge. | TBD (pending V3) |
| AFIB-COV-W4 | conv3 / ACC_LOW5 | ≤ −135933 | −150861 | −32348 | **Review note — NOT proven** | Same status as W3. | TBD (pending V3) |
| AFIB-COV-W5 | fc / ACC_LOW5 | ≤ −46277 | −52337 | −6637; exploratory witness −39278² | **Review note — NOT proven** | Decomposition FC ≥ b_fc + (1/64)·Σ_q m_q − (63/64)·Σ_{w>0} w_c needs m_q ≥ −50546 per Pool3 position. The infeasibility MILPs for q = 0, 27, 54 were still OPEN after 3600 s. | TBD (pending V3) |

¹ *Best observed* comes from one offline pass of the bit-true model over the clinical set, the
synthetic set and three static patterns (all −128, all +127, alternating). It does **not** include
the DPI random windows of the regression. The merged URG database gives only the bin hits, not the
extreme values.

² *Exploratory*: these numbers came from development scripts outside the repo and are not reproducible
from it. The repo's `prove_acc_reach.py --attempt-conv3 / --attempt-fc` paths port the same methods
(tap decomposition with budgeted infeasibility; per-Pool3 decomposition). They have only been
smoke-run with a 5 s limit, which proves nothing, and have not yet reproduced the numbers above.

The review-note waivers (W3–W5) need a reviewer decision before V3. If any of them is rejected, one of
these is required instead:
- an exact proof (a longer `make prove-acc` run with `--attempt-conv3` / `--attempt-fc`), or
- a stimulus that reaches the bin.

## Coverage numbers at the time of writing (57/57 runs, seeds 1 2 3)

- Raw (no exclusions): GROUP **99.17 %**
- Proven waivers only (W1, W2): GROUP **99.44 %**
- All waivers (W1–W5): GROUP **100.00 %**
