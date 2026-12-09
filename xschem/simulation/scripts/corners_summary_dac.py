#!/usr/bin/env python3
"""Compile DNL/INL for every corner run into one table.

Usage (from the simulation directory):
  python3 corners_summary_dac.py                       # reads corners/*_T*_V*
  python3 corners_summary_dac.py 'corners_dac/*_V*' 1 --csv corners_dac.csv --md corners_dac.md

Expects corners_dac.sh file names: <corner>_T<temp>_V<vhi>, e.g. ss_T125_V3.0.
Reuses linearity() and load() from DNL/INL script (dnl_inl.py, which must sit
in the same directory as this file.
"""
import argparse, csv, glob, os, re, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
try:
    from dnl_inl import load, linearity
except ImportError:
    from dac_linearity import load, linearity

NAME = re.compile(r"(?P<corner>[a-z]+)_T(?P<temp>-?\d+)_V(?P<vhi>\d+(?:\.\d+)?)")
CORNER_ORDER = {"tt": 0, "ss": 1, "ff": 2, "sf": 3, "fs": 4}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("pattern", nargs="?", default="corners_dac/*_T*_V*")
    ap.add_argument("--csv", help="also write the table as CSV")
    ap.add_argument("--md", help="also write the table as Markdown (for your report)")
    a = ap.parse_args()

    files = [f for f in glob.glob(a.pattern)
             if NAME.search(os.path.basename(f)) and not f.endswith((".spice", ".txt.log"))
             and not os.path.basename(f).startswith(("log_", "tb_"))]
    if not files:
        sys.exit(f"no result files match {a.pattern}")

    rows = []
    for f in files:
        m = NAME.search(os.path.basename(f))
        vhi = float(m["vhi"])
        r = linearity(load(f), vhi)          # ideal LSB uses this run's supply
        rows.append(dict(corner=m["corner"].upper(), temp_C=int(m["temp"]), vhi_V=vhi,
                         lsb_mV=r["lsb_mV"], offset_LSB=r["offset_lsb"], gain_err_pct=r["gain_err_pct"],
                         max_DNL=r["dnl_max"], DNL_step=f"{r['dnl_worst_code']}->{r['dnl_worst_code'] + 1}",
                         max_INL_ep=r["inl_ep_max"], max_INL_bf=r["inl_bf_max"],
                         monotonic="yes" if r["monotonic"] else "NO"))
    rows.sort(key=lambda r: (CORNER_ORDER.get(r["corner"].lower(), 9), r["temp_C"], r["vhi_V"]))

    hdr = ["Corner", "Temp (C)", "Vhi (V)", "LSB (mV)", "Offset (LSB)", "Gain err (%)",
           "max abs DNL (LSB)", "Worst step", "max abs INL ep (LSB)", "max abs INL bf (LSB)", "Monotonic"]
    keys = ["corner", "temp_C", "vhi_V", "lsb_mV", "offset_LSB", "gain_err_pct",
            "max_DNL", "DNL_step", "max_INL_ep", "max_INL_bf", "monotonic"]
    fmt = lambda k, v: f"{v:.3f}" if isinstance(v, float) and k not in ("vhi_V",) else str(v)

    table = [[fmt(k, r[k]) for k in keys] for r in rows]
    w = [max(len(h), *(len(t[i]) for t in table)) for i, h in enumerate(hdr)]
    print("  ".join(h.rjust(w[i]) for i, h in enumerate(hdr)))
    for t in table:
        print("  ".join(c.rjust(w[i]) for i, c in enumerate(t)))

    worst = lambda k: max(rows, key=lambda r: r[k])
    print(f"\n{len(rows)} corners. Worst cases:")
    for k, label in (("max_DNL", "max|DNL|"), ("max_INL_bf", "max|INL| bf"), ("max_INL_ep", "max|INL| ep")):
        r = worst(k)
        print(f"  {label:12s} {r[k]:.3f} LSB at {r['corner']} {r['temp_C']} C {r['vhi_V']} V")
    bad = [r for r in rows if r["monotonic"] == "NO"]
    print(f"  monotonic in {len(rows) - len(bad)}/{len(rows)} corners")

    if a.csv:
        with open(a.csv, "w", newline="") as fh:
            cw = csv.writer(fh); cw.writerow(hdr); cw.writerows(table)
        print(f"wrote {a.csv}")
    if a.md:
        with open(a.md, "w") as fh:
            fh.write("| " + " | ".join(hdr) + " |\n|" + "---|" * len(hdr) + "\n")
            for t in table:
                fh.write("| " + " | ".join(t) + " |\n")
        print(f"wrote {a.md}")


if __name__ == "__main__":
    main()
