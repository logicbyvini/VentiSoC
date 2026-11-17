# RCA-002: Conv3 → FC Bus-Width Mismatch (Coverage Bottleneck and FC Serialization)

| Field | Value |
| :--- | :--- |
| **Record ID** | RCA-002 |
| **Application** | Ventricular Fibrillation (VF) |
| **Subsystem / module** | `cnn_top.sv`, `gen_bn_pool3`, `fully_connected_layer.sv` |
| **Tools** | Cadence IMC (Integrated Metrics Center), SimVision / Xcelium |
| **Severity** | Blocker (wrong predictions) |
| **Status** | Resolved: `axis_parallel_to_serial.sv` is instantiated as `u_p2s` in `cnn_top.sv` |

---

## 1. Problem Description

The code-coverage analysis in **Cadence IMC** showed an anomaly in the instances of the third convolutional layer (`gen_bn_pool3`):

- **Average coverage** below target (about 30 % to 48 %).
- **Toggle coverage** around **1.11 %**.
- **Unusual behavior:** instances `0` to `18` of the third layer showed almost no activity on their signal buses, which pointed to missing stimulus or dead logic.

## 2. Root Cause Analysis

Inspection of the RTL (`cnn_top.sv`) and the classifier (`fully_connected_layer.sv`) found a **data-width and data-rate mismatch**:

1. **Structural width mismatch.**
   - The output of layer 3 (`c3_avg`) carries **19 channels** of 16 bits each in parallel: a flat **304-bit** bus in a single transfer.
   - The next layer, `fully_connected_layer`, has a **16-bit** `s_axis_tdata` input. It was designed to receive the features serially, one per clock cycle, accumulating the weights through `feature_idx` over 19 cycles.

2. **Truncation at the top level.**
   - In `cnn_top.sv` the connection was made directly as:
     ```systemverilog
     .s_axis_tdata(c3_avg[15:0]) // sends only channel 0, repeatedly
     ```
   - Channels 1 to 18 were **discarded**. The simulator and the synthesizer treated them as idle signals, which pulled down the toggle coverage of layer 3.
   - The network also computed wrong predictions: it evaluated the same feature 19 times instead of the 19 different features of the convolution.

## 3. Corrective Action (Fix)

An intermediate block was added between Conv3 and the fully connected layer:

- **Parallel-to-serial converter (unpacker), `axis_parallel_to_serial.sv`.**
  - Latches the 304-bit vector from layer 3 when `c3_avg_v` is high.
  - Sends it to `fully_connected_layer` in 16-bit slices, one channel per cycle over 19 cycles, with AXI4-Stream `tvalid`/`tready` flow control.
- **Asymmetric FIFO (considered).** A small AXI-Stream FIFO/buffer (write 304 bits, read 16 bits) was also evaluated to decouple throughput and absorb backpressure (`tready`). The implemented serializer already holds the vector and applies backpressure upstream (`s_axis_tready` is high only in `IDLE`).

## 4. Closure Evidence (Validation)

- [x] RTL serializer implemented (`hw/vf/frontend/rtl/axis_parallel_to_serial.sv`).
- [x] `cnn_top.sv` updated with the new flow-control connections (`u_p2s`).
- [ ] New UVM sequence with random stimulus (`fc_random_seq`) to toggle the most significant bits.
- [ ] Re-run the regression and record the coverage increase in Cadence IMC.

> *Translator's note:* in the original document these four items were all listed as open "next steps". The first two are done in the current RTL, so they are marked as such; the last two could not be confirmed from the repository.
