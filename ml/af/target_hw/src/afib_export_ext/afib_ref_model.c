/*
 * File: afib_ref_model.c
 *
 * Title: Bit-True C Reference Model (M2) with DPI-C Entry Points
 *
 * Author: Vinícius Eduardo Lopes da Silva
 *
 * Topic: AFIB_ASIC_MICRO_SPEC Rev. 1.2 - Scoreboard oracle for random stimulus
 *     Integer-exact implementation of the AFib_ASIC datapath, compiled against
 *     the generated `afib_params.h`. Arithmetic is identical to
 *     `afib_golden.bit_true_forward` / `simulate_asic_bit_true`:
 *         - Conv1d(padding=2) cross-correlation, bias preload, 21-bit range check
 *         - floor arithmetic right shift and single clamp to [0, 127]
 *         - MaxPool(3,3) with remainder discard (consumed positions only)
 *         - GAP sum, >> 6, FC with B_FC, pred = (logit >= 0)
 *
 *     All entry points use only `int` and `const char*` arguments so they can be
 *     imported directly with `import "DPI-C"` (see afib_ref_pkg.sv); the model
 *     keeps the checkpoints of the last window in static storage.
 *
 * Build (example): gcc -O2 -fPIC -shared -I<dir of afib_params.h> afib_ref_model.c -o libafib_ref.so
 */
#include <stdint.h>
#include <string.h>

#include "afib_params.h"

#define AFIB_N_SAMPLES 1500
#define AFIB_K 5
#define AFIB_ACC_MIN (-(1 << 20))
#define AFIB_ACC_MAX ((1 << 20) - 1)

/* Error codes returned by afib_dpi_run_window (negative). */
#define AFIB_ERR_OVF_CONV1 (-1)
#define AFIB_ERR_OVF_CONV2 (-2)
#define AFIB_ERR_OVF_CONV3 (-3)
#define AFIB_ERR_OVF_FC    (-4)
#define AFIB_ERR_ARG       (-10)

static const int k_cin[3] = {1, 4, 8};
static const int k_cout[3] = {4, 8, 16};
static const int k_lin[3] = {1500, 500, 166};
static const int k_consumed[3] = {1500, 498, 165};
static const int k_pool_len[3] = {500, 166, 55};

static uint8_t s_conv[3][16][AFIB_N_SAMPLES];
static uint8_t s_pool[3][16][500];
static int32_t s_gap_sum[16];
static int32_t s_logit;
static int s_pred = -1;

/* Floor division by 2^s, independent of the C implementation of >> on negatives. */
static inline int32_t asr_floor(int32_t v, int s) { return (v >= 0) ? (v >> s) : ~((~v) >> s); }

static inline int32_t weight(int l, int c, int i, int k) {
    switch (l) {
        case 0: return AFIB_W_CONV1[c][i][k];
        case 1: return AFIB_W_CONV2[c][i][k];
        default: return AFIB_W_CONV3[c][i][k];
    }
}

static inline int32_t bias(int l, int c) {
    switch (l) {
        case 0: return AFIB_B_CONV1[c];
        case 1: return AFIB_B_CONV2[c];
        default: return AFIB_B_CONV3[c];
    }
}

static inline int shift_of(int l) {
    switch (l) {
        case 0: return AFIB_SHIFT_CONV1;
        case 1: return AFIB_SHIFT_CONV2;
        default: return AFIB_SHIFT_CONV3;
    }
}

/* Runs one 1500-sample window. Returns pred (0/1) or a negative error code. */
int afib_ref_run_window(const int8_t *x) {
    static int32_t in_buf[16][AFIB_N_SAMPLES];
    int l, c, i, k, p, q;

    if (x == NULL) return AFIB_ERR_ARG;
    memset(s_conv, 0, sizeof(s_conv));
    memset(s_pool, 0, sizeof(s_pool));
    s_pred = -1;

    for (p = 0; p < AFIB_N_SAMPLES; ++p) in_buf[0][p] = x[p];

    for (l = 0; l < 3; ++l) {
        const int len = k_lin[l];
        for (c = 0; c < k_cout[l]; ++c) {
            for (p = 0; p < k_consumed[l]; ++p) {
                int32_t acc = bias(l, c);                     /* bias preload */
                for (i = 0; i < k_cin[l]; ++i) {               /* ic-major, k-minor */
                    for (k = 0; k < AFIB_K; ++k) {
                        const int idx = p - 2 + k;
                        const int32_t a = (idx >= 0 && idx < len) ? in_buf[i][idx] : 0;
                        acc += weight(l, c, i, k) * a;
                        if (acc < AFIB_ACC_MIN || acc > AFIB_ACC_MAX) return -(l + 1);
                    }
                }
                {
                    const int32_t r = asr_floor(acc, shift_of(l));
                    s_conv[l][c][p] = (uint8_t)(r < 0 ? 0 : (r > 127 ? 127 : r));
                }
            }
            for (q = 0; q < k_pool_len[l]; ++q) {
                uint8_t m = s_conv[l][c][3 * q];
                if (s_conv[l][c][3 * q + 1] > m) m = s_conv[l][c][3 * q + 1];
                if (s_conv[l][c][3 * q + 2] > m) m = s_conv[l][c][3 * q + 2];
                s_pool[l][c][q] = m;
            }
        }
        if (l < 2) {
            for (c = 0; c < k_cout[l]; ++c)
                for (q = 0; q < k_pool_len[l]; ++q) in_buf[c][q] = s_pool[l][c][q];
        }
    }

    {
        int32_t acc = AFIB_B_FC;
        for (c = 0; c < 16; ++c) {
            int32_t sum = 0;
            for (q = 0; q < 55; ++q) sum += s_pool[2][c][q];
            s_gap_sum[c] = sum;
            acc += AFIB_W_FC[c] * (sum >> AFIB_SHIFT_GAP);    /* sum >= 0 */
            if (acc < AFIB_ACC_MIN || acc > AFIB_ACC_MAX) return AFIB_ERR_OVF_FC;
        }
        s_logit = acc;
        s_pred = (acc >= 0) ? 1 : 0;
    }
    return s_pred;
}

/* ------------------------------------------------------------------ DPI-C API */
/* SV: import "DPI-C" function int afib_dpi_run_window(input byte x[1500]); */
int afib_dpi_run_window(const char *x) { return afib_ref_run_window((const int8_t *)x); }

static int bad_layer(int layer) { return layer < 0 || layer > 2; }

int afib_dpi_conv_len(int layer) { return bad_layer(layer) ? -1 : k_consumed[layer]; }
int afib_dpi_pool_len(int layer) { return bad_layer(layer) ? -1 : k_pool_len[layer]; }
int afib_dpi_num_ch(int layer) { return bad_layer(layer) ? -1 : k_cout[layer]; }

int afib_dpi_conv(int layer, int ch, int pos) {
    if (bad_layer(layer) || ch < 0 || ch >= k_cout[layer] || pos < 0 || pos >= k_consumed[layer]) return -1;
    return s_conv[layer][ch][pos];
}

int afib_dpi_pool(int layer, int ch, int pos) {
    if (bad_layer(layer) || ch < 0 || ch >= k_cout[layer] || pos < 0 || pos >= k_pool_len[layer]) return -1;
    return s_pool[layer][ch][pos];
}

int afib_dpi_gap_sum(int ch) { return (ch < 0 || ch > 15) ? -1 : s_gap_sum[ch]; }
int afib_dpi_gap_int8(int ch) { return (ch < 0 || ch > 15) ? -1 : (s_gap_sum[ch] >> AFIB_SHIFT_GAP); }
int afib_dpi_logit(void) { return s_logit; }
int afib_dpi_pred(void) { return s_pred; }

/* Bit pattern of AFIB_PARAM_HASH32; compare with the RTL-side localparam at time 0. */
int afib_dpi_param_hash32(void) { return (int)(uint32_t)AFIB_PARAM_HASH32; }
