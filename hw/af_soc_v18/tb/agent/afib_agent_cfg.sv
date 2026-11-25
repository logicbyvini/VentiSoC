// =============================================================================
// Class: afib_agent_cfg
//
// Configuration of <afib_agent>. Created by the test, distributed through
// uvm_config_db under the key "cfg".
//
// Host-interface knobs (vPlan 2.5):
//   first_bit_offset - A2 / SPEC-01: cycles between the wake-up edge
//                      (`en && valid_in` in IDLE) and the edge that samples
//                      bit 7. 0 when the RTL samples the MSB on the wake-up
//                      edge (afib_pkg::MSB_ON_WAKE = 1), 1 otherwise. Used by
//                      both driver and monitor, so both follow the RTL choice.
//   rst_sync_stages  - SPEC-12: reset-release synchroniser depth inside the DUT.
//                      The monitor ignores the pins during these cycles and the
//                      driver never starts a byte before they elapse.
// =============================================================================
class afib_agent_cfg extends uvm_object;
  `uvm_object_utils(afib_agent_cfg)

  // Variable: vif
  // Pin interface (mandatory).
  virtual afib_if vif;

  // Variable: probe_vif
  // Optional read-only white-box view, used only for state-targeted reset
  // injection (RST_AT_STATE, TP13). Never used to decide protocol timing.
  virtual afib_probe_if probe_vif;

  uvm_active_passive_enum is_active = UVM_ACTIVE;

  int unsigned first_bit_offset = afib_pkg::MSB_ON_WAKE ? 0 : 1;
  int unsigned rst_sync_stages  = 2;
  // Variable: post_rst_idle
  // Additional idle cycles the driver waits after the synchroniser.
  int unsigned post_rst_idle    = 2;
  // Variable: rst_state_timeout
  // Max cycles waiting for the target state of RST_AT_STATE.
  int unsigned rst_state_timeout = 4000;

  function new(string name = "afib_agent_cfg");
    super.new(name);
  endfunction

  virtual function string convert2string();
    return $sformatf("active=%s first_bit_offset=%0d rst_sync_stages=%0d probe_vif=%s",
                     is_active.name(), first_bit_offset, rst_sync_stages,
                     (probe_vif == null) ? "no" : "yes");
  endfunction
endclass : afib_agent_cfg
