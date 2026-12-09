#!/usr/bin/env python3
"""Check every buffer corner run (from corners_buffer.sh) against the buffer requirements.

Usage (from any directory):
  python3 scripts/corners_summary_buffer.py                    # reads corners_buffer/
  python3 scripts/corners_summary_buffer.py --md --csv         # also writes results/corners_buffer.{md,csv} + PNGs

Hard requirements (must pass at every corner): phase margin, output range, slew rate (both edges),
gain and group-delay difference between tones for both channel plans. Soft items are reported with
their target but do not fail the corner. Limits live in buffer_results.REQS.
"""
import argparse, csv, os, re, sys
import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from simpaths import find_input, out_path
from buffer_results import REQS, NOTES, run_metrics, passes, limit_text, tags_in, overlay_plots, md_table, fmt

TAG = r"(tt|ss|ff|sf|fs)_T(-?\d+)_V([\d.]+)"
ORDER = {"tt": 0, "ss": 1, "ff": 2, "sf": 3, "fs": 4}
SHORT = {"PM_deg": "PM", "range_err_mV": "Range err", "SR_rise": "SR+", "SR_fall": "SR−",
         "flat10_dB": "ΔG 10M", "flat5_dB": "ΔG 5M", "dgd10_ns": "Δτ 10M", "dgd5_ns": "Δτ 5M",
         "T5M_dB": "T 5M", "T11M_dB": "T 11.6M", "offset_mV": "Offset", "P_mW": "P", "fu_MHz": "fu",
         "f3db_MHz": "f3dB", "gdc_dB": "G dc", "vout_hi": "Vout hi", "vout_lo": "Vout lo"}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("dir", nargs="?", default="corners_buffer")
    ap.add_argument("--md", nargs="?", const="", help="write Markdown (default results/corners_buffer.md); implies plots")
    ap.add_argument("--csv", nargs="?", const="", help="write per-corner CSV (default results/corners_buffer.csv)")
    ap.add_argument("--plot", action="store_true", help="write the overlay PNGs")
    a = ap.parse_args()

    d = find_input(a.dir)
    tags = sorted(tags_in(d, TAG), key=lambda t: (ORDER[re.fullmatch(TAG, t)[1]],
                                                  int(re.fullmatch(TAG, t)[2]), float(re.fullmatch(TAG, t)[3])))
    if not tags:
        sys.exit(f"no corner logs (<corner>_T<temp>_V<vdd>.log) in {d}/")

    runs = []
    for t in tags:
        c, temp, vdd = re.fullmatch(TAG, t).groups()
        m = run_metrics(d, t, float(vdd))
        m.update(tag=t, corner=c, temp=int(temp), vdd=float(vdd))
        m["fails"] = [k for k, *_, hard in REQS if hard and passes(k, m[k], m["vdd"]) is False]
        runs.append(m)

    bad = [r["tag"] for r in runs if not r["ok"]]
    nfail = sum(1 for r in runs if r["fails"])
    print(f"{len(runs)} corners from {d}/" + (f", {len(bad)} without measurements: {', '.join(bad[:5])}" if bad else ""))

    # worst case per requirement
    hdr = ["Requirement", "Limit", "Worst", "Worst corner", "Typical (tt, 27 C, 3.3 V)", "Corners passing"]
    rows = []
    typ = next((r for r in runs if r["tag"] == "tt_T27_V3.3"), None)
    for k, label, unit, _, sense, hard in REQS:
        vals = [(r[k], r) for r in runs if np.isfinite(r[k])]
        if not vals:
            rows.append([label + ("" if hard else " (soft)"), limit_text(k) + f" {unit}", "—", "—", "—", "—"])
            continue
        if sense in ("min",):
            v, r = min(vals, key=lambda x: x[0])
        elif sense == "absmax":
            v, r = max(vals, key=lambda x: abs(x[0]))
        elif sense == "max":
            v, r = max(vals, key=lambda x: x[0])
        else:
            v, r = min(vals, key=lambda x: x[0])
        res = [passes(k, x[k], x["vdd"]) for x in runs]
        npass = sum(1 for p in res if p)
        ncheck = sum(1 for p in res if p is not None)
        rows.append([label + ("" if hard else " (soft)"), limit_text(k) + f" {unit}", f"{fmt(v)} {unit}", r["tag"],
                     f"{fmt(typ[k]) if typ else '—'} {unit}", f"{npass}/{ncheck}" if ncheck else "—"])

    w = [max(len(h), *(len(x[i]) for x in rows)) for i, h in enumerate(hdr)]
    print("  ".join(h.ljust(w[i]) for i, h in enumerate(hdr)))
    for x in rows:
        print("  ".join(c.ljust(w[i]) for i, c in enumerate(x)))
    verdict = ("PASS: every corner meets every hard requirement" if nfail == 0 else
               f"FAIL: {nfail} of {len(runs)} corners miss at least one hard requirement")
    print("\n" + verdict)
    for r in runs:
        if r["fails"]:
            print(f"  {r['tag']}: " + ", ".join(f"{SHORT[k]} = {fmt(r[k])}" for k in r["fails"]))

    keys = [k for k, *_ in REQS]
    if a.csv is not None:
        cp = out_path(a.csv or "corners_buffer.csv")
        with open(cp, "w", newline="") as fh:
            cw = csv.writer(fh)
            cw.writerow(["corner", "temp_C", "vdd_V"] + keys + ["hard_fails"])
            for r in runs:
                cw.writerow([r["corner"], r["temp"], r["vdd"]] + [r[k] for k in keys] + [" ".join(r["fails"])])
        print(f"wrote {cp}")

    pngs = []
    if a.plot or a.md is not None:
        worst = [r["tag"] for r in runs if r["fails"]]
        pngs = overlay_plots(d, tags, "corners_buffer", f"Buffer corners ({len(runs)})", out_path, highlight=worst)
        for _, p in pngs:
            print(f"wrote {p}")

    if a.md is not None:
        mp = out_path(a.md or "corners_buffer.md")
        md_dir = os.path.dirname(os.path.abspath(mp))
        with open(mp, "w") as fh:
            fh.write("# Buffer corners\n\n")
            fh.write("5 MOS corners (tt, ss, ff, sf, fs; resistors ss/ff with the MOS corner) × −40 / 27 / 125 °C "
                     "× VDD 3.0 / 3.3 / 3.6 V, with the 500 Ω + 5 pF pad load. VIN's DC level and the step levels "
                     "scale with VDD, as the on-chip Vref divider does.\n\n")
            fh.write("## Results\n\n")
            fh.write(f"**{verdict}.**\n\n")
            fh.write(md_table(hdr, rows))
            fh.write("\nNotes on the limits:\n\n" + "".join(f"- {SHORT[k]}: {v}\n" for k, v in NOTES.items()))
            if nfail:
                fh.write("\nCorners that miss a hard requirement:\n\n")
                for r in runs:
                    if r["fails"]:
                        fh.write(f"- `{r['tag']}`: " + ", ".join(f"{SHORT[k]} = {fmt(r[k])}" for k in r["fails"]) + "\n")
            fh.write("\n### All corners\n\n<details><summary>Table</summary>\n\n")
            cols = ["PM_deg", "range_err_mV", "SR_rise", "SR_fall", "flat10_dB", "flat5_dB", "dgd10_ns", "dgd5_ns",
                    "T5M_dB", "T11M_dB", "offset_mV", "P_mW"]
            fh.write(md_table(["Corner"] + [SHORT[k] for k in cols] + ["Hard fails"],
                              [[r["tag"]] + [fmt(r[k]) for k in cols] + [" ".join(SHORT[k] for k in r["fails"]) or "—"]
                               for r in runs]))
            fh.write("\n</details>\n")
            for title, p in pngs:
                fh.write(f"\n### {title}\n\n![{title}]({os.path.relpath(os.path.abspath(p), md_dir)})\n")
            if nfail:
                fh.write("\nFailing corners are drawn in red in the plots.\n")
        print(f"wrote {mp}")


if __name__ == "__main__":
    main()
