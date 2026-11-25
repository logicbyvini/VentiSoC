// =============================================================================
// Copyright (c) 2026 VentiSoC Project
// SPDX-License-Identifier: Apache-2.0
// =============================================================================

/*
   Module: shift_reg

   Serial deserializer and spatial line buffers of the three Conv1D layers
   ("Shift Register & Line Buffer" block, Spec Figure 1).

   Author:
      Vinícius Eduardo Lopes da Silva

   Description:
      - *Deserializer* (F1): captures `data_i` MSB first whenever
        `shift_en_i` is high, rebuilding one INT8 sample every 8 valid bits.
      - *Line buffers* (Spec 4.1): one K = 5 deep shift register per layer.
        LB1 holds 5 signed INT8 input samples; LB2 (4 channels) and LB3
        (8 channels) hold pooled UINT7 activations ("intermediate feature
        registers"). A push discards the oldest column (index 0) and inserts
        the new one at index K-1, so tap `k` of the kernel reads index `k`
        directly (PyTorch cross-correlation, no kernel flip).
      - *Zero padding* (F9): all buffers are cleared on reset and at every
        window start (`win_clr_i`), which yields the 2 leading zeros. When
        `flush_i` is set the pushed column is all-zero, which yields the 2
        trailing zeros.
      - *Operand select*: drives the 8-bit activation bus towards the MAC
        (Spec Figure 1), selected by `cnt_idx_i.{layer, ic, k}`. UINT7
        activations are zero-extended to a non-negative INT8.

   Parameters:
      none - All sizes come from <afib_pkg>.

   Ports:
      clk_i        - Free-running system clock (deserializer).
      clk_dp_i     - Gated datapath clock (line buffers), stopped in IDLE.
      rst_ni       - Asynchronous active-low reset (synchronously released).
      data_i       - Serial sample bit (MSB first).
      shift_en_i   - Shift `data_i` into the deserializer this cycle.
      win_clr_i    - Synchronous clear of all line buffers (window start).
      push_i       - One-hot per layer: push one column into LB[l] this cycle.
      flush_i      - The column pushed this cycle is a zero-flush column.
      pool1_col_i  - Pool1 output column (next value, 4 x UINT7) for LB2.
      pool2_col_i  - Pool2 output column (next value, 8 x UINT7) for LB3.
      cnt_idx_i    - FSM control word selecting the operand tap.
      act_o        - Selected MAC activation operand (signed INT8).
      deser_o      - DV hook `deser_q`: deserializer contents (CP0).

   Implementation Notes:
      - LB1 is written with `deser_d`, the deserializer *next* value, so a
        push in the same cycle as the LSB capture stores the complete byte.
      - Clock domains (vPlan F16, SPEC-11): the deserializer runs on the
        free-running clock because the wake-up bit arrives while the FSM is in
        IDLE. The line buffers run on the gated datapath clock: they are only
        written in SHIFT_IN, INTER_PROC, FLUSH and TX_OUT, never in IDLE.
      - Every storage group additionally has a single load enable (push |
        clear), so the tool can insert fine-grained ICGs on top.
*/
module shift_reg
  import afib_pkg::*;
(
  input  logic                         clk_i,
  input  logic                         clk_dp_i,
  input  logic                         rst_ni,
  // Serial input
  input  logic                         data_i,
  input  logic                         shift_en_i,
  // Line-buffer control
  input  logic                         win_clr_i,
  input  logic [N_CONV-1:0]            push_i,
  input  logic                         flush_i,
  input  col1_t                        pool1_col_i,
  input  col2_t                        pool2_col_i,
  // Operand select
  input  cnt_idx_t                     cnt_idx_i,
  output logic signed [DATA_WIDTH-1:0] act_o,
  output logic        [DATA_WIDTH-1:0] deser_o
);

  // ---------------------------------------------------------------------------
  // Group: Deserializer (F1)
  // ---------------------------------------------------------------------------

  // Variable: deser_q
  // MSB-first shift register; holds the complete byte after 8 shifts.
  logic [DATA_WIDTH-1:0] deser_q, deser_d;

  assign deser_d = shift_en_i ? {deser_q[DATA_WIDTH-2:0], data_i} : deser_q;

  always_ff @(posedge clk_i or negedge rst_ni) begin
    if (!rst_ni)         deser_q <= '0;
    else if (shift_en_i) deser_q <= deser_d;
  end

  assign deser_o = deser_q;

  // ---------------------------------------------------------------------------
  // Group: Line Buffers (Spec 4.1, F9)
  // ---------------------------------------------------------------------------

  // Variable: lb1_q
  // Layer-1 window: KERNEL_K signed INT8 samples.
  lb1_t lb1_q;

  // Variable: lb2_q
  // Layer-2 window: [C_IN2][KERNEL_K] UINT7 activations.
  logic [C_IN2-1:0][KERNEL_K-1:0][ACT_WIDTH-1:0] lb2_q;

  // Variable: lb3_q
  // Layer-3 window: [C_IN3][KERNEL_K] UINT7 activations.
  logic [C_IN3-1:0][KERNEL_K-1:0][ACT_WIDTH-1:0] lb3_q;

  // Columns written by a push (zero during a flush).
  logic [DATA_WIDTH-1:0] col0_in;
  col1_t                 col1_in;
  col2_t                 col2_in;

  assign col0_in = flush_i ? '0 : deser_d;
  assign col1_in = flush_i ? '0 : pool1_col_i;
  assign col2_in = flush_i ? '0 : pool2_col_i;

  always_ff @(posedge clk_dp_i or negedge rst_ni) begin
    if (!rst_ni) begin
      lb1_q <= '0;
    end else if (win_clr_i) begin
      lb1_q <= '0;
    end else if (push_i[0]) begin
      lb1_q <= {col0_in, lb1_q[KERNEL_K-1:1]};
    end
  end

  always_ff @(posedge clk_dp_i or negedge rst_ni) begin
    if (!rst_ni) begin
      lb2_q <= '0;
    end else if (win_clr_i) begin
      lb2_q <= '0;
    end else if (push_i[1]) begin
      for (int unsigned c = 0; c < C_IN2; c++) begin
        lb2_q[c] <= {col1_in[c], lb2_q[c][KERNEL_K-1:1]};
      end
    end
  end

  always_ff @(posedge clk_dp_i or negedge rst_ni) begin
    if (!rst_ni) begin
      lb3_q <= '0;
    end else if (win_clr_i) begin
      lb3_q <= '0;
    end else if (push_i[2]) begin
      for (int unsigned c = 0; c < C_IN3; c++) begin
        lb3_q[c] <= {col2_in[c], lb3_q[c][KERNEL_K-1:1]};
      end
    end
  end

  // ---------------------------------------------------------------------------
  // Group: Operand Select (8-bit bus to the folded MAC)
  // ---------------------------------------------------------------------------
  always_comb begin
    unique case (cnt_idx_i.layer)
      LAYER_CONV1: act_o = signed'(lb1_q[cnt_idx_i.k]);
      LAYER_CONV2: act_o = signed'({1'b0, lb2_q[cnt_idx_i.ic[1:0]][cnt_idx_i.k]});
      LAYER_CONV3: act_o = signed'({1'b0, lb3_q[cnt_idx_i.ic[2:0]][cnt_idx_i.k]});
      default:     act_o = '0;  // LAYER_FC: operand comes from the GAP registers
    endcase
  end

  // ---------------------------------------------------------------------------
  // Group: Assertions (simulation / formal only)
  // ---------------------------------------------------------------------------
`ifndef SYNTHESIS
  // Elaboration-time guards on the generic index slices used above.
  if (C_IN2 > 4 || C_IN3 > 8) begin : gen_idx_width_chk
    $error("shift_reg: ic slice widths do not cover C_IN2/C_IN3");
  end

  // At most one line buffer is written per cycle (depth-first cascade).
  SR_PUSH_ONEHOT_A: assert property (@(posedge clk_i) disable iff (!rst_ni) $onehot0(push_i))
    else $error("shift_reg: more than one line buffer pushed in the same cycle");

  // Clear and push never collide (window clear happens only in TX_OUT).
  SR_CLR_NO_PUSH_A: assert property (@(posedge clk_i) disable iff (!rst_ni) win_clr_i |-> push_i == '0)
    else $error("shift_reg: window clear coincides with a push");

  // F9: the line buffers are all-zero after a window clear (leading padding).
  SR_LB_ZERO_A: assert property (@(posedge clk_i) disable iff (!rst_ni)
                                 win_clr_i |=> (lb1_q == '0 && lb2_q == '0 && lb3_q == '0))
    else $error("shift_reg: line buffer not zero after window clear (F9)");

  // Tap index must be inside the kernel whenever a conv operand is consumed.
  SR_TAP_RANGE_A: assert property (@(posedge clk_i) disable iff (!rst_ni)
                                   (cnt_idx_i.layer != LAYER_FC) |-> (cnt_idx_i.k < K_W'(KERNEL_K)))
    else $error("shift_reg: kernel tap index out of range");
`endif

endmodule : shift_reg
