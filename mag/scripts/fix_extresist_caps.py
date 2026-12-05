#!/usr/bin/env python3
"""
fix_extresist_caps.py: remove the double-counted capacitance that Magic's
extresist adds to ground on resistor-split nets

See ../mom_cap/README.md (assuming current directory is mag/scripts)

For every net, the true capacitance to ground is taken from a
capacitance-only extraction of the same layout. Each grounded cap on that
net's segments in the RC netlist is scaled so their sum matches it.
Resistors and net-to-net coupling caps are left unchanged.

Usage: assuming running from the mag/ directory (so ../ from this file)
  python3 scripts/fix_extresist_caps.py ./spice/buffer_parax.spice ./spice/buffer_parax_c_only.spice -o ./spice/buffer_fixed_parax.spice
"""
import argparse, re, sys
from collections import defaultdict

SUFFIX = {"a": 1e-18, "f": 1e-15, "p": 1e-12, "n": 1e-9, "u": 1e-6, "m": 1e-3}

def to_float(s):
    m = re.fullmatch(r"([-+0-9.eE]+)([afpnum]?)", s.strip(), re.I)
    if not m:
        raise ValueError(f"cannot parse value '{s}'")
    return float(m[1]) * SUFFIX.get(m[2].lower(), 1.0)

def base(node):
    # LOOP_1.n6241 -> LOOP_1 ; LOOP_1.t0 -> LOOP_1 ; x/y.n3 -> x/y
    return re.sub(r"\.[nt]\d+$", "", node)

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
    t = line.split()
    if len(t) >= 4 and t[0][:1].upper() == "C" and not line.lstrip().startswith("*"):
        try:
            return t, to_float(t[3])
        except ValueError:
            return None
    return None

def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("rc", help="netlist from extraction WITH extresist")
    ap.add_argument("conly", help="netlist from extraction WITHOUT extresist (capacitance only)")
    ap.add_argument("-o", "--out", required=True)
    ap.add_argument("--ground", nargs="+", default=["VSS", "VSUBS", "0", "GND"],
                    help="net names treated as ground (default: VSS VSUBS 0 GND)")
    a = ap.parse_args()
    gnd = {g.upper() for g in a.ground}
    is_gnd = lambda n: base(n).upper() in gnd

    # 1. true capacitance to ground per net, from the C-only netlist
    target = defaultdict(float)
    for line in read_lines(a.conly):
        f = cap_fields(line)
        if not f:
            continue
        t, v = f
        n1, n2 = t[1], t[2]
        if is_gnd(n1) and not is_gnd(n2):
            target[base(n2)] += v
        elif is_gnd(n2) and not is_gnd(n1):
            target[base(n1)] += v

    # 2. grounded capacitance per net in the RC netlist
    lines = read_lines(a.rc)
    have = defaultdict(float)
    for line in lines:
        f = cap_fields(line)
        if not f:
            continue
        t, v = f
        n1, n2 = t[1], t[2]
        if is_gnd(n1) and not is_gnd(n2):
            have[base(n2)] += v
        elif is_gnd(n2) and not is_gnd(n1):
            have[base(n1)] += v

    # 3. scale factors (only for nets present in both; others untouched)
    scale = {}
    for net, h in have.items():
        if net in target and h > 0:
            scale[net] = target[net] / h

    # 4. rewrite
    out = []
    for line in lines:
        f = cap_fields(line)
        if f:
            t, v = f
            n1, n2 = t[1], t[2]
            net = None
            if is_gnd(n1) and not is_gnd(n2):
                net = base(n2)
            elif is_gnd(n2) and not is_gnd(n1):
                net = base(n1)
            if net in scale:
                t[3] = f"{v * scale[net]:.6g}"
                line = " ".join(t)
        out.append(line)
    open(a.out, "w").write("\n".join(out) + "\n")

    # report
    print(f"{'net':30s} {'RC (pF)':>10s} {'C-only (pF)':>12s} {'scale':>8s}")
    for net in sorted(scale, key=lambda n: -have[n]):
        if abs(scale[net] - 1) > 0.05:
            print(f"{net:30s} {have[net]*1e12:10.3f} {target[net]*1e12:12.3f} {scale[net]:8.3f}")
    missing = [n for n in have if n not in target]
    if missing:
        print(f"\nnote: {len(missing)} net(s) only in the RC netlist were left unchanged "
              f"(e.g. {', '.join(missing[:5])})", file=sys.stderr)
    print(f"\nwrote {a.out}")

if __name__ == "__main__":
    main()
