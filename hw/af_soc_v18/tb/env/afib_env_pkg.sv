// =============================================================================
// Copyright (c) 2026 VentiSoC Project
// SPDX-License-Identifier: Apache-2.0
// =============================================================================
/*
   Package: afib_env_pkg

   Top-level verification environment of `afib_target_top` (vPlan Rev. 2.0
   Section 3, Figure 1, Table 6): probe monitor, reference models M1 (vector
   files) and M2 (DPI-C), checkpoint scoreboard CP0-CP9 and the functional
   coverage model of Section 7.
*/
package afib_env_pkg;

  import uvm_pkg::*;
  `include "uvm_macros.svh"
  import afib_pkg::*;
  import afib_agent_pkg::*;

  // ---------------------------------------------------------------------------
  // Group: Types and architecture constants (vPlan Table 1)
  // ---------------------------------------------------------------------------

  // Enum: afib_cp_e
  // Scoreboard checkpoints (vPlan Table 3).
  typedef enum {CP0, CP1, CP2, CP3, CP4, CP5, CP6, CP7, CP8, CP9} afib_cp_e;

  // Enum: afib_fsm_ev_e
  // Events published by the probe monitor for coverage.
  //   FSM_TRANS     - state change (from -> to, dwell cycles in `from`).
  //   FSM_RESET     - core reset asserted while in `from`.
  //   FSM_VALID_BUSY- valid_in = 1 while the FSM is in `from` (not IDLE/SHIFT_IN).
  //   FSM_EN0_VALID - valid_in = 1 with en = 0 in IDLE.
  typedef enum {FSM_TRANS, FSM_RESET, FSM_VALID_BUSY, FSM_EN0_VALID} afib_fsm_ev_e;

  localparam int C_OUT_L   [3] = '{C_OUT1, C_OUT2, C_OUT3};
  localparam int C_IN_L    [3] = '{C_IN1, C_IN2, C_IN3};
  // Positions computed by the RTL per conv layer (incl. SPEC-18 discarded ones).
  localparam int CONV_LEN_L[3] = '{1500, 500, 166};
  // Positions consumed by pooling (golden-vector checkpoints).
  localparam int CONSUMED_L[3] = '{1500, 498, 165};
  localparam int POOL_LEN_L[3] = '{500, 166, 55};

  `include "afib_cp_txn.sv"
  `include "afib_fsm_txn.sv"
  `include "afib_env_cfg.sv"
  `include "afib_probe_monitor.sv"
  `include "afib_ref_model.sv"
  `include "afib_scoreboard.sv"
  `include "afib_cov.sv"
  `include "afib_env.sv"

endpackage : afib_env_pkg
