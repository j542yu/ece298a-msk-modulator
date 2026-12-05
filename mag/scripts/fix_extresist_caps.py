#!/usr/bin/env python3
"""
fix_extresist_caps.py: remove the double-counted capacitance that Magic's
extresist adds to ground on resistor-split nets.

Why: when extresist splits a net into segments, it spreads the net's TOTAL
capacitance (coupling + substrate) to ground along the segments, while
ext2spice still writes the coupling caps. Each coupling cap is then counted
twice (once net-to-net, once net-to-ground). For a MOM cap that is ~1.5 pF.

How: for every net, the true capacitance to ground is taken from a
capacitance-only extraction of the same layout. Each grounded cap on that
net's segments in the RC netlist is scaled so their sum matches it.
Resistors and net-to-net coupling caps are left unchanged.

Net names are matched hierarchically and case-insensitively:
  buffer_0.Vb.t11, buffer_0.Vb.n3, buffer_0/Vb, BUFFER_0/VB  ->  buffer_0.vb
so extractions of higher-level cells work (the segment suffix .nNNN / .tNNN
is stripped, '/' and '.' are treated as the same hierarchy separator).

Usage: (assuming running from mag/, not mag/scripts/)
  python3 fix_extresist_caps.py ./spice/analog_top_parax.spice ./spice/analog_top_parax_c_only.spice -o ./spice/analog_top_fixed_parax.spice
  python3 fix_extresist_caps.py /spice/analog_top_parax.spice ./spice/analog_top_parax_c_only.spice -o ./spice/analog_top_fixed_parax.spice --ground VGND VSUBS
"""
import argparse, re, sys
from collections import defaultdict

SUFFIX = {"a": 1e-18, "f": 1e-15, "p": 1e-12, "n": 1e-9, "u": 1e-6, "m": 1e-3}
DEFAULT_GROUND = ["VSS", "VGND", "GND", "VSUBS", "0"]

def to_float(s):
    m = re.fullmatch(r"([-+0-9.eE]+)([afpnum]?)", s.strip(), re.I)
    if not m:
        raise ValueError(f"cannot parse value '{s}'")
    return float(m[1]) * SUFFIX.get(m[2].lower(), 1.0)

SEG = re.compile(r"\.[nt]\d+$", re.I)

def net_of(node):
    """Hierarchical net name without extresist segment suffix, normalised."""
    n = node.strip().lower().replace("/", ".")
    while SEG.search(n):
        n = SEG.sub("", n)
    return n

def read_lines(path):
    """Join SPICE '+' continuation lines."""
    out = []
    for raw in open(path):
        line = raw.rstrip("\n")
        if line.startswith("+") and out:
            out[-1] += " " + line[1:].strip()
        else:
            out.append(line)
    return out

def cap_fields(line):
    s = line.lstrip()
    if not s or s[0] in "*$.":
        return None
    t = s.split()
    if len(t) >= 4 and t[0][0].upper() == "C":
        try:
            return t, to_float(t[3])
        except ValueError:
            return None
    return None

def make_is_gnd(names):
    g = {n.lower() for n in names}
    # a ground net may appear with a hierarchy prefix (buffer_0.vss) - treat the
    # last component as the name only for local supply nets of subcells
    def is_gnd(node):
        n = net_of(node)
        return n in g or n.split(".")[-1] in g
    return is_gnd

def grounded_totals(lines, is_gnd):
    tot = defaultdict(float)
    for line in lines:
        f = cap_fields(line)
        if not f:
            continue
        t, v = f
        a, b = t[1], t[2]
        if is_gnd(a) and not is_gnd(b):
            tot[net_of(b)] += v
        elif is_gnd(b) and not is_gnd(a):
            tot[net_of(a)] += v
    return tot

def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("rc", help="netlist from extraction WITH extresist")
    ap.add_argument("conly", help="netlist from extraction WITHOUT extresist (capacitance only)")
    ap.add_argument("-o", "--out", required=True)
    ap.add_argument("--ground", nargs="+", default=DEFAULT_GROUND,
                    help=f"net names treated as ground (default: {' '.join(DEFAULT_GROUND)}); "
                         "matched case-insensitively, with or without a hierarchy prefix")
    ap.add_argument("--min-change", type=float, default=0.05,
                    help="only list nets whose grounded cap changes by more than this fraction (default 0.05)")
    a = ap.parse_args()
    is_gnd = make_is_gnd(a.ground)

    target = grounded_totals(read_lines(a.conly), is_gnd)
    lines = read_lines(a.rc)
    have = grounded_totals(lines, is_gnd)

    scale = {n: target[n] / h for n, h in have.items() if n in target and h > 0}

    out = []
    for line in lines:
        f = cap_fields(line)
        if f:
            t, v = f
            a_, b_ = t[1], t[2]
            net = None
            if is_gnd(a_) and not is_gnd(b_):
                net = net_of(b_)
            elif is_gnd(b_) and not is_gnd(a_):
                net = net_of(a_)
            if net in scale:
                t[3] = f"{v * scale[net]:.6g}"
                line = " ".join(t)
        out.append(line)
    open(a.out, "w").write("\n".join(out) + "\n")

    # report
    changed = [n for n in scale if abs(scale[n] - 1) > a.min_change]
    print(f"{len(have)} nets with grounded caps in RC netlist, {len(target)} in C-only, "
          f"{len(scale)} matched, {len(changed)} changed by >{a.min_change:.0%}\n")
    if changed:
        print(f"{'net':40s} {'RC (pF)':>10s} {'C-only (pF)':>12s} {'scale':>8s}")
        for n in sorted(changed, key=lambda n: -(have[n] - target[n])):
            print(f"{n:40s} {have[n]*1e12:10.3f} {target[n]*1e12:12.3f} {scale[n]:8.3f}")
    miss = sorted((n for n in have if n not in target), key=lambda n: -have[n])
    if miss:
        print(f"\nWARNING: {len(miss)} net(s) in the RC netlist have no match in the C-only "
              f"netlist and were left unchanged. Largest:", file=sys.stderr)
        for n in miss[:10]:
            print(f"  {n:40s} {have[n]*1e12:10.3f} pF", file=sys.stderr)
        print("If big ones are listed, check that both netlists come from the same cell and "
              "hierarchy settings, and that --ground names your ground net.", file=sys.stderr)
    print(f"\nwrote {a.out}")

if __name__ == "__main__":
    main()
