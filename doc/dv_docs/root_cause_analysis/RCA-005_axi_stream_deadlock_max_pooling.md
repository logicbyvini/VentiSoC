# RCA-005: AXI-Stream Deadlock in Max Pooling

| Field | Value |
| :--- | :--- |
| **Record ID** | RCA-005 |
| **Application** | Ventricular Fibrillation (VF) |
| **Date identified** | 2026-10 |
| **Subsystem / module** | `max_pooling_1d.sv` / `cnn_top.sv` |
| **Tools** | Cadence Xcelium / SimVision |
| **Severity** | Blocker (pipeline stall) |
| **Status** | Resolved |

---

**Symptom.** In RTL simulation, layer 1 processed data normally, but layer 2 stayed in `IDLE` forever. `m_axis_tvalid` at the output of the layer-1 max pooling was stuck at `0`, even though layer 2 was ready (`m_axis_tready = 1`).

## 1. Problem Description

The CNN data flow stalled completely at the interface between layer 1 and layer 2. The verification environment showed that the AXI4-Stream handshake never completed because `tvalid` was never asserted. The resulting backpressure cascaded upstream and froze the whole accelerator pipeline.

## 2. Root Cause Analysis

The RTL investigation found **multiple conflicting non-blocking assignments** to `m_axis_tvalid` in the sequential (`always_ff`) block.

When a window finished (`calc_ready = 1`) and the next layer was already ready (`m_axis_tready = 1`), the original code made two conflicting assignments in the same clock cycle:

1. `m_axis_tvalid <= 1'b1;` (outer `if` scope)
2. `m_axis_tvalid <= 1'b0;` (inner handshake `if` scope)

Under SystemVerilog scheduling rules the last non-blocking assignment wins. `m_axis_tvalid` therefore always received `0`, and the valid pulse never reached the next layer.

## 3. Corrective Action (Fix)

The AXI master handshake was decoupled from the sequential state logic. `m_axis_tvalid` and `m_axis_tdata` are now **combinational**, driven directly by the internal "calculation done" flag (`calc_ready`).

**Before (bug):**

```systemverilog
if (calc_ready) begin
    m_axis_tvalid <= 1'b1; // overwritten below
    if (m_axis_tready) begin
        m_axis_tvalid <= 1'b0;
    end
end
```

**After (fix):**

```systemverilog
assign m_axis_tvalid = calc_ready;
// always_ff block
if (calc_ready) begin
    if (m_axis_tready) begin
        calc_ready <= 1'b0;
    end
end
```

## 4. Lessons Learned

- In handshake interfaces such as AXI, deriving the output signals (`valid`, `data`) combinationally from internal state/flags avoids a one-cycle latency and prevents conflicting assignments inside complex sequential blocks.
