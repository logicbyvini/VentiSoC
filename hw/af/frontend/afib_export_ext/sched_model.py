"""
Cycle-accurate model of the AFIB_ASIC_MICRO rev 1.2 schedule vs. a NumPy port of
export_weights.simulate_asic_bit_true (batch golden reference).

Proves, for random parameter sets that satisfy the export script's 21-bit
adversarial bound, that the streaming schedule (bias preload, ic-major/k-minor MAC
order, single clamp requant, pool trackers with natural remainder discard, trailing
trailing flush (default 2/2/2, see FLUSH), GAP >> 6, FC with B_FC) is bit-exact with the golden model, and
measures cycle budgets.
"""
import numpy as np

ACC_MIN, ACC_MAX = -(1 << 20), (1 << 20) - 1
CIN = [1, 4, 8]
COUT = [4, 8, 16]
K = 5
# Zero-flush pushes per conv layer. Default 2/2/2 = uniform PAD, as implemented in the RTL
# (afib_pkg FLUSH_CYCLES = PAD) and in spec rev. 1.4. FLUSH_MINIMAL (2/0/1) is the minimal
# schedule of spec rev. 1.3 (only conv outputs consumed by pooling): a future optimization
# that saves 995 cycles per window. Select it with `--flush 2,0,1` or Rtl(P, flush=FLUSH_MINIMAL).
FLUSH = [2, 2, 2]
FLUSH_MINIMAL = [2, 0, 1]
SHIFT_GAP = 6


# ---------------------------------------------------------------- golden (batch)
def conv1d_pad2(h, w):
    """h: [Cin, L] int64, w: [Cout, Cin, K]; PyTorch Conv1d (cross-correlation), padding=2."""
    cin, L = h.shape
    hp = np.zeros((cin, L + 4), dtype=np.int64)
    hp[:, 2:2 + L] = h
    out = np.zeros((w.shape[0], L), dtype=np.int64)
    for p in range(L):
        out[:, p] = np.einsum("oik,ik->o", w.astype(np.int64), hp[:, p:p + K])
    return out


def maxpool3(h):
    n = h.shape[1] // 3                      # ceil_mode=False
    return h[:, :3 * n].reshape(h.shape[0], n, 3).max(axis=2)


def golden(xq, P):
    h = xq.reshape(1, -1).astype(np.int64)
    cps = {}
    for l in range(3):
        acc = conv1d_pad2(h, P["w"][l]) + P["b"][l].reshape(-1, 1)
        assert acc.min() >= ACC_MIN and acc.max() <= ACC_MAX
        r = np.clip(acc >> P["s"][l], 0, 127)          # >> on int64 = floor (arith)
        cps[f"conv{l+1}"] = r
        h = maxpool3(r)
        cps[f"pool{l+1}"] = h
    assert h.shape[1] == 55
    gsum = h.sum(axis=1)
    g = np.clip(gsum >> SHIFT_GAP, 0, 127)
    acc_fc = int((g * P["wfc"].astype(np.int64)).sum() + P["bfc"])
    assert ACC_MIN <= acc_fc <= ACC_MAX
    return int(acc_fc >= 0), acc_fc, cps, gsum


# ---------------------------------------------------------------- RTL schedule
class Rtl:
    def __init__(self, P, flush=None):
        self.P = P
        self.flush = list(FLUSH if flush is None else flush)
        self.cyc = 0
        self.max_acc = 0
        self.win_clear()

    def win_clear(self):
        self.lb = [np.zeros((CIN[l], K), dtype=np.int64) for l in range(3)]  # [ic][k], k=0 oldest
        self.n_in = [0, 0, 0]                       # pushes into LB_l in this window
        self.ph = [0, 0, 0]                         # pool phase per layer
        self.trk = [np.zeros(COUT[l], dtype=np.int64) for l in range(3)]
        self.gap = np.zeros(16, dtype=np.int64)
        self.log = {f"conv{l+1}": [[] for _ in range(COUT[l])] for l in range(3)}
        self.log.update({f"pool{l+1}": [[] for _ in range(COUT[l])] for l in range(3)})

    def push(self, l, col):
        self.lb[l][:, :-1] = self.lb[l][:, 1:]
        self.lb[l][:, -1] = col
        self.n_in[l] += 1

    def conv_position(self, l):
        """One output position of layer l: Cout x (N MAC cycles + 1 INTER_PROC)."""
        P = self.P
        for oc in range(COUT[l]):
            acc = None
            for ic in range(CIN[l]):                     # ic-major, k-minor
                for k in range(K):
                    a = int(self.lb[l][ic, k])
                    w = int(P["w"][l][oc, ic, k])
                    acc = (int(P["b"][l][oc]) if acc is None else acc) + a * w  # bias preload
                    assert ACC_MIN <= acc <= ACC_MAX, "21-bit overflow (partial sum)"
                    self.max_acc = max(self.max_acc, abs(acc))
                    self.cyc += 1                        # MAC_CALC
            r = acc >> P["s"][l]
            y = 0 if r < 0 else (127 if r > 127 else r)  # single clamp = ReLU + sat
            self.log[f"conv{l+1}"][oc].append(y)
            self.trk[l][oc] = y if self.ph[l] == 0 else max(self.trk[l][oc], y)
            if self.ph[l] == 2:
                self.log[f"pool{l+1}"][oc].append(int(self.trk[l][oc]))
                if l == 2:
                    self.gap[oc] += self.trk[l][oc]      # GAP update at pool3 completion
            self.cyc += 1                                # INTER_PROC
        done = self.ph[l] == 2
        self.ph[l] = (self.ph[l] + 1) % 3
        if done and l < 2:                               # push pooled column downstream
            self.push(l + 1, self.trk[l].copy())
            if self.n_in[l + 1] >= 3:
                self.conv_position(l + 1)

    def cascade_from(self, l):
        if self.n_in[l] >= 3:                            # warm-up: positions start after 3 pushes
            self.conv_position(l)

    def sample(self, x):
        c0 = self.cyc
        self.cyc += 1 + 7                                # IDLE detect (bit7) + SHIFT_IN (bits 6..0)
        self.push(0, np.array([x]))
        self.cascade_from(0)
        busy = self.cyc - c0 - 1                         # busy excludes IDLE detect cycle
        return busy

    def end_of_window(self):
        c0 = self.cyc
        for l in range(3):
            for _ in range(self.flush[l]):
                self.cyc += 1                            # FLUSH state
                self.push(l, np.zeros(CIN[l], dtype=np.int64))
                self.cascade_from(l)
        P = self.P
        acc = int(P["bfc"])
        for j in range(16):
            g = int(self.gap[j]) >> SHIFT_GAP            # <= 109, no clamp needed
            acc = (int(P["bfc"]) if j == 0 else acc) + g * int(P["wfc"][j])
            assert ACC_MIN <= acc <= ACC_MAX
            self.cyc += 1
        self.cyc += 1                                    # INTER_PROC (latch pred)
        pred = int(not (acc < 0))                        # ~acc[20]
        self.cyc += 1                                    # TX_OUT
        eow = self.cyc - c0
        return pred, acc, eow


def run_window(xq, P, flush=None):
    r = Rtl(P, flush)
    busy = [r.sample(int(x)) for x in xq]
    pred, acc, eow = r.end_of_window()
    return r, pred, acc, busy, eow


# ---------------------------------------------------------------- parameters
def adv_bounds(w, b, xmin, xmax):
    w = w.astype(np.int64); b = b.astype(np.int64)
    p1, p2 = w * xmin, w * xmax
    return int(np.min(b + np.minimum(p1, p2).sum(axis=(1, 2)))), int(np.max(b + np.maximum(p1, p2).sum(axis=(1, 2))))


def rand_params(rng):
    P = {"w": [], "b": [], "s": []}
    for l, s_nom in enumerate([7, 10, 11]):
        while True:
            w = rng.integers(-127, 128, size=(COUT[l], CIN[l], K))
            s = int(rng.integers(max(0, s_nom - 2), s_nom + 3))
            half = (1 << (s - 1)) if s > 0 else 0
            b = rng.integers(-(1 << (s + 6)), (1 << (s + 6)), size=COUT[l]) + half
            lo, hi = adv_bounds(w, b, -128 if l == 0 else 0, 127)
            if lo >= ACC_MIN and hi <= ACC_MAX:
                break
        P["w"].append(w); P["b"].append(b); P["s"].append(s)
    P["wfc"] = rng.integers(-127, 128, size=16)
    P["bfc"] = int(rng.integers(-20000, 20000))
    return P


def stimuli(rng):
    yield "zeros", np.zeros(1500, dtype=np.int64)
    yield "all_-128", np.full(1500, -128)
    yield "all_+127", np.full(1500, 127)
    alt = np.where(np.arange(1500) % 2 == 0, 127, -128); yield "alternating", alt
    imp = np.zeros(1500, dtype=np.int64); imp[[0, 1, 1498, 1499]] = [127, -128, 127, -128]; yield "boundary_impulse", imp
    tail = np.zeros(1500, dtype=np.int64); tail[-30:] = 127; yield "tail_burst", tail
    for i in range(6):
        yield f"uniform_{i}", rng.integers(-128, 128, size=1500)
    t = np.arange(1500)
    ecg = (40 * np.sin(2 * np.pi * t / 50) + 90 * (t % 48 < 3) + rng.normal(0, 8, 1500))
    yield "ecg_like", np.clip(np.round(ecg), -128, 127).astype(np.int64)


def main():
    import argparse
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[1])
    ap.add_argument("--flush", default=",".join(map(str, FLUSH)),
                    help="zero-flush pushes per conv layer, e.g. 2,2,2 (default, RTL) or 2,0,1 (minimal)")
    flush = [int(v) for v in ap.parse_args().flush.split(",")]
    assert len(flush) == 3
    print(f"flush schedule: {'/'.join(map(str, flush))}")
    rng = np.random.default_rng(2026)
    n_ok = n = 0
    worst_busy = worst_eow = 0
    tot_cycles = None
    max_acc = 0
    for pset in range(6):
        P = rand_params(rng)
        for name, xq in stimuli(rng):
            pred_g, acc_g, cps, gsum = golden(xq, P)
            r, pred_r, acc_r, busy, eow = run_window(xq, P, flush)
            n += 1
            ok = (pred_g == pred_r) and (acc_g == acc_r) and np.array_equal(gsum, r.gap)
            for l in range(3):
                pool = np.array(r.log[f"pool{l+1}"])
                ok &= np.array_equal(pool, cps[f"pool{l+1}"])
                conv = np.array(r.log[f"conv{l+1}"])
                need = conv.shape[1]
                ok &= np.array_equal(conv, cps[f"conv{l+1}"][:, :need])
            n_ok += ok
            if not ok:
                print("MISMATCH", pset, name)
            worst_busy = max(worst_busy, max(busy))
            worst_eow = max(worst_eow, eow)
            max_acc = max(max_acc, r.max_acc)
            tot_cycles = r.cyc
    r_pos = {l: len(r.log[f"conv{l+1}"][0]) for l in range(3)}
    print(f"bit-exact windows: {n_ok}/{n}")
    print(f"conv positions computed per window: {r_pos}")
    print(f"total cycles per window (back-to-back host, no gaps): {tot_cycles}")
    print(f"worst busy per sample: {worst_busy}  | end-of-window latency: {worst_eow}")
    print(f"max |partial acc| observed: {max_acc}")

    macs = 1500 * 20 + r_pos[1] * 160 + r_pos[2] * 640 + 16
    macs_torch = 1500 * 20 + 500 * 160 + 166 * 640 + 16
    print(f"MAC ops/window HW: {macs} | PyTorch full: {macs_torch}")

    ff = {
        "LB1 5x8": 5 * 8, "LB2 4x5x7": 4 * 5 * 7, "LB3 8x5x7": 8 * 5 * 7,
        "pool trackers (4+8+16)x7": 28 * 7, "GAP 16x13": 16 * 13, "acc 21": 21,
        "deser 8": 8, "n_in1 11 + n_in2 9 + n_in3 8": 28, "phase 3x2": 6,
        "oc 4 + ic 3 + k 3 + layer 2": 12, "bit_cnt 3 + flush 3": 6,
        "state one-hot 6": 6, "pred_q 1 + out regs 3": 4, "rst sync 2": 2,
    }
    print("FF estimate:", sum(ff.values()), ff)


if __name__ == "__main__":
    main()
