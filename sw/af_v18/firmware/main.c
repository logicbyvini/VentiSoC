// =============================================================================
// afib_cosim - NEORV32 host firmware for the AFib 1D-CNN accelerator (VentiSoC)
// SPDX-License-Identifier: Apache-2.0
//
// For every window of ecg_vectors.h (INT8 test windows exported by
// ml/af/target_hw/src/export_ecg_vectors.py):
//   1. streams 375 words (4 INT8 samples each, tlast on the last word) to the
//      accelerator through SLINK TX (-> afib_axis_wrapper s_axis),
//   2. reads the single result word from SLINK RX (<- m_axis):
//        bit 0 pred (1 = AFib), bit 1 framing error, bits 31:8 core cycles,
//   3. compares pred with the bit-exact INT8 model and prints a report line.
// Final summary with matches / mismatches and PASS / FAIL on UART0 and LEDs.
//
// Run mode (printed as the first UART line):
//   HARDWARE   (SYSINFO.SOC[31] = 0, i.e. synthesized): all ECG_N_WIN windows,
//              UART0 115200 baud. The switches are IGNORED on the board.
//   SIMULATION (SYSINFO.SOC[31] = 1, set by NEORV32 only in a simulator via
//              pragma translate_off): the testbench selects the variant through
//              the GPIO inputs, which are read ONLY in simulation:
//                gpio_i[14] = 1 -> uart115k : 1 window,   115200 baud (board UART path)
//                gpio_i[15] = 1 -> full     : 32 windows, 1 Mbaud
//                otherwise      -> quick    : ECG_N_SIM windows, 1 Mbaud
// UART0: 8N1, no flow control.
// GPIO outputs (Basys 3 LEDs):
//   LD0 heartbeat (toggles per window)  LD1 PASS  LD2 FAIL  LD3 running
//   LD15..LD8 number of windows processed (binary)
// =============================================================================
#include <neorv32.h>
#include "ecg_vectors.h"

#define BAUD_RATE        115200
#define BAUD_RATE_FAST   1000000
#define SIM_FULL_PIN     15
#define SIM_UART115K_PIN 14
#define RESULT_TIMEOUT   (200u * 1000u * 1000u)   // cycles (4 s at 50 MHz)

#define LED_HEART  (1u << 0)
#define LED_PASS   (1u << 1)
#define LED_FAIL   (1u << 2)
#define LED_RUN    (1u << 3)

static uint32_t leds;

static void led_update(uint32_t done) {
  neorv32_gpio_port_set((leds & 0xFFu) | ((done & 0xFFu) << 8));
}

static inline uint32_t cycles(void) {
  return neorv32_cpu_csr_read(CSR_MCYCLE);
}

// Prints a signed integer with an explicit sign.
static void print_signed(int32_t v) {
  if (v < 0) neorv32_uart0_printf("-%u", (uint32_t)(-v));
  else       neorv32_uart0_printf("+%u", (uint32_t)v);
}

int main(void) {
  neorv32_rte_setup();

  // Run mode: hardware ignores the switches; only a simulation reads the GPIO straps.
  uint32_t is_sim = neorv32_sysinfo_is_sim() & 1u;
  uint32_t straps = (is_sim && neorv32_gpio_available()) ? neorv32_gpio_port_get() : 0u;
  uint32_t baud = BAUD_RATE, n_win = ECG_N_WIN;
  const char *mode = "HARDWARE";
  if (is_sim) {
    if (straps & (1u << SIM_UART115K_PIN))  { mode = "SIMULATION/uart115k"; n_win = 1;         baud = BAUD_RATE; }
    else if (straps & (1u << SIM_FULL_PIN)) { mode = "SIMULATION/full";     n_win = ECG_N_WIN; baud = BAUD_RATE_FAST; }
    else                                    { mode = "SIMULATION/quick";    n_win = ECG_N_SIM; baud = BAUD_RATE_FAST; }
  }
  neorv32_uart0_setup(baud, 0);
  neorv32_uart0_printf("\nafib_cosim mode: %s (SYSINFO sim=%u%s), %u windows, %u baud\n",
                       mode, is_sim, is_sim ? "" : ", switches ignored", n_win, baud);

  leds = LED_RUN;
  led_update(0);

  neorv32_uart0_printf("=== afib_cosim: NEORV32 + AFib accelerator (AXI4-Stream) ===\n");
  neorv32_uart0_printf("model %s, param hash %x, clock %u Hz\n",
                       ECG_VERSION_TAG, ECG_PARAM_HASH32, neorv32_sysinfo_get_clk());

  if (!neorv32_slink_available() || !neorv32_gpio_available()) {
    neorv32_uart0_printf("ERROR: SLINK or GPIO not implemented\nRESULT: FAIL\n");
    leds = LED_FAIL;
    led_update(0);
    return 1;
  }
  neorv32_slink_setup(0);
  while (!neorv32_slink_rx_empty()) (void)neorv32_slink_get();   // drain stale results

  neorv32_uart0_printf("id patient label expected logit got err hw_cycles cpu_cycles status\n");

  uint32_t ok = 0, mism = 0, errs = 0, lbl_ok = 0;

  for (uint32_t w = 0; w < n_win; w++) {
    const ecg_meta_t *m = &ecg_meta[w];
    const uint32_t *s = ecg_samples[w];

    uint32_t t0 = cycles();
    for (uint32_t i = 0; i < ECG_N_WORDS; i++) {
      while (neorv32_slink_tx_full());
      if (i == ECG_N_WORDS - 1) neorv32_slink_put_last(s[i]);
      else                      neorv32_slink_put(s[i]);
    }
    uint32_t t_wait = cycles();
    int timeout = 0;
    while (neorv32_slink_rx_empty()) {
      if ((cycles() - t_wait) > RESULT_TIMEOUT) { timeout = 1; break; }
    }
    uint32_t r = timeout ? 0xFFFFFFFFu : neorv32_slink_get();
    uint32_t t1 = cycles();

    uint32_t got = r & 1u, ferr = (r >> 1) & 1u, hw_cyc = r >> 8;
    int pass = !timeout && !ferr && (got == m->exp_pred);
    if (pass) ok++; else mism++;
    if (ferr || timeout) errs++;
    if (!timeout && got == m->label) lbl_ok++;

    neorv32_uart0_printf("%u %s %u %u ", w, m->patient, (uint32_t)m->label, (uint32_t)m->exp_pred);
    print_signed(m->exp_logit);
    if (timeout) neorv32_uart0_printf(" - - - %u TIMEOUT\n", t1 - t0);
    else neorv32_uart0_printf(" %u %u %u %u %s\n", got, ferr, hw_cyc, t1 - t0, pass ? "OK" : "MISMATCH");

    leds ^= LED_HEART;
    led_update(w + 1);
  }

  neorv32_uart0_printf("--- summary ---\n");
  neorv32_uart0_printf("windows %u, match %u, mismatch %u, framing/timeout errors %u\n", n_win, ok, mism, errs);
  neorv32_uart0_printf("clinical (got vs label): %u/%u\n", lbl_ok, n_win);
  int all_pass = (mism == 0) && (ok == n_win);
  neorv32_uart0_printf("RESULT: %s\n", all_pass ? "PASS" : "FAIL");

  leds = all_pass ? LED_PASS : LED_FAIL;
  led_update(n_win);
  return all_pass ? 0 : 1;
}
