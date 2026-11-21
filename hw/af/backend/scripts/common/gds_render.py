#!/usr/bin/env python3
"""gds_render.py - render the top cell of a GDSII file to PNG (stdlib + matplotlib).

Draws the routing / PG shapes of the top cell per layer and the outline of every
placed standard cell (bounding box of its OUTLINE layer 235, or of all its shapes).
FreePDK45 layer numbers (metal1 = 11 ... metal10 = 29).

usage: gds_render.py in.gds top_cell out.png [--layers 11,13,...] [--no-cells]
"""
import argparse
import struct
from collections import defaultdict

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt                      # noqa: E402
from matplotlib.collections import PolyCollection    # noqa: E402


def gds_real8(b):
    """GDSII excess-64 8-byte real."""
    sign = -1.0 if b[0] & 0x80 else 1.0
    exp = (b[0] & 0x7F) - 64
    mant = int.from_bytes(b[1:], "big") / float(1 << 56)
    return sign * mant * (16.0 ** exp)


def read_gds(path):
    data = open(path, "rb").read()
    i = 0
    cells = {}
    cur = None
    el = None
    units = None
    while i + 4 <= len(data):
        ln, rt, _ = struct.unpack(">HBB", data[i:i + 4])
        if ln < 4:
            break
        p = data[i + 4:i + ln]
        i += ln
        if rt == 0x03:
            units = (gds_real8(p[:8]), gds_real8(p[8:16]))
        elif rt == 0x06:
            cur = {"shapes": defaultdict(list), "refs": []}
            cells[p.rstrip(b"\0").decode()] = cur
        elif rt in (0x08, 0x2D):                    # BOUNDARY, BOX
            el = {"t": "poly", "layer": 0}
        elif rt == 0x09:                            # PATH
            el = {"t": "path", "layer": 0, "width": 0}
        elif rt == 0x0A:                            # SREF
            el = {"t": "sref", "mirror": False, "angle": 0.0}
        elif rt in (0x0C, 0x0B):                    # TEXT / AREF (ignored)
            el = {"t": "skip"}
        elif rt == 0x0D and el is not None:
            el["layer"] = struct.unpack(">h", p)[0]
        elif rt == 0x0F and el is not None:         # WIDTH
            el["width"] = struct.unpack(">i", p)[0]
        elif rt == 0x12 and el is not None:         # SNAME
            el["sname"] = p.rstrip(b"\0").decode()
        elif rt == 0x1A and el is not None:         # STRANS
            el["mirror"] = bool(p[0] & 0x80)
        elif rt == 0x1C and el is not None:         # ANGLE
            el["angle"] = gds_real8(p)
        elif rt == 0x10 and el is not None:         # XY
            n = len(p) // 4
            v = struct.unpack(">%di" % n, p)
            el["xy"] = list(zip(v[0::2], v[1::2]))
        elif rt == 0x11 and el is not None:         # ENDEL
            if el["t"] == "poly" and "xy" in el:
                cur["shapes"][el["layer"]].append(el["xy"])
            elif el["t"] == "path" and "xy" in el:
                cur["shapes"][el["layer"]].append(path_to_poly(el["xy"], el["width"]))
            elif el["t"] == "sref":
                cur["refs"].append(el)
            el = None
    return cells, units


def path_to_poly(xy, w):
    h = abs(w) / 2.0
    xs = [p[0] for p in xy]
    ys = [p[1] for p in xy]
    x0, x1, y0, y1 = min(xs) - h, max(xs) + h, min(ys) - h, max(ys) + h
    return [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]


def bbox(polys):
    xs = [x for p in polys for x, _ in p]
    ys = [y for p in polys for _, y in p]
    return min(xs), min(ys), max(xs), max(ys)


def xform(pt, ref):
    x, y = pt
    if ref["mirror"]:
        y = -y
    a = int(round(ref["angle"])) % 360
    if a == 90:
        x, y = -y, x
    elif a == 180:
        x, y = -x, -y
    elif a == 270:
        x, y = y, -x
    ox, oy = ref["xy"][0]
    return x + ox, y + oy


COLORS = {11: "#1f77b4", 13: "#d62728", 15: "#2ca02c", 17: "#ff7f0e", 19: "#9467bd",
          21: "#8c564b", 23: "#e377c2", 25: "#17becf", 27: "#7f7f7f", 29: "#bcbd22"}
NAMES = {11: "metal1", 13: "metal2", 15: "metal3", 17: "metal4", 19: "metal5",
         21: "metal6", 23: "metal7", 25: "metal8", 27: "metal9", 29: "metal10"}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("gds")
    ap.add_argument("top")
    ap.add_argument("png")
    ap.add_argument("--layers", default="11,13,15,17,19,21,23,25")
    ap.add_argument("--no-cells", action="store_true")
    ap.add_argument("--title", default="")
    a = ap.parse_args()
    cells, units = read_gds(a.gds)
    dbu_um = units[1] / 1e-6 if units else 1e-3
    top = cells[a.top]
    fig, ax = plt.subplots(figsize=(9, 9), dpi=160)
    ax.set_facecolor("#101418")
    if not a.no_cells:
        outl = {}
        boxes = []
        for r in top["refs"]:
            c = cells.get(r["sname"])
            if c is None:
                continue
            if r["sname"] not in outl:
                shp = c["shapes"].get(235) or [p for ps in c["shapes"].values() for p in ps]
                outl[r["sname"]] = bbox(shp) if shp else None
            b = outl[r["sname"]]
            if b is None:
                continue
            pts = [xform(p, r) for p in [(b[0], b[1]), (b[2], b[1]), (b[2], b[3]), (b[0], b[3])]]
            boxes.append([(x * dbu_um, y * dbu_um) for x, y in pts])
        ax.add_collection(PolyCollection(boxes, facecolors="#3a4a5a", edgecolors="#6f8090",
                                         linewidths=0.15))
    handles = []
    for L in [int(x) for x in a.layers.split(",")]:
        polys = [[(x * dbu_um, y * dbu_um) for x, y in p] for p in top["shapes"].get(L, [])]
        if not polys:
            continue
        ax.add_collection(PolyCollection(polys, facecolors=COLORS.get(L, "w"), alpha=0.55,
                                         edgecolors="none"))
        handles.append(plt.Rectangle((0, 0), 1, 1, color=COLORS.get(L, "w"),
                                     label=f"{NAMES.get(L, L)} ({len(polys)})"))
    allp = [p for ps in top["shapes"].values() for p in ps]
    x0, y0, x1, y1 = bbox(allp)
    ax.set_xlim(x0 * dbu_um - 1, x1 * dbu_um + 1)
    ax.set_ylim(y0 * dbu_um - 1, y1 * dbu_um + 1)
    ax.set_aspect("equal")
    ax.set_xlabel("x (um)")
    ax.set_ylabel("y (um)")
    ax.set_title(a.title or a.top)
    if handles:
        ax.legend(handles=handles, loc="upper right", fontsize=7, framealpha=0.8)
    fig.tight_layout()
    fig.savefig(a.png)
    print(f"wrote {a.png}: bbox {x0*dbu_um:.2f},{y0*dbu_um:.2f}"
          f" - {x1*dbu_um:.2f},{y1*dbu_um:.2f} um")


if __name__ == "__main__":
    main()
