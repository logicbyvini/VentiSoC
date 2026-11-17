# RCA-XXX: [Short Title of the Anomaly]

| Field | Value |
| :--- | :--- |
| **Record ID** | RCA-XXX (VF verification) or AF-ML-RCA-XXX (AF training) |
| **Date identified** | YYYY-MM-DD |
| **Subsystem / module** | `rtl/...`, `uvm_tb/...` or `src/...` |
| **Tools** | Cadence IMC / Xcelium / SimVision / Synopsys VCS / Python |
| **Severity** | Blocker / High / Medium / Low |
| **Status** | [ ] Open  [ ] Under investigation  [x] Resolved / Closed |

---

## 1. Problem Description
[Objective account of what failed: assertion fired, coverage not closed, handshake deadlock, metric collapse, etc.]

## 2. Root Cause Analysis
[Physical or logical explanation of why it failed. Short code excerpts or logs.]

## 3. Corrective Action (Fix)
[Code diff, new constraint, timing or protocol change, new hyperparameters.]

## 4. Closure Evidence (Validation)
[IMC/URG screenshot at 100 %, log with 0 UVM_ERROR and scoreboard MATCH, metrics report, etc.]

---

File name: `RCA-XXX_<short_snake_case_title>.md`.
