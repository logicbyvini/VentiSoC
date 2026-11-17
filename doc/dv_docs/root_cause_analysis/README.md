# VF Design Verification — Root Cause Analyses

Root cause analysis (RCA) records of the ventricular fibrillation (VF) accelerator
(`hw/vf/`, `ml/vf/`). The AF training records live in
[`doc/ml_docs/af_training_rca/`](../../ml_docs/af_training_rca/) with the `AF-ML-RCA-` prefix.

| ID | Title | Module | Status |
| :--- | :--- | :--- | :--- |
| [RCA-001](RCA-001_uvm_driver_ghost_transaction.md) | Ghost transaction in the AXI4-Stream UVM driver | `uvm_tb/fc_driver.sv` | Resolved |
| [RCA-002](RCA-002_rtl_conv3_to_fc_bus_mismatch.md) | Conv3 → FC bus-width mismatch | `cnn_top.sv`, `fully_connected_layer.sv` | Resolved |
| [RCA-003](RCA-003_cov_axi_tready_implicit_else.md) | Missing backpressure coverage (implicit else) | `rtl/conv_layer.sv` | Root cause identified |
| [RCA-004](RCA-004_golden_model_definition.md) | Reference model audit and new golden model | `ml/vf/` | Resolved |
| [RCA-005](RCA-005_axi_stream_deadlock_max_pooling.md) | AXI-Stream deadlock in max pooling | `max_pooling_1d.sv` | Resolved |

New records: copy [`RCA_TEMPLATE.md`](RCA_TEMPLATE.md).
