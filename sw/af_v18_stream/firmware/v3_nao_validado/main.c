// =============================================================================
// afib_cosim - NEORV32 host firmware for the AFib 1D-CNN accelerator (VentiSoC)
// SPDX-License-Identifier: Apache-2.0
//
// v2 = v1 (regression self-test, unchanged) + STREAM MODE on the board.
// v3 = v2 + bounded wait on SLINK TX (a stalled accelerator gives T/TIMEOUT
//      instead of hanging the CPU forever) + "HELLO ... v3".
//
// 1) SELF-TEST (unchanged from v1). For every window of ecg_vectors.h:
//      streams 375 words (4 INT8 samples each, tlast on the last word) to the
//      accelerator through SLINK TX (-> afib_axis_wrapper s_axis), reads the
//      result word from SLINK RX (<- m_axis): bit 0 pred (1 = AFib),
//      bit 1 framing error, bits 31:8 core cycles; compares pred with the
//      bit-exact INT8 model and prints a report line + PASS/FAIL summary.
//
// 2) STREAM MODE (HARDWARE only, entered after the self-test). The PC sends
//    windows over UART0 and gets one result line per window. Protocol (8N1):
//      PC -> FPGA  ping   : 'S' 'P'
//                  window : 'S' 'W' seq[1] data[1500 INT8] crc16[2, little endian]
//                           crc16 = CRC-16/CCITT-FALSE (poly 0x1021, init 0xFFFF)
//                           over the 1500 data bytes only
//      FPGA -> PC  "HELLO afib_stream v3 hash <hex> tag <tag> selftest <PASS|FAIL>\n"
//                  "R <seq> <pred> <ferr> <hw_cycles> <cpu_cycles>\n"
//                  "T <seq>\n"            accelerator timeout
//                  "E <seq> CRC\n"        bad checksum (window NOT run)
//                  "E <seq> RX\n"         inter-byte gap > 50 ms (frame dropped)
//    The PC must wait for the answer before sending the next window (the UART
//    RX FIFO has depth 1, so nothing may arrive while the accelerator runs).
//
// Run mode (printed as the first UART line):
//   HARDWARE   (SYSINFO.SOC[31] = 0, i.e. synthesized): all ECG_N_WIN windows,
//              UART0 115200 baud, then STREAM MODE. Switches IGNORED.
//   SIMULATION (SYSINFO.SOC[31] = 1): unchanged from v1 (no stream mode), the
//              testbench selects the variant through the GPIO straps:
//                gpio_i[14] = 1 -> uart115k : 1 window,   115200 baud
//                gpio_i[15] = 1 -> full     : 32 windows, 1 Mbaud
//                otherwise      -> quick    : ECG_N_SIM windows, 1 Mbaud
//
// GPIO outputs (Basys 3 LEDs):
//   self-test : LD0 heartbeat  LD1 PASS  LD2 FAIL  LD3 running
//               LD15..LD8 number of windows processed (binary)
//   stream    : LD1/LD2 keep the self-test result, LD4 stream mode active,
//               LD0 heartbeat per window, LD15 = last window AFib,
//               LD14 = last window Normal, LD13..LD8 = windows received (mod 64)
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
#define LED_STREAM (1u << 4)
#define LED_NORMAL (1u << 14)
#define LED_AFIB   (1u << 15)

static uint32_t leds;
static uint32_t win_buf[ECG_N_WORDS];   // stream-mode window (DMEM, word aligned)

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

// Sends one window (ECG_N_WORDS words) and waits for the result word.
// Returns the result word (0xFFFFFFFF on timeout), *timeout and *dt (cycles).
static uint32_t run_window(const uint32_t *s, int *timeout, uint32_t *dt) {
  uint32_t t0 = cycles();
  *timeout = 0;
  for (uint32_t i = 0; i < ECG_N_WORDS; i++) {
    uint32_t t_tx = cycles();
    while (neorv32_slink_tx_full()) {           // v3: bounded wait (accelerator stalled)
      if ((cycles() - t_tx) > RESULT_TIMEOUT) { *timeout = 1; break; }
    }
    if (*timeout) break;
    if (i == ECG_N_WORDS - 1) neorv32_slink_put_last(s[i]);
    else                      neorv32_slink_put(s[i]);
  }
  if (*timeout) { *dt = cycles() - t0; return 0xFFFFFFFFu; }
  uint32_t t_wait = cycles();
  while (neorv32_slink_rx_empty()) {
    if ((cycles() - t_wait) > RESULT_TIMEOUT) { *timeout = 1; break; }
  }
  uint32_t r = *timeout ? 0xFFFFFFFFu : neorv32_slink_get();
  *dt = cycles() - t0;
  return r;
}

// ----------------------------------------------------------------------------
// Stream mode helpers
// ----------------------------------------------------------------------------
static uint16_t crc16_ccitt(uint16_t crc, uint8_t d) {
  crc ^= (uint16_t)((uint16_t)d << 8);
  for (int k = 0; k < 8; k++)
    crc = (crc & 0x8000u) ? (uint16_t)((crc << 1) ^ 0x1021u) : (uint16_t)(crc << 1);
  return crc;
}

// Blocking read with timeout (cycles). Returns 1 if a byte was received.
static int uart_getc_tmo(uint8_t *c, uint32_t tmo) {
  uint32_t t0 = cycles();
  while (!neorv32_uart0_char_received()) {
    if ((cycles() - t0) > tmo) return 0;
  }
  *c = (uint8_t)neorv32_uart0_char_received_get();
  return 1;
}

static void stream_hello(int selftest_pass) {
  neorv32_uart0_printf("HELLO afib_stream v3 hash %x tag %s selftest %s\n",
                       ECG_PARAM_HASH32, ECG_VERSION_TAG, selftest_pass ? "PASS" : "FAIL");
}

static void stream_leds(uint32_t base, uint32_t n, uint32_t cls) {
  neorv32_gpio_port_set(base | ((n & 0x3Fu) << 8) | cls);
}

static void stream_mode(int selftest_pass) {
  const uint32_t tmo = neorv32_sysinfo_get_clk() / 20u;   // 50 ms inter-byte gap
  uint32_t base = (selftest_pass ? LED_PASS : LED_FAIL) | LED_STREAM;
  uint32_t n = 0, cls = 0;
  uint8_t *b = (uint8_t *)win_buf;   // little endian: byte k -> word k/4, lane k%4

  neorv32_uart0_printf("--- entering stream mode (send 'SP' to ping) ---\n");
  stream_hello(selftest_pass);
  stream_leds(base, n, cls);

  for (;;) {
    uint8_t c, seq, lo, hi;

    while (!neorv32_uart0_char_received());           // hunt for 'S'
    if ((uint8_t)neorv32_uart0_char_received_get() != 'S') continue;
    if (!uart_getc_tmo(&c, tmo)) continue;

    if (c == 'P') { stream_hello(selftest_pass); continue; }
    if (c != 'W') continue;
    if (!uart_getc_tmo(&seq, tmo)) continue;

    uint16_t crc = 0xFFFFu;
    int rx_ok = 1;
    for (uint32_t i = 0; i < ECG_N_SAMPLES; i++) {
      if (!uart_getc_tmo(&b[i], tmo)) { rx_ok = 0; break; }
      crc = crc16_ccitt(crc, b[i]);
    }
    if (rx_ok) rx_ok = uart_getc_tmo(&lo, tmo) && uart_getc_tmo(&hi, tmo);
    if (!rx_ok) { neorv32_uart0_printf("E %u RX\n", (uint32_t)seq); continue; }
    if ((uint16_t)(((uint16_t)hi << 8) | lo) != crc) {
      neorv32_uart0_printf("E %u CRC\n", (uint32_t)seq);
      continue;
    }

    while (!neorv32_slink_rx_empty()) (void)neorv32_slink_get();   // drain stale results
    int timeout;
    uint32_t dt;
    uint32_t r = run_window(win_buf, &timeout, &dt);
    n++;
    base ^= LED_HEART;

    if (timeout) {
      neorv32_uart0_printf("T %u\n", (uint32_t)seq);
      cls = 0;
    } else {
      uint32_t got = r & 1u, ferr = (r >> 1) & 1u, hw_cyc = r >> 8;
      neorv32_uart0_printf("R %u %u %u %u %u\n", (uint32_t)seq, got, ferr, hw_cyc, dt);
      cls = got ? LED_AFIB : LED_NORMAL;
    }
    stream_leds(base, n, cls);
  }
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
    int timeout;
    uint32_t dt;
    uint32_t r = run_window(ecg_samples[w], &timeout, &dt);

    uint32_t got = r & 1u, ferr = (r >> 1) & 1u, hw_cyc = r >> 8;
    int pass = !timeout && !ferr && (got == m->exp_pred);
    if (pass) ok++; else mism++;
    if (ferr || timeout) errs++;
    if (!timeout && got == m->label) lbl_ok++;

    neorv32_uart0_printf("%u %s %u %u ", w, m->patient, (uint32_t)m->label, (uint32_t)m->exp_pred);
    print_signed(m->exp_logit);
    if (timeout) neorv32_uart0_printf(" - - - %u TIMEOUT\n", dt);
    else neorv32_uart0_printf(" %u %u %u %u %s\n", got, ferr, hw_cyc, dt, pass ? "OK" : "MISMATCH");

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

  if (!is_sim) stream_mode(all_pass);   // never returns on the board
  return all_pass ? 0 : 1;
}
