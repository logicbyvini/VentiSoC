#!/usr/bin/env python3
"""gds_layers.py - minimal GDSII stream reader (stdlib only).

Prints, per (layer, datatype), the number of BOUNDARY/PATH elements and
TEXT labels, the list of structures (cells) and the top-level bounding box of
a given structure. Used to cross-check the stream-out layer map (BE-07) and
to summarise the final GDS without third-party packages.

usage: gds_layers.py file.gds [top_cell]
"""
import struct
import sys
from collections import Counter

REC = {0x00: "HEADER", 0x01: "BGNLIB", 0x02: "LIBNAME", 0x03: "UNITS", 0x04: "ENDLIB",
       0x05: "BGNSTR", 0x06: "STRNAME", 0x07: "ENDSTR", 0x08: "BOUNDARY", 0x09: "PATH",
       0x0A: "SREF", 0x0B: "AREF", 0x0C: "TEXT", 0x0D: "LAYER", 0x0E: "DATATYPE",
       0x10: "XY", 0x11: "ENDEL", 0x12: "SNAME", 0x16: "TEXTTYPE", 0x19: "STRING",
       0x2D: "BOX"}


def records(path):
    with open(path, "rb") as f:
        data = f.read()
    i = 0
    while i + 4 <= len(data):
        ln, rt, dt = struct.unpack(">HBB", data[i:i + 4])
        if ln < 4:
            break
        yield REC.get(rt, rt), dt, data[i + 4:i + ln]
        i += ln


def main():
    path = sys.argv[1]
    top = sys.argv[2] if len(sys.argv) > 2 else None
    shapes, texts, cells = Counter(), Counter(), []
    cur, elem, layer, dtype, units = None, None, None, None, None
    bbox = None
    for name, _, payload in records(path):
        if name == "UNITS":
            units = payload
        elif name == "STRNAME":
            cur = payload.rstrip(b"\0").decode()
            cells.append(cur)
        elif name in ("BOUNDARY", "PATH", "TEXT", "BOX"):
            elem, layer, dtype = name, None, 0
        elif name == "LAYER":
            layer = struct.unpack(">h", payload)[0]
        elif name in ("DATATYPE", "TEXTTYPE"):
            dtype = struct.unpack(">h", payload)[0]
        elif name == "XY" and elem in ("BOUNDARY", "PATH", "BOX") and top and cur == top:
            n = len(payload) // 4
            pts = struct.unpack(">%di" % n, payload)
            xs, ys = pts[0::2], pts[1::2]
            b = (min(xs), min(ys), max(xs), max(ys))
            bbox = b if bbox is None else (min(bbox[0], b[0]), min(bbox[1], b[1]),
                                           max(bbox[2], b[2]), max(bbox[3], b[3]))
        elif name == "ENDEL":
            if elem == "TEXT":
                texts[(layer, dtype)] += 1
            elif elem:
                shapes[(layer, dtype)] += 1
            elem = None
    print(f"file: {path}")
    print(f"structures: {len(cells)}")
    print("layer:datatype  shapes  texts")
    for k in sorted(set(shapes) | set(texts)):
        print(f"  {k[0]:>3}:{k[1]:<3}      {shapes[k]:>7} {texts[k]:>6}")
    if top:
        if units:
            uu, dbu_m = struct.unpack(">dd", units)  # GDS 8-byte reals are not IEEE
        print(f"top cell '{top}' present: {top in cells}")
        if bbox:
            print(f"top-cell own-shape bbox (dbu): {bbox}")


if __name__ == "__main__":
    main()
