#!/usr/bin/env python3
r"""
afib_live.py - live demo + bit-exact check of the AFib accelerator on the Basys 3

Streams 25 s windows of ONE test-split patient (inter-patient split,
same preprocessing and INT8 quantization as export_ecg_vectors.py) to the board
running the afib_cosim v2 firmware (stream mode), plots the ECG as if it were
being acquired, and checks EVERY FPGA prediction against the bit-exact INT8
model (afib_golden.bit_true_forward). A mismatch is a hardware bug, not a
clinical error.

Protocol (see firmware main.c): 'S''W' seq data[1500] crc16_le  ->  "R seq pred ferr hw cpu"

Usage (conda env with numpy/matplotlib/pyserial + the training deps):
    python afib_live.py --port /dev/ttyUSB1 --patient 06995 --speed 5 --max-windows 40
    python afib_live.py --no-plot --patient 04048            # check only, as fast as possible
    python afib_live.py --list-patients
"""

import argparse
import binascii
import csv
import os
import sys
import time
from pathlib import Path

import numpy as np

FS = 60
WIN_SEC = 25
N_SAMPLES = FS * WIN_SEC
EXPECTED_HASH = 0x4EBF3FF6
EXPECTED_HW_CYCLES = 242419


# ----------------------------------------------------------------------------- data
def load_test_split(repo: Path, cache: Path, svh: Path):
    src = repo / "ml" / "af" / "target_hw" / "src"
    sys.path.insert(0, str(src))
    import afib_golden as ag                      # noqa: E402
    from export_ecg_vectors import parse_svh      # noqa: E402

    params, h32_svh, tag = parse_svh(str(svh))
    _, h32 = ag.params_hash(params)
    assert h32 == h32_svh == EXPECTED_HASH, \
        f"param hash: svh {h32_svh:08X}, parsed {h32:08X}, expected {EXPECTED_HASH:08X}"

    if cache.exists():
        d = np.load(cache, allow_pickle=False)
        assert int(d["hash32"]) == EXPECTED_HASH, "cache from another parameter set, delete it"
        x_q, y, pid, scale_x = d["x_q"], d["y"], d["pid"], float(d["scale_x"])
        print(f"[data] cache {cache}")
    else:
        from dsp_pipeline import fetch_inter_patient_data   # noqa: E402
        cwd = os.getcwd()
        os.chdir(src)   # dsp_pipeline may use paths relative to src/
        try:
            X_train, _, _, _, X_test, y_test, (_, _, id_test) = fetch_inter_patient_data(
                target_fs=FS, window_sec=WIN_SEC, return_patient_ids=True)
        finally:
            os.chdir(cwd)
        scale_x = float(np.percentile(np.abs(X_train), 99.95)) / 127.0
        x_q = np.clip(np.round(X_test / scale_x), -128, 127).astype(np.int64)
        y = np.asarray(y_test).astype(np.int64)
        pid = np.asarray(id_test).astype(str)
        cache.parent.mkdir(parents=True, exist_ok=True)
        np.savez_compressed(cache, x_q=x_q, y=y, pid=pid, scale_x=scale_x, hash32=EXPECTED_HASH)
        print(f"[data] test split cached in {cache}")

    assert x_q.shape[1] == N_SAMPLES, f"unexpected window length {x_q.shape}"
    return ag, params, tag, x_q, y, pid, scale_x


# ----------------------------------------------------------------------------- serial
class Board:
    def __init__(self, port, baud, timeout=3.0):
        import serial
        self.ser = serial.Serial(port, baud, timeout=timeout)
        time.sleep(0.1)
        self.ser.reset_input_buffer()

    def _line(self, deadline):
        while time.time() < deadline:
            raw = self.ser.readline()
            if raw:
                return raw.decode("ascii", "replace").strip()
        return None

    def ping(self):
        self.ser.reset_input_buffer()
        self.ser.write(b"SP")
        deadline = time.time() + 3.0
        while (ln := self._line(deadline)) is not None:
            if ln.startswith("HELLO"):
                return ln
        return None

    def run(self, seq, x_int8):
        data = (np.asarray(x_int8) & 0xFF).astype(np.uint8).tobytes()
        assert len(data) == N_SAMPLES
        crc = binascii.crc_hqx(data, 0xFFFF)          # CRC-16/CCITT-FALSE
        self.ser.write(b"SW" + bytes([seq & 0xFF]) + data + crc.to_bytes(2, "little"))
        deadline = time.time() + 5.0
        while (ln := self._line(deadline)) is not None:
            tok = ln.split()
            if len(tok) >= 2 and tok[0] in ("R", "T", "E") and tok[1] == str(seq & 0xFF):
                return tok
        return None


# ----------------------------------------------------------------------------- plot
class LivePlot:
    def __init__(self, patient, speed, view_sec):
        import matplotlib.pyplot as plt
        self.plt = plt
        self.view = view_sec
        self.fig, (self.ax, self.axb) = plt.subplots(
            2, 1, figsize=(13, 6), sharex=True, gridspec_kw={"height_ratios": [4, 1]})
        self.fig.canvas.manager.set_window_title("VentiSoC - AFib accelerator on Basys 3")
        (self.line,) = self.ax.plot([], [], lw=0.8, color="#1f3a5f")
        self.ax.set_ylabel("ECG (amostras INT8)")
        self.ax.set_ylim(-128 * 1.05, 127 * 1.05)
        self.ax.grid(alpha=0.3)
        self.axb.set_yticks([0.5, 1.5])
        self.axb.set_yticklabels(["FPGA", "rótulo"])
        self.axb.set_ylim(0, 2)
        self.axb.set_xlabel("janelas de 25 s do split de teste (não contíguas no registro; separadas pelas linhas verticais)")
        self.sup = self.fig.suptitle("")
        self.patient, self.speed = patient, speed
        self.t, self.x = [], []
        from matplotlib.patches import Patch
        self.axb.legend(handles=[Patch(color="#d62728", label="AFib"),
                                 Patch(color="#2ca02c", label="Normal"),
                                 Patch(color="black", label="MISMATCH vs INT8")],
                        loc="upper left", ncol=3, fontsize=8, bbox_to_anchor=(0, -0.6))
        plt.tight_layout()
        plt.ion()
        plt.show(block=False)

    def alive(self):
        return self.plt.fignum_exists(self.fig.number)

    def reveal(self, k, xq, frame_dt):
        """Draws window k progressively, paced to WIN_SEC/speed seconds."""
        t0 = k * WIN_SEC
        dur = WIN_SEC / self.speed
        start = time.time()
        shown = 0
        if self.t:   # break the line: windows are not contiguous in the record
            self.t.append(np.nan)
            self.x.append(np.nan)
        self.ax.axvline(t0, color="gray", lw=0.8, ls="--")
        while shown < N_SAMPLES and self.alive():
            frac = min(1.0, (time.time() - start) / dur)
            upto = max(shown + 1, int(N_SAMPLES * frac))
            upto = min(upto, N_SAMPLES)
            idx = np.arange(shown, upto)
            self.t.extend((t0 + idx / FS).tolist())
            self.x.extend(xq[shown:upto].tolist())
            shown = upto
            tnow = t0 + shown / FS
            keep = max(0, len(self.t) - int((self.view + WIN_SEC) * FS))
            if keep:
                del self.t[:keep], self.x[:keep]
            self.line.set_data(self.t, self.x)
            self.ax.set_xlim(max(0, tnow - self.view), max(self.view, tnow))
            self.plt.pause(frame_dt)

    def mark(self, k, label, pred, match, test_idx):
        t0 = k * WIN_SEC
        col = lambda c: "#d62728" if c == 1 else "#2ca02c"
        self.axb.axvspan(t0, t0 + WIN_SEC, 1 / 2, 1, color=col(label), alpha=0.8)
        if pred is not None:
            self.axb.axvspan(t0, t0 + WIN_SEC, 0, 1 / 2, color=col(pred) if match else "black", alpha=0.8)
            self.ax.axvspan(t0, t0 + WIN_SEC, color=col(pred), alpha=0.08)
            self.ax.text(t0 + WIN_SEC / 2, 120, f"{'AFib' if pred else 'Normal'}  (#{test_idx})",
                         ha="center", va="top", fontsize=9, color=col(pred), clip_on=True)
        self.fig.canvas.draw_idle()

    def title(self, s):
        self.sup.set_text(s)


# ----------------------------------------------------------------------------- main
def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--repo", type=Path, default=Path.home() / "Projetos" / "VentiSoC")
    ap.add_argument("--svh", type=Path, default=None,
                    help="afib_params.svh (default: <repo>/sw/af_v18/rtl/afib/afib_params.svh)")
    ap.add_argument("--cache", type=Path, default=Path.home() / ".cache" / "afib_live" / "test_split_v18.npz")
    ap.add_argument("--port", default="/dev/ttyUSB1")
    ap.add_argument("--baud", type=int, default=115200)
    ap.add_argument("--patient", default="06995")
    ap.add_argument("--start", type=int, default=0, help="first window of the patient (index in its list)")
    ap.add_argument("--order", choices=["interleave", "as-is"], default="interleave",
                    help="interleave: alternates AFib/Normal windows of the patient (default, for the demo); "
                         "as-is: test-split order (all AFib first, then all Normal)")
    ap.add_argument("--max-windows", type=int, default=40)
    ap.add_argument("--speed", type=float, default=5.0, help="playback speed (1 = real time, 25 s/window)")
    ap.add_argument("--view", type=float, default=60.0, help="seconds of ECG visible")
    ap.add_argument("--no-plot", action="store_true", help="no plot, no pacing: bit-exact check only")
    ap.add_argument("--list-patients", action="store_true")
    ap.add_argument("--csv", type=Path, default=None)
    a = ap.parse_args()

    svh = a.svh or a.repo / "sw" / "af_v18" / "rtl" / "afib" / "afib_params.svh"
    ag, params, tag, x_q, y, pid, scale_x = load_test_split(a.repo, a.cache, svh)

    if a.list_patients:
        for p in sorted(set(pid.tolist())):
            m = pid == p
            print(f"{p}: {m.sum():5d} windows, {int(y[m].sum()):5d} AFib, {int((1 - y[m]).sum()):5d} Normal")
        return 0

    sel = np.where(pid == a.patient)[0]
    assert sel.size, f"patient {a.patient} not in the test split (use --list-patients)"
    if a.order == "interleave":
        af, nr = sel[y[sel] == 1], sel[y[sel] == 0]
        inter = [i for pair in zip(af, nr) for i in pair]
        m = min(len(af), len(nr))
        sel = np.array(inter + list(af[m:]) + list(nr[m:]), dtype=np.int64)
    sel = sel[a.start:a.start + a.max_windows]
    print(f"[data] patient {a.patient}: {sel.size} windows, order {a.order} "
          f"(windows are NOT contiguous in time: the split is grouped by class)")

    ref = ag.bit_true_forward(x_q[sel], params)
    exp_pred = np.asarray(ref["pred"], dtype=np.int64).reshape(-1)
    exp_logit = np.asarray(ref["acc_fc"], dtype=np.int64).reshape(-1)

    board = Board(a.port, a.baud)
    hello = board.ping()
    if hello is None:
        print("ERROR: no HELLO from the board. Is the v2 bitstream loaded? Press btnC and retry.")
        return 2
    print(f"[board] {hello}")
    if f"hash {EXPECTED_HASH:x}" not in hello:
        print("ERROR: firmware parameter hash differs from the host model")
        return 2

    plot = None if a.no_plot else LivePlot(a.patient, a.speed, a.view)
    csv_path = a.csv or Path(f"afib_live_{a.patient}_{time.strftime('%Y%m%d_%H%M%S')}.csv")
    rows, n_match, n_clin, n_err = [], 0, 0, 0

    try:
        for k, ti in enumerate(sel):
            if plot:
                if not plot.alive():
                    break
                plot.reveal(k, x_q[ti], frame_dt=0.05)
            tok = board.run(k, x_q[ti])
            pred = ferr = hw = cpu = None
            status = "NO_REPLY" if tok is None else tok[0]
            if tok and tok[0] == "R":
                pred, ferr, hw, cpu = (int(v) for v in tok[2:6])
                ok = (ferr == 0) and (pred == exp_pred[k])
                status = "OK" if ok else "MISMATCH"
                if hw != EXPECTED_HW_CYCLES:
                    status += "_HWCYC"
            elif tok:
                status = " ".join(tok)
            match = status == "OK"
            n_match += match
            n_err += not match
            n_clin += (pred is not None and pred == y[ti])
            rows.append([k, int(ti), a.patient, int(y[ti]), int(exp_pred[k]), int(exp_logit[k]),
                         pred, ferr, hw, cpu, status])
            print(f"{k:3d} test_idx {ti:5d} label {y[ti]} exp {exp_pred[k]} logit {exp_logit[k]:+7d} "
                  f"got {pred} hw {hw} cpu {cpu} {status}")
            if plot:
                plot.mark(k, int(y[ti]), pred, match, int(ti))
                n = k + 1
                plot.title(f"Paciente {a.patient} | NEORV32 + acelerador FA v18 (Basys 3, 50 MHz) | "
                           f"bit-exato vs INT8: {n_match}/{n} | acerto clínico: {n_clin}/{n} | "
                           f"latência HW {EXPECTED_HW_CYCLES / 50e3:.2f} ms/janela | {a.speed:g}x")
    except KeyboardInterrupt:
        print("interrupted")

    n = len(rows)
    with open(csv_path, "w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["k", "test_idx", "patient", "label", "exp_pred", "exp_logit",
                    "got", "ferr", "hw_cycles", "cpu_cycles", "status"])
        w.writerows(rows)
    print(f"--- summary --- windows {n}, bit-exact match {n_match}, errors {n_err}, "
          f"clinical {n_clin}/{n}  -> {csv_path}")
    print("RESULT:", "PASS" if n and n_err == 0 else "FAIL")
    if plot and plot.alive():
        plot.plt.ioff()
        plot.plt.show()
    return 0 if n and n_err == 0 else 1


if __name__ == "__main__":
    sys.exit(main())
