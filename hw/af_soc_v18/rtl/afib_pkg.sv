// =============================================================================
// Copyright (c) 2026 VentiSoC Project
// SPDX-License-Identifier: Apache-2.0
// =============================================================================

/*
   Package: afib_pkg

   Global package of the AFIB_ASIC_MICRO_ 1D-CNN accelerator.

   Single source of truth for the architecture constants, shared types, the
   hardwired weight/bias ROM and the requantization function. Every RTL leaf
   imports this package, so a parameter can never be redefined locally and
   drift from the specification.

   The quantized parameters are *not* written here: they are pulled verbatim
   from the generated header <afib_params.svh> (PTQ exporter
   `afib_export_ext/export_weights.py`), which must never be edited by hand.
   The header defines plain `localparam` items, so including it inside this
   package scopes them as package constants (IEEE 1800-2023, 26.2).

   Author:
      Vinícius Eduardo Lopes da Silva

   Requirements Traceability:
      Spec 4    - Topology [4, 8, 16] + GAP + FC, spatial 1500 -> 500 -> 166 -> 55.
      Spec 4.1  - Line buffer depth K = 5, padding = 2, 2 zero-flush cycles.
      Spec 4.2  - 8x8 signed multiplier (16 b), 21-bit accumulator.
      Spec 4.3  - Hardwired BN-folded weights/biases as `localparam` ROM.
      Spec 4.5  - Requantization by arithmetic right shift, INT8 saturation.
      Spec 4.6  - ReLU by MSB test, MaxPool1D(3,3), GAP >> 6, FC.
      Spec 5    - Table 3 state encoding.
      vPlan 2.0 - TP21 static parameter checks (<static_param_ok>), F10
                  requantization stages (SPEC-06), F17 latency bounds,
                  SPEC-01/02 capture alignment (<MSB_ON_WAKE>).

   See Also:
      <afib_params.svh>, <fsm>, <folded_mac>, <shift_reg>, <out_reg>, <afib_target_top>
*/
package afib_pkg;

  // Pull the generated, hash-protected PTQ parameters into package scope:
  // AFIB_PARAM_HASH32, SHIFT_CONV1..3, SHIFT_GAP, W_CONV1..3, B_CONV1..3, W_FC, B_FC.
  `include "afib_params.svh"

  // ===========================================================================
  // Group: Datapath Widths (Spec 4.2, 4.5)
  // ===========================================================================

  // Constant: DATA_WIDTH
  // INT8 operand width (input samples and weights).
  localparam int unsigned DATA_WIDTH = 8;

  // Constant: ACT_WIDTH
  // Width of a post-ReLU activation. After the single clamp to [0, 127] the
  // sign bit is always 0, so inter-layer feature registers store UINT7 only.
  localparam int unsigned ACT_WIDTH  = DATA_WIDTH - 1;

  // Constant: RES_MUL
  // Full-precision product width of the 8x8 signed multiplier (-128 * -128 = 16384).
  localparam int unsigned RES_MUL    = 2 * DATA_WIDTH;

  // Constant: ACC_WIDTH
  // Accumulator width: ceil(log2(40 * 16384)) + 1 = 21 bits (Spec 4.5).
  localparam int unsigned ACC_WIDTH  = 21;

  // ===========================================================================
  // Group: Network Topology (Spec 4)
  // ===========================================================================

  // Constant: N_SAMPLES
  // Input samples per inference window (25 s at 60 Hz).
  localparam int unsigned N_SAMPLES    = 1500;

  // Constant: KERNEL_K
  // Conv1D kernel size, i.e. line-buffer depth.
  localparam int unsigned KERNEL_K     = 5;

  // Constant: PAD
  // PyTorch `Conv1d(padding=2)` = (K - 1) / 2.
  localparam int unsigned PAD          = (KERNEL_K - 1) / 2;

  // Constant: FLUSH_CYCLES
  // Trailing zero-flush pushes injected per Conv1D layer (Spec 4.1, F9).
  localparam int unsigned FLUSH_CYCLES = PAD;

  // Constant: POOL_K
  // MaxPool1D kernel = stride (ceil_mode = False).
  localparam int unsigned POOL_K       = 3;

  // Constant: N_CONV
  // Number of Conv1D + BN + ReLU + MaxPool blocks.
  localparam int unsigned N_CONV       = 3;

  // Constants: Channel dimensions
  //   C_IN1  - Conv1 input channels  (1).
  //   C_OUT1 - Conv1 output channels (4).
  //   C_IN2  - Conv2 input channels  (4).
  //   C_OUT2 - Conv2 output channels (8).
  //   C_IN3  - Conv3 input channels  (8).
  //   C_OUT3 - Conv3 output channels (16).
  //   N_FC   - FC inputs (= C_OUT3, one GAP value per channel).
  localparam int unsigned C_IN1  = 1;
  localparam int unsigned C_OUT1 = 4;
  localparam int unsigned C_IN2  = C_OUT1;
  localparam int unsigned C_OUT2 = 8;
  localparam int unsigned C_IN3  = C_OUT2;
  localparam int unsigned C_OUT3 = 16;
  localparam int unsigned N_FC   = C_OUT3;

  // Constant: FSM_CYCLES
  // Worst-case MAC cycles per output value (Conv3: 8 ch x 5 taps = 40, Spec 4.5).
  localparam int unsigned FSM_CYCLES = C_IN3 * KERNEL_K;

  // Constant: POOL3_LEN
  // Spatial length after Pool3, i.e. the GAP population (55).
  localparam int unsigned POOL3_LEN = ((((N_SAMPLES / POOL_K) / POOL_K)) / POOL_K);

  // Constant: GAP_WIDTH
  // Unsigned width of a GAP channel sum: 55 * 127 = 6985 < 2^13.
  localparam int unsigned GAP_WIDTH = $clog2(POOL3_LEN * ((1 << ACT_WIDTH) - 1) + 1);

  // ===========================================================================
  // Group: Serial Capture Alignment (vPlan SPEC-01, SPEC-02)
  // ===========================================================================

  /*
     Constant: MSB_ON_WAKE
     Resolves the capture alignment left open by SPEC-01.

     1 (default) - Bit 7 is sampled on the IDLE wake-up edge
                   (`en && valid_in`), bits 6..0 in SHIFT_IN: a byte is exactly
                   8 consecutive `valid_in` cycles and SHIFT_IN lasts 7 cycles.
                   Matches the Rev. 1.2 cycle model (`sched_model.py`) and the
                   existing UVM driver/monitor.
     0           - The wake-up cycle only arms the FSM; all 8 bits are sampled
                   in SHIFT_IN (8 cycles, `SVA_SHIFT_LEN` as written in the
                   vPlan). The host must then present bit 7 one cycle after the
                   wake-up cycle (driver `first_bit_offset` = 1).

     SPEC-02: in both modes a low `valid_in` inside SHIFT_IN *stalls* the
     byte (no bit captured, bit counter held); the byte is never aborted.
  */
  localparam bit MSB_ON_WAKE = 1'b1;

  // Constant: SHIFT_IN_CYCLES
  // Minimum SHIFT_IN residency of one byte (7 or 8, see <MSB_ON_WAKE>).
  localparam int unsigned SHIFT_IN_CYCLES = MSB_ON_WAKE ? DATA_WIDTH - 1 : DATA_WIDTH;

  // ===========================================================================
  // Group: Counter Widths
  // ===========================================================================
  localparam int unsigned BIT_CNT_W = $clog2(DATA_WIDTH);         // 3
  localparam int unsigned SMP_CNT_W = $clog2(N_SAMPLES + 1);      // 11
  localparam int unsigned OC_W      = $clog2(C_OUT3);             // 4
  localparam int unsigned IC_W      = $clog2(N_FC);               // 4 (FC reuses ic as j)
  localparam int unsigned K_W       = $clog2(KERNEL_K);           // 3
  localparam int unsigned PH_W      = $clog2(POOL_K);             // 2
  localparam int unsigned FL_CNT_W  = (FLUSH_CYCLES > 1) ? $clog2(FLUSH_CYCLES) : 1;

  // ===========================================================================
  // Group: Types
  // ===========================================================================

  /*
     Type: state_t
     Main FSM state encoding (Spec 5, Table 3). Binary encoded; the codes of
     the five primary states are unchanged from Rev. 1.1. *FLUSH* is the
     state that injects the trailing zero-flush columns required by Spec 4.1
     and feature F9 (it has no entry in Table 3 because the table lists the
     primary states only). Codes 3'b110/3'b111 are illegal and recover to IDLE.
  */
  typedef enum logic [2:0] {
    IDLE       = 3'b000,
    SHIFT_IN   = 3'b001,
    MAC_CALC   = 3'b010,
    INTER_PROC = 3'b011,
    TX_OUT     = 3'b100,
    FLUSH      = 3'b101
  } state_t;

  /*
     Type: layer_e
     Layer currently time-multiplexed onto the folded MAC. *LAYER_FC* is the
     fused GAP + Linear classifier (16 MAC cycles, Spec 4.6).
  */
  typedef enum logic [1:0] {
    LAYER_CONV1 = 2'd0,
    LAYER_CONV2 = 2'd1,
    LAYER_CONV3 = 2'd2,
    LAYER_FC    = 2'd3
  } layer_e;

  /*
     Type: cnt_idx_t
     Control word driven by the FSM (`count_idx` in Spec Figure 1). It
     addresses the weight/bias ROM and selects the line-buffer tap.

     Fields:
        layer - Active layer.
        oc    - Output channel (FC: unused, held at 0).
        ic    - Input channel (FC: GAP channel j = 0..15).
        k     - Kernel tap, 0 = oldest sample of the window (FC: held at 0).
  */
  typedef struct packed {
    layer_e          layer;
    logic [OC_W-1:0] oc;
    logic [IC_W-1:0] ic;
    logic [K_W-1:0]  k;
  } cnt_idx_t;

  // Type: lb1_t
  // Layer-1 line buffer, KERNEL_K signed INT8 samples. Index KERNEL_K-1 is the newest.
  typedef logic [KERNEL_K-1:0][DATA_WIDTH-1:0] lb1_t;

  // Type: col1_t
  // One Pool1 output column (C_OUT1 x UINT7), pushed into the Layer-2 line buffer.
  typedef logic [C_OUT1-1:0][ACT_WIDTH-1:0] col1_t;

  // Type: col2_t
  // One Pool2 output column (C_OUT2 x UINT7), pushed into the Layer-3 line buffer.
  typedef logic [C_OUT2-1:0][ACT_WIDTH-1:0] col2_t;

  // ===========================================================================
  // Group: Layer Geometry Decoders
  // ===========================================================================

  /*
     Function: layer_ic_last
     Last input-channel index of a layer (C_in - 1; FC: N_FC - 1).
  */
  function automatic logic [IC_W-1:0] layer_ic_last(layer_e layer);
    unique case (layer)
      LAYER_CONV1: return IC_W'(C_IN1 - 1);
      LAYER_CONV2: return IC_W'(C_IN2 - 1);
      LAYER_CONV3: return IC_W'(C_IN3 - 1);
      default:     return IC_W'(N_FC  - 1);
    endcase
  endfunction

  /*
     Function: layer_oc_last
     Last output-channel index of a layer (C_out - 1; FC: 0, single logit).
  */
  function automatic logic [OC_W-1:0] layer_oc_last(layer_e layer);
    unique case (layer)
      LAYER_CONV1: return OC_W'(C_OUT1 - 1);
      LAYER_CONV2: return OC_W'(C_OUT2 - 1);
      LAYER_CONV3: return OC_W'(C_OUT3 - 1);
      default:     return '0;
    endcase
  endfunction

  /*
     Function: layer_k_last
     Last kernel-tap index of a layer (K - 1; FC: 0, the GAP vector has no taps).
  */
  function automatic logic [K_W-1:0] layer_k_last(layer_e layer);
    return (layer == LAYER_FC) ? '0 : K_W'(KERNEL_K - 1);
  endfunction

  // ===========================================================================
  // Group: Hardwired Parameter ROM (Spec 4.3)
  // ===========================================================================

  /*
     Function: rom_weight
     Returns the BN-folded INT8 weight addressed by `idx`. All arrays are
     constants, so synthesis reduces this lookup to static logic (no RAM/ROM
     macro). Index ranges are guaranteed by the FSM and checked by assertions
     in <folded_mac>.

     Layout follows PyTorch `weight[out][in][k]` (cross-correlation, no flip).
  */
  function automatic logic signed [DATA_WIDTH-1:0] rom_weight(cnt_idx_t idx);
    unique case (idx.layer)
      LAYER_CONV1: return W_CONV1[idx.oc[1:0]][0][idx.k];
      LAYER_CONV2: return W_CONV2[idx.oc[2:0]][idx.ic[1:0]][idx.k];
      LAYER_CONV3: return W_CONV3[idx.oc][idx.ic[2:0]][idx.k];
      default:     return W_FC[idx.ic];
    endcase
  endfunction

  /*
     Function: rom_bias
     Returns the 21-bit fused bias (BN folding + half-LSB rounding + bias
     correction, all pre-absorbed by the exporter) for the addressed output.
  */
  function automatic logic signed [ACC_WIDTH-1:0] rom_bias(cnt_idx_t idx);
    unique case (idx.layer)
      LAYER_CONV1: return B_CONV1[idx.oc[1:0]];
      LAYER_CONV2: return B_CONV2[idx.oc[2:0]];
      LAYER_CONV3: return B_CONV3[idx.oc];
      default:     return B_FC;
    endcase
  endfunction

  // ===========================================================================
  // Group: Requantization (Spec 4.5, 4.6; vPlan F5, F10, SPEC-06)
  //
  // Three explicit stages, matching the DV hooks `shifted`, `sat_q`, `relu_q`
  // and the assertions SVA_REQ_SAT / SVA_RELU. The ReLU takes its sign from
  // the full-width shifted value, never from a truncated byte (SPEC-06), so a
  // value below -128 can never wrap to a positive activation. Synthesis
  // collapses the three stages to a single clamp to [0, 127].
  // ===========================================================================

  /*
     Function: requant_shift
     Stage 1: arithmetic right shift of the biased accumulator by the layer
     constant (floor division by 2^SHIFT; round-to-nearest is pre-absorbed in
     the bias by the exporter). Shift amounts are constants, so each branch is
     wiring and the function is a 3:1 mux, not a barrel shifter.
  */
  function automatic logic signed [ACC_WIDTH-1:0] requant_shift(logic signed [ACC_WIDTH-1:0] acc,
                                                                layer_e                      layer);
    unique case (layer)
      LAYER_CONV1: return acc >>> SHIFT_CONV1;
      LAYER_CONV2: return acc >>> SHIFT_CONV2;
      default:     return acc >>> SHIFT_CONV3;
    endcase
  endfunction

  /*
     Function: sat_int8
     Stage 2: two-sided INT8 saturation of the full-width shifted value,
     [-128, 127]. Overflow is detected on the bits above the INT8 sign bit,
     so no magnitude comparator is needed.
  */
  function automatic logic signed [DATA_WIDTH-1:0] sat_int8(logic signed [ACC_WIDTH-1:0] v);
    logic all_ones, all_zeros;
    all_ones  =  &v[ACC_WIDTH-1:DATA_WIDTH-1];
    all_zeros = ~|v[ACC_WIDTH-1:DATA_WIDTH-1];
    if (all_ones || all_zeros) return v[DATA_WIDTH-1:0];             // in range
    else if (v[ACC_WIDTH-1])   return {1'b1, {(DATA_WIDTH-1){1'b0}}}; // -128
    else                       return {1'b0, {(DATA_WIDTH-1){1'b1}}}; // +127
  endfunction

  /*
     Function: relu
     Stage 3: ReLU by MSB test of the *full-width* value (2:1 mux, no
     comparator). Result is non-negative, so bit 7 is always 0.
  */
  function automatic logic signed [DATA_WIDTH-1:0] relu(logic signed [ACC_WIDTH-1:0]  shifted,
                                                        logic signed [DATA_WIDTH-1:0] sat);
    return shifted[ACC_WIDTH-1] ? '0 : sat;
  endfunction

  // ===========================================================================
  // Group: Static Parameter Checks (vPlan TP21, STATIC_PARAM_RANGE; F4, F10)
  //
  // Constant functions evaluated at elaboration by <afib_target_top>. They
  // re-prove on the RTL side, independently of the exporter, that the
  // hardwired parameters cannot overflow the 21-bit datapath.
  // ===========================================================================

  // Constant: ACC_LIMIT
  // 2^(ACC_WIDTH-1): every reachable |accumulator| must stay strictly below it.
  localparam longint ACC_LIMIT = longint'(1) << (ACC_WIDTH - 1);

  // Function: iabs
  function automatic longint iabs(longint v);
    return (v < 0) ? -v : v;
  endfunction

  /*
     Function: conv_bound_max
     Worst case over output channels of sum(|w|) * x_max + |b| for one conv
     layer (x_max = 128 for INT8 inputs of Conv1, 127 for UINT7 activations).
  */
  function automatic longint conv_bound_max(layer_e layer);
    longint worst, s;
    worst = 0;
    unique case (layer)
      LAYER_CONV1:
        for (int o = 0; o < C_OUT1; o++) begin
          s = iabs(B_CONV1[o]);
          for (int k = 0; k < KERNEL_K; k++) s += iabs(W_CONV1[o][0][k]) * 128;
          if (s > worst) worst = s;
        end
      LAYER_CONV2:
        for (int o = 0; o < C_OUT2; o++) begin
          s = iabs(B_CONV2[o]);
          for (int i = 0; i < C_IN2; i++)
            for (int k = 0; k < KERNEL_K; k++) s += iabs(W_CONV2[o][i][k]) * 127;
          if (s > worst) worst = s;
        end
      LAYER_CONV3:
        for (int o = 0; o < C_OUT3; o++) begin
          s = iabs(B_CONV3[o]);
          for (int i = 0; i < C_IN3; i++)
            for (int k = 0; k < KERNEL_K; k++) s += iabs(W_CONV3[o][i][k]) * 127;
          if (s > worst) worst = s;
        end
      default: begin
        s = iabs(B_FC);
        for (int j = 0; j < N_FC; j++)
          s += iabs(W_FC[j]) * ((POOL3_LEN * 127) >> SHIFT_GAP);  // GAP operand <= 109
        worst = s;
      end
    endcase
    return worst;
  endfunction

  /*
     Function: static_param_ok
     Returns 1 when every TP21 condition holds:
        - requantization shifts within [0, ACC_WIDTH-DATA_WIDTH];
        - GAP shift maps the 55-sample sum into a UINT7 FC operand;
        - for Conv1..3 and FC, sum(|w|) * x_max + |b| < 2^20.
     Bias width (21 bits) is enforced by the type of the generated arrays.
  */
  function automatic bit static_param_ok();
    bit ok;
    ok = 1'b1;
    ok &= (SHIFT_CONV1 <= ACC_WIDTH - DATA_WIDTH);
    ok &= (SHIFT_CONV2 <= ACC_WIDTH - DATA_WIDTH);
    ok &= (SHIFT_CONV3 <= ACC_WIDTH - DATA_WIDTH);
    ok &= (((POOL3_LEN * 127) >> SHIFT_GAP) <= 127);
    ok &= (conv_bound_max(LAYER_CONV1) < ACC_LIMIT);
    ok &= (conv_bound_max(LAYER_CONV2) < ACC_LIMIT);
    ok &= (conv_bound_max(LAYER_CONV3) < ACC_LIMIT);
    ok &= (conv_bound_max(LAYER_FC)    < ACC_LIMIT);
    return ok;
  endfunction

  // ===========================================================================
  // Group: Latency Bounds (vPlan F17, SVA_SAMPLE_LAT)
  // ===========================================================================

  // Constant: POS_CYC_L1, POS_CYC_L2, POS_CYC_L3
  // Cycles of one output position: C_out * (C_in * K MAC + 1 INTER_PROC).
  localparam int unsigned POS_CYC_L1 = C_OUT1 * (C_IN1 * KERNEL_K + 1);   //  24
  localparam int unsigned POS_CYC_L2 = C_OUT2 * (C_IN2 * KERNEL_K + 1);   // 168
  localparam int unsigned POS_CYC_L3 = C_OUT3 * (C_IN3 * KERNEL_K + 1);   // 656

  // Constant: MAX_SAMPLE_CYC
  // Upper bound of `busy` high time for one sample (cascade Conv1->2->3):
  // SHIFT_IN + 24 + 168 + 656 = 855 cycles (85.5 us at 10 MHz).
  localparam int unsigned MAX_SAMPLE_CYC = SHIFT_IN_CYCLES + POS_CYC_L1 + POS_CYC_L2 + POS_CYC_L3;

  // Constant: MAX_EOW_CYC
  // Upper bound of `busy` high time from the last sample to the end of
  // TX_OUT: every flush push may cascade to Conv3, then FC + INTER_PROC + TX_OUT.
  localparam int unsigned MAX_EOW_CYC = MAX_SAMPLE_CYC
                                      + FLUSH_CYCLES * (1 + POS_CYC_L1 + POS_CYC_L2 + POS_CYC_L3)
                                      + FLUSH_CYCLES * (1 + POS_CYC_L2 + POS_CYC_L3)
                                      + FLUSH_CYCLES * (1 + POS_CYC_L3)
                                      + N_FC + 2;

endpackage : afib_pkg
