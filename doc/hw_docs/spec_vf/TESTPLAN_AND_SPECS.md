# Functional Specification and Verification Plan (Testplan)

**Project:** 1D-CNN inference accelerator for ventricular fibrillation detection (ECG signals)
**Number format:** fixed point Q6.10 (16 bits)
**Interface:** AXI4-Stream with flow control (backpressure)
**Target technology:** standard-cell CMOS. The synthesis scripts in `hw/vf/backend/synthesis/` use the Cadence GPDK 45 nm library (`gsclib045`).

> *Translator's note:* earlier revisions of this document gave "CMOS 65 nm" as the target. The 65 nm LP node is the target of the AF accelerator; the VF synthesis flow is set up for 45 nm.

---

## Global Verification Strategy (UVM)

The methodology is **coverage-driven verification (CDV)** with the Universal Verification Methodology (UVM). At top level the environment works as a black box: virtual interfaces connect only to the external AXI4-Stream ports.

- **Golden model (scoreboard).** The UVM scoreboard compares the RTL outputs with the reference predictions transaction by transaction (bit-true). The reference vectors come from the Python/hls4ml model.
- **Coverage waivers.** The weights are fixed statically in a package (`weights_pkg`) and activations have low entropy after ReLU, which artificially lowers *toggle coverage*. To keep sign-off meaningful, exclusion rules (*waivers*) are applied in the simulator so that the static nets are ignored and the analysis focuses on the dynamic transactional logic.

---

## 1. Processing Element (PE)

### 1.1 Functional Specification

Basic arithmetic unit that computes a dot product (multiply-accumulate, MAC).

- **Arithmetic:** signed 8- or 16-bit inputs.
- **Overflow prevention:** accumulator with guard bits (`ACCUM_WIDTH = 24`), so up to 256 consecutive sums of maximum values cannot overflow.
- **Control priority:** asynchronous reset (`rst_n`) > synchronous clear (`clear_acc`) > accumulate enable (`start_mac`).

### 1.2 Testplan

| ID | Scenario / feature | Test description | Coverage goal |
| :--- | :--- | :--- | :--- |
| **PE_01** | Reset initialization | Assert active-low `rst_n`. `accum_out` must clear immediately. | Code coverage (reset branch) |
| **PE_02** | Synchronous clear | Assert `clear_acc` for 1 cycle. `accum_out` must clear on the next rising edge. | Functional (priority logic) |
| **PE_03** | Continuous accumulation | Keep `start_mac` enabled with varied data. Check the adder tree. | Functional (adder tree) |
| **PE_04** | Signed extremes (corner cases) | Extreme pairs: `MaxPos x MaxPos`, `MaxNeg x MaxNeg`, `Zero x Any`. | Boundary-value covergroups |
| **PE_05** | **Guard-bit stress (toggle)** | Many cycles with `start_mac = 1` and maximum magnitudes. | **100 % toggle coverage on the 24-bit bus** |

---

## 2. Sliding Window Buffer

### 2.1 Functional Specification

Sequential memory organized as a 1D shift register (`sliding_window_buffer.v`).

- **Function:** turns the serial stream of ECG samples into a parallel vector that feeds the PEs.
- **Interface:** parameterized with `KERNEL_SIZE = 11`. All 11 positions are exposed in parallel.
- **Control:** shifting is commanded by `shift_en`, driven by the central FSM.

### 2.2 Testplan

| ID | Scenario / feature | Test description | Coverage goal |
| :--- | :--- | :--- | :--- |
| **SWB_01** | Sequential shift | Inject an ordinal sequence with `shift_en = 1` and monitor the propagation. | Functional (array indexing) |
| **SWB_02** | Data hold | Drop `shift_en` in the middle of a sequence. The vector must stay unchanged. | Functional (stall capability) |
| **SWB_03** | **Direct random stimulus** | Inject random data directly into the buffer to maximize entropy. | **100 % toggle coverage on the 11 registers** |

---

## 3. Folded BatchNorm and ReLU Pipeline

### 3.1 Functional Specification

Fuses batch normalization, bias and ReLU activation into one datapath.

- **Pipeline:** 2 stages, with saturation detected by a reduction OR (maximum `0x7FFF`).
- **Rounding:** round half up, by adding the weight of bit 9 (0.5 LSB of the discarded bits).
- **Protocol:** native AXI4-Stream with combinational backpressure propagation.

### 3.2 Testplan

| ID | Scenario / feature | Test description | Coverage goal |
| :--- | :--- | :--- | :--- |
| **BN_01** | **AXI backpressure handling** | Force `m_axis_tready = 0`. The pipeline must hold data internally without corrupting samples. | Functional (pipeline stall) |
| **BN_02** | ReLU activation | Force negative arithmetic results. The output must be zero. | Branch coverage (ReLU) |
| **BN_03** | Numerical clipping | Inject values beyond 16 bits. The output must clamp at `0x7FFF`. | Branch coverage (saturation) |
| **BN_04** | **Random weight injection** | Drive the constants (`w_bn`, `b_bn`) with random values from the UVM sequence. | **100 % toggle coverage on the ALUs** |

---

## 4. Average Pooling 1D

### 4.1 Functional Specification

Temporal down-sampling by multiplication with a reciprocal constant (1/`POOL_SIZE`) to save DSP area. The accumulator has 6 guard bits.

> *Translator's note:* this testplan was written for `POOL_SIZE = 50` (1250-sample window: 1250 / 5 / 5 = 50). The current RTL (`cnn_top.sv`) instantiates `average_pooling_1d` with `POOL_SIZE = 40`, i.e. a 1000-sample window. See *Known Divergences* in the root `README.md`. The tests below use `POOL_SIZE` generically.

### 4.2 Testplan

| ID | Scenario / feature | Test description | Coverage goal |
| :--- | :--- | :--- | :--- |
| **AP_01** | Single-window decimation | Inject exactly `POOL_SIZE` transfers. The module must produce 1 output. | Functional (decimation) |
| **AP_02** | Flow-control robustness | Insert AXI stalls in the middle of a window. The internal counter must not reset. | FSM / counter logic |
| **AP_03** | **Reciprocal-constant jitter** | Randomize the `reciprocal_val` port to exercise the multiplier. | Toggle coverage (DSP multiplier) |

---

## 5. Max Pooling 1D

### 5.1 Functional Specification

Peak down-sampling over groups of `POOL_SIZE = 5`.

- **Hardware efficiency:** folded, time-multiplexed architecture that needs only one comparator.
- **Signed representation:** the register must be initialized with the most negative two's-complement value (`0x8000`) so that purely negative ECG windows are not corrupted.

### 5.2 Testplan

| ID | Scenario / feature | Test description | Coverage goal |
| :--- | :--- | :--- | :--- |
| **MP_01** | Negative values | Send only negative values. The module must report the least negative one, not get stuck at zero. | Covergroup (negative limits) |
| **MP_02** | Monotonically decreasing | Send a window whose first value is the maximum. `max_reg` must stay at the cycle-1 value. | Datapath stability |
| **MP_03** | SVA: counter limits | Prove that the counter never reaches the overflow value. | SVA: `count < POOL_SIZE` |

---

## 6. Convolutional Layer 1D

### 6.1 Functional Specification

Temporal feature extractor. The spatial sum (over input channels) is a combinational adder tree (`partial_sum`); the temporal sum (over the kernel) is accumulated by the FSM over $N$ cycles.

### 6.2 Testplan

| ID | Scenario / feature | Test description | Coverage goal |
| :--- | :--- | :--- | :--- |
| **CV_01** | **Legal FSM transitions** | Cover the path `IDLE -> CALC -> DONE -> IDLE`. | **100 % FSM transition coverage** |
| **CV_02** | **Illegal transition (SVA)** | Prove that the FSM cannot jump from `IDLE` straight to `DONE`. | SystemVerilog assertions |
| **CV_03** | Spatial demux | Monitor the packed outputs (part-select `+:`) and check channel boundaries. | Functional (boundary) |

---

## 7. Bus Serializer (AXI Parallel to Serial)

### 7.1 Functional Specification

Width adapter that splits the wide layer-3 bus (304 bits) into 19 serial 16-bit transfers (`axis_parallel_to_serial.sv`).

- **PPA and entropy:** relieves routing congestion in silicon and strongly increases toggle coverage, because active and inactive features share the same physical channel.

### 7.2 Testplan

| ID | Scenario / feature | Test description | Coverage goal |
| :--- | :--- | :--- | :--- |
| **SER_01** | AXI handshake interruption | Insert delays on the master side. The internal counter must freeze. | SVA / datapath hold |
| **SER_02** | Data integrity (scoreboard) | Check that the 19 serial words map exactly onto the single parallel vector. | Array matching |
| **SER_03** | FSM default recovery | Force a corrupted state (`1'bx`). The FSM must recover to `IDLE`. | Safe state machine |

---

## 8. Fully Connected (Dense) Layer

### 8.1 Functional Specification

Final classifier that maps 19 features to 3 class logits (flat 48-bit vector, logit *i* in bits `[16*i +: 16]`). Loop unrolling computes the 3 logits concurrently with 3 parallel MACs; a skid buffer absorbs backpressure (zero stalls).

### 8.2 Testplan

| ID | Scenario / feature | Test description | Coverage goal |
| :--- | :--- | :--- | :--- |
| **FC_01** | Flat-bus demux integrity | Unpack the 48 bits and check the per-class routing. | Array extraction matching |
| **FC_02** | Output backpressure hold | Stall after the last logit. The flat vector must stay stable. | AXI handshake rule |
| **FC_03** | **Weight-matrix saturation** | Inject checkerboard patterns into the random weight matrices of the block-level testbench. | **100 % toggle coverage** |

---

## 9. Top-Level Integration (`cnn_top`)

### 9.1 Functional Specification

Structural integration through parameterized `generate` blocks. Expands the feature maps (1 → 6 → 12 → 19 channels), serializes the layer-3 bus and classifies the ECG window with stall-free end-to-end flow control.

### 9.2 Testplan

| ID | Scenario / feature | Test description | Coverage goal |
| :--- | :--- | :--- | :--- |
| **TOP_01** | **End-to-end golden matching** | Inject the quantized MIT-BIH database. The UVM scoreboard must report 100 % match against the hls4ml prediction. | **System accuracy verification** |
| **TOP_02** | Global backpressure wave | Saturate the final output interface. The stall must propagate backwards until it blocks the input. | Global handshake propagation |
| **TOP_03** | In-flight reset recovery | Assert global `rst_n` in the middle of an inference. Every valid signal (`*_valid`) must clear on the next cycle. | Global reset assertion |
