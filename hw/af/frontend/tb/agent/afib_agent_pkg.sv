// =============================================================================
// Copyright (c) 2026 VentiSoC Project
// SPDX-License-Identifier: Apache-2.0
// =============================================================================
/*
   Package: afib_agent_pkg

   Serial host agent of the AFib accelerator (vPlan Rev. 2.0 Section 3,
   Tables 6 and 7): configuration, stimulus item, observed transactions,
   sequencer, driver, pin monitor and agent.

   IEEE 1800.2-2020 practices applied throughout:
      - factory registration for every class (`uvm_object_utils /
        `uvm_component_utils), no field macros (explicit do_copy, do_compare,
        convert2string for speed and control);
      - configuration through one config object per agent (uvm_config_db),
        virtual interfaces never fetched by sequences;
      - analysis ports for every observation, no direct calls across
        components;
      - the monitor is fully passive and works in passive agents.
*/
package afib_agent_pkg;

  import uvm_pkg::*;
  `include "uvm_macros.svh"
  import afib_pkg::*;

  // ---------------------------------------------------------------------------
  // Group: Types
  // ---------------------------------------------------------------------------

  // Enum: afib_rst_kind_e
  // Reset-injection point carried by a stimulus item (vPlan Table 6, TP13).
  //   RST_NONE       - no reset.
  //   RST_MID_BYTE   - assert rst_n after `rst_bit` bits of the byte (SHIFT_IN).
  //   RST_AFTER_BYTE - assert rst_n `rst_delay` cycles after the last bit.
  //   RST_AT_STATE   - assert rst_n when the FSM is observed in `rst_state`
  //                    (state-targeted, needs the probe interface).
  typedef enum {RST_NONE, RST_MID_BYTE, RST_AFTER_BYTE, RST_AT_STATE} afib_rst_kind_e;

  // Enum: afib_mon_kind_e
  // Kind of a pin-monitor transaction.
  //   MON_SAMPLE    - one byte accepted by the DUT (8 valid bits after a wake-up).
  //   MON_RESULT    - valid_out pulse, pred_out captured.
  //   MON_RESET     - rst_n asserted (window aborted).
  //   MON_BUSY_DONE - busy fell; `busy_cycles` = length of the busy period.
  typedef enum {MON_SAMPLE, MON_RESULT, MON_RESET, MON_BUSY_DONE} afib_mon_kind_e;

  // Enum: afib_sb_mode_e
  // Scoreboard oracle for a window (vPlan 6.1).
  typedef enum {SB_DPI, SB_FILE} afib_sb_mode_e;

  `include "afib_agent_cfg.sv"
  `include "afib_seq_item.sv"
  `include "afib_mon_txn.sv"
  `include "afib_window_ctx.sv"
  `include "afib_sequencer.sv"
  `include "afib_driver.sv"
  `include "afib_monitor.sv"
  `include "afib_agent.sv"

endpackage : afib_agent_pkg
