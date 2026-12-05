#!/usr/bin/env python3
"""
cap_summary.py: total extracted capacitance per pair of nets.

Segments from extresist (.nNNN / .tNNN) are merged back into their net, the
full hierarchical name is kept (buffer_0.Vb stays buffer_0.vb, it is NOT
collapsed to buffer_0), and '/' and '.' are treated as the same separator.

Usage:
  python3 cap_summary.py netlist.spice            # top 30 pairs
  python3 cap_summary.py netlist.spice -n 60
  python3 cap_summary.py netlist.spice --net vout  # only pairs touching nets matching 'vout'
"""
import argparse, re
from collections import defaultdict
from fix_extresist_caps import read_lines, cap_fields, net_of

ap = argparse.ArgumentParser()
ap.add_argument("netlist")
ap.add_argument("-n", type=int, default=30, help="number of pairs to show (default 30)")
ap.add_argument("--net", help="only show pairs where either net contains this text")
a = ap.parse_args()

tot = defaultdict(float)
for line in read_lines(a.netlist):
    f = cap_fields(line)
    if not f:
        continue
    t, v = f
    x, y = sorted((net_of(t[1]), net_of(t[2])))
    if x == y:
        continue
    tot[(x, y)] += v

rows = sorted(tot.items(), key=lambda kv: -kv[1])
if a.net:
    k = a.net.lower()
    rows = [r for r in rows if k in r[0][0] or k in r[0][1]]
for (x, y), v in rows[:a.n]:
    print(f"{x + ' -- ' + y:60s} {v*1e12:9.3f} pF")
