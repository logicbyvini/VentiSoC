# RCA-001: Ghost Transaction in the AXI4-Stream UVM Driver

| Field | Value |
| :--- | :--- |
| **Record ID** | RCA-001 |
| **Application** | Ventricular Fibrillation (VF) |
| **Subsystem / module** | `hw/vf/frontend/uvm_tb/fc_driver.sv` |
| **Tools** | Cadence Xcelium / SimVision |
| **Severity** | High |
| **Status** | Resolved |

---

## 1. Problem Description

In the stand-alone test of `fully_connected_layer` (19 input features → 3 output logits), the UVM environment ended the simulation "successfully" (`0 UVM_ERROR`), but the scoreboard never ran its prediction and comparison.

The logs showed that the UVM monitor captured only **18 transactions**. The RTL FSM stayed locked waiting for the 19th sample.

## 2. Root Cause Analysis

The fault was a synchronization problem in the way the active driver (`fc_driver.sv`) injected data:

- The `uvm_test` started the sequence at a fixed time (`#50ns`).
- The driver received the item and immediately drove the virtual-interface pins (`tvalid <= 1`) asynchronously to the clock.
- At the next rising edge (`55ns`) the driver saw the handshake complete and dropped `tvalid`.
- The RTL and the monitor are synchronous and sample right after the clock edge. `tvalid` was high for too short a time on the bus, so the first sample was lost (a "ghost transaction").

## 3. Corrective Action (Fix)

To align the driver with the RTL clock domain and follow the AXI4-Stream protocol, the driver's `run_phase` now waits for one clocking-block event before it starts driving.

**Fixed code (`fc_driver.sv`):**

```systemverilog
virtual task run_phase(uvm_phase phase);
    vif.cb.tvalid <= 1'b0;
    vif.cb.tdata  <= '0;

    // FIX: mandatory synchronous alignment before the first transfer
    @(vif.cb);

    forever begin
        seq_item_port.get_next_item(req);
        repeat (req.delay_cycles) @(vif.cb);

        vif.cb.tdata  <= req.tdata;
        vif.cb.tvalid <= 1'b1;

        do begin
            @(vif.cb);
        end while (vif.cb.tready !== 1'b1);

        vif.cb.tvalid <= 1'b0;
        vif.cb.tdata  <= 'x;
        seq_item_port.item_done();
    end
endtask
```

## 4. Closure Evidence (Validation)

After the fix the monitor recorded all 19 transactions. The DUT computed the 3 class logits, and the scoreboard's reference predictor confirmed a bit-exact match.
