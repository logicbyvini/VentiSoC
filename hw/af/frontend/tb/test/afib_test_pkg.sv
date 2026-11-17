// =============================================================================
// Copyright (c) 2026 VentiSoC Project
// SPDX-License-Identifier: Apache-2.0
// =============================================================================
/*
   Package: afib_test_pkg

   Sequence library and top-level test library of vPlan Rev. 2.0 Table 8.
   Test class names are the testpoint test names of the vPlan, so the
   regression list is directly traceable (+UVM_TESTNAME=<vPlan name>):

   | TP   | Test                         | Stage | Oracle |
   |------|------------------------------|-------|--------|
   | TP01 | afib_smoke_byte              | V1    | CP0    |
   | TP02 | afib_smoke_zero_window       | V1    | file   |
   | TP03 | afib_smoke_ecg_window        | V1    | file   |
   | TP04 | afib_deser_patterns          | V1    | CP0    |
   | TP05 | afib_golden_ecg              | V2    | file   |
   | TP06 | afib_random_window           | V2    | DPI    |
   | TP07 | afib_extreme_window          | V2    | DPI    |
   | TP08 | afib_pad_flush_impulse       | V2    | file + DPI |
   | TP09 | afib_pool_remainder          | V2    | DPI    |
   | TP10 | afib_inter_byte_gap          | V2    | DPI    |
   | TP11 | afib_valid_in_while_busy     | V2    | DPI    |
   | TP12 | afib_en_ctrl                 | V2    | DPI    |
   | TP13 | afib_reset_any_state         | V2    | file   |
   | TP14 | afib_multi_window            | V2    | file   |
   | TP15 | afib_clock_gating            | V2    | DPI    |
   | TP16 | afib_latency_budget          | V2    | DPI    |
   | TP17 | afib_logit_boundary          | V3    | file   |
   | TP21 | static_param_check           | V1    | static |
   | TP23 | param_consistency            | V1    | hash   |

   TP18-TP20 (unit_mac_exhaustive, unit_requant_exhaustive, unit_maxpool)
   are block-level benches and TP22 (gls_smoke) reruns TP02/TP03/TP13 on the
   netlist; they are outside this top-level environment.
*/
package afib_test_pkg;

  import uvm_pkg::*;
  `include "uvm_macros.svh"
  import afib_pkg::*;
  import afib_agent_pkg::*;
  import afib_env_pkg::*;

  `include "afib_vseq_lib.sv"
  `include "afib_base_test.sv"
  `include "afib_tests.sv"

endpackage : afib_test_pkg
