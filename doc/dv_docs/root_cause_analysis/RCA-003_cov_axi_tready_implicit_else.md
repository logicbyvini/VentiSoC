# RCA-003: Missing Backpressure Coverage (Implicit Else) on the AXI-Stream Interface

| Field | Value |
| :--- | :--- |
| **Record ID** | RCA-003 (formerly BUG-001) |
| **Application** | Ventricular Fibrillation (VF) |
| **Subsystem / module** | `rtl/conv_layer.sv` (instances `conv1`, `conv2`, `conv3`) |
| **Test environment** | UVM testbench (`hw/vf/frontend/uvm_tb/`) |
| **Tools** | Cadence IMC (Integrated Metrics Center) / Xcelium |
| **Affected metric** | Code coverage: block / branch |
| **Severity** | High (risk of a hang or data loss in silicon) |
| **Status** | Root cause identified |

---

## 1. Problem Description

The code-coverage analysis in **Cadence IMC** found a critical hole in the FSM of the convolutional-layer controller (`conv_layer.sv`), in the exit from the `DONE` state.

Code under analysis:

```systemverilog
91   DONE: begin
92       m_axis_tvalid = 1'b1;
93       if (m_axis_tready) next_state = IDLE;
94   end
```

The tool inferred an implicit conditional block (**Block 30: implicit else**) for line 93. That block had **0 % coverage** across the functional regressions.

## 2. Evidence (Cadence IMC)

### 2.1 Block analysis of instance `cnn_top.conv1`

The `DONE` state was reached (Block 28, score 1) and the true branch (`m_axis_tready == 1'b1`) was exercised (Block 29, score 1). The implicit else branch never received any stimulus (Block 30, score 0).

![Cadence IMC - implicit else failure](https://github.com/user-attachments/assets/9ea13564-f3c4-45bc-9f35-1d45ee412bb0)

### 2.2 Multi-instance propagation (`conv1`, `conv2`, `conv3`)

The hierarchical analysis showed the same pattern in every convolutional core of the pipeline. The gap is not a local issue of one instance; it is a systematic weakness of the stimulus environment.

![Cadence IMC - multi-instance coverage analysis](https://github.com/user-attachments/assets/712bc4df-c4c7-45ff-9a37-5f876292f38e)

## 3. Root Cause Analysis

1. **Ideal-receiver assumption in the testbench.** The AXI-Stream receiver in the UVM environment held `m_axis_tready` permanently high (`1'b1`).
2. **No bus stress.** The DUT never ran under backpressure, so it never stayed in `DONE` with `m_axis_tready == 1'b0`.
3. **How the EDA tool maps it.** Without an explicit `else` for line 93, the Cadence tools create an implicit branch that holds the current state when the condition is false. That branch was never exercised.

## 4. Tape-out Risk Assessment

- **Unverified behavior.** In silicon, if the receiver (e.g. a DMA, output FIFO or external bus) drops `tready` because of contention, the FSM must hold the data stable and keep `m_axis_tvalid = 1'b1` without corrupting its state.
- **Impact.** Assuming an ideal receiver during verification hides potential deadlocks and does not exercise the AMBA AXI-Stream protocol, so compliance cannot be claimed for fabrication.

## 5. Proposed Fix

A coverage waiver (`.vRefine` exclusion) is rejected. The verification environment is fixed instead:

1. **Random backpressure injection.** Change the UVM sequence/driver that consumes the AXI-Stream output so that it drops `tready` periodically and pseudo-randomly:
   ```systemverilog
   // Reactive delay control in the UVM slave driver
   constraint c_axi_backpressure {
       tready_delay dist { 0 := 70, [1:4] := 30 };
   }
   ```
2. **Acceptance criterion.** 100 % coverage of Block 30 (green in IMC) in every convolutional instance after the regression is re-run.

## 6. Appendix: Xcelium Operating Note (`*E,NOSTUP`)

While reloading the coverage database, the simulator returned:

```text
xrun: *E,NOSTUP: A problem was detected in the setup for simulation.
Simulation can be done only after successfully completing design file parsing and elaboration.
```

- **Cause.** `xrun -R` (run from snapshot) was executed after a failed compilation/elaboration. When parsing fails, no valid executable snapshot is written to `xcelium.d/`.
- **Resolution.** Fix every syntax error before starting the simulation step.
