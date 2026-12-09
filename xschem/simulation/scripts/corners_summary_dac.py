#!/usr/bin/env python3
"""DC linearity of DAC + switches + buffer at every corner run of corners_dac.sh.

Usage (from xschem/simulation):
  python3 scripts/corners_summary_dac.py                      # reads corners_dac/ (here or in ../sim_runs)
  python3 scripts/corners_summary_dac.py --md --csv           # also writes results/corners_dac.{md,csv} + PNGs
  python3 scripts/corners_summary_dac.py --dnl-spec 0.5 --inl-spec 1.0

Hard requirements at every corner: max |DNL| <= dnl-spec, max |INL| (best fit) <= inl-spec, monotonic.
Reported but not gated: endpoint INL, LSB, gain error, mid-scale offset and the output at codes 0 and 255.
"""
import argparse, csv, os, re, sys
import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from simpaths import find_input, out_path
from dnl_inl import load, linearity, NCODES

TAG = r"(tt|ss|ff|sf|fs)_T(-?\d+)_V([\d.]+)"
ORDER = {"tt": 0, "ss": 1, "ff": 2, "sf": 3, "fs": 4}


def fmt(v, nd=3):
    return "—" if v is None or not np.isfinite(v) else f"{v:.{nd}f}"


def md_table(hdr, rows):
    return "| " + " | ".join(hdr) + " |\n|" + "---|" * len(hdr) + "\n" + \
           "".join("| " + " | ".join(r) + " |\n" for r in rows)


def make_plots(runs, highlight):
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    pngs = []
    cols = plt.rcParams["axes.prop_cycle"].by_key()["color"]
    fig, (a1, a2) = plt.subplots(2, 1, sharex=True, figsize=(9, 6))
    for i, r in enumerate(runs):
        kw = dict(lw=1.2 if r["tag"] in highlight else 0.7, color=cols[i % len(cols)], label=r["tag"])
        a1.plot(np.arange(1, NCODES), r["dnl"], **kw)
        a2.plot(np.arange(NCODES), r["inl_bf"], **kw)
    for ax in (a1, a2):
        ax.grid(alpha=0.3)
        for k in range(32, NCODES, 32):
            ax.axvline(k, color="grey", lw=0.4, ls=":")
    a1.set_ylabel("DNL (LSB)"); a2.set_ylabel("INL best-fit (LSB)"); a2.set_xlabel("code")
    a1.set_title(f"DAC + buffer corners: DNL and INL (dotted: segment boundaries)")
    if len(runs) <= 12:
        a1.legend(fontsize=7, ncol=3)
    fig.tight_layout(); p = out_path("corners_dac_dnl_inl.png"); fig.savefig(p, dpi=150); plt.close(fig)
    pngs.append(("DNL and INL", p))

    fig, ax = plt.subplots(figsize=(9, 4))
    for i, r in enumerate(runs):
        ax.plot(np.arange(NCODES), r["v"], lw=0.8, color=cols[i % len(cols)], label=r["tag"])
    ax.set_xlabel("code"); ax.set_ylabel("output at pad (V)"); ax.grid(alpha=0.3)
    ax.set_title("DAC + buffer corners: DC transfer")
    if len(runs) <= 12:
        ax.legend(fontsize=7, ncol=3)
    fig.tight_layout(); p = out_path("corners_dac_transfer.png"); fig.savefig(p, dpi=150); plt.close(fig)
    pngs.append(("DC transfer", p))
    return pngs


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("dir", nargs="?", default="corners_dac")
    ap.add_argument("--dnl-spec", type=float, default=1.0)
    ap.add_argument("--inl-spec", type=float, default=1.0)
    ap.add_argument("--md", nargs="?", const="", help="write Markdown (default results/corners_dac.md); implies plots")
    ap.add_argument("--csv", nargs="?", const="", help="write per-corner CSV (default results/corners_dac.csv)")
    ap.add_argument("--plot", action="store_true", help="write the PNGs")
    a = ap.parse_args()

    d = find_input(a.dir)
    files = [f for f in os.listdir(d) if re.fullmatch(TAG, f)] if os.path.isdir(d) else []
    files.sort(key=lambda t: (ORDER[re.fullmatch(TAG, t)[1]], int(re.fullmatch(TAG, t)[2]), float(re.fullmatch(TAG, t)[3])))
    logs = [f[:-4] for f in os.listdir(d) if f.endswith(".log") and re.fullmatch(TAG, f[:-4])] if os.path.isdir(d) else []
    if not files and not logs:
        sys.exit(f"no corner results (<corner>_T<temp>_V<vdd>) in {d}/")

    runs, failed = [], sorted(set(logs) - set(files))
    for t in files:
        c, temp, vdd = re.fullmatch(TAG, t).groups()
        try:
            r = linearity(load(os.path.join(d, t)), float(vdd))
        except Exception as e:                      # truncated or failed run
            failed.append(t); print(f"  {t}: {e}")
            continue
        r.update(tag=t, corner=c, temp=int(temp), vdd=float(vdd))
        r["fails"] = [n for n, ok in (("DNL", r["dnl_max"] <= a.dnl_spec), ("INL", r["inl_bf_max"] <= a.inl_spec),
                                       ("monotonic", r["monotonic"])) if not ok]
        runs.append(r)
    if not runs:
        sys.exit(f"no usable corner results in {d}/")

    hdr = ["Corner", "max |DNL| (LSB)", "at step", "max |INL| bf (LSB)", "max |INL| ep (LSB)", "Monotonic",
           "LSB (mV)", "Gain err (%)", "Offset (LSB)", "Out @ code 0 (V)", "Out @ code 255 (V)", "Result"]
    rows = [[r["tag"], fmt(r["dnl_max"]), f"{r['dnl_worst_code']}→{r['dnl_worst_code'] + 1}", fmt(r["inl_bf_max"]),
             fmt(r["inl_ep_max"]), "yes" if r["monotonic"] else "NO", fmt(r["lsb_mV"]), fmt(r["gain_err_pct"], 2),
             fmt(r["offset_lsb"], 2), fmt(r["v_code0"]), fmt(r["v_code255"]),
             "pass" if not r["fails"] else "FAIL: " + ", ".join(r["fails"])] for r in runs]
    rows += [[t] + ["—"] * 10 + ["simulation failed"] for t in failed]

    w = [max(len(h), *(len(x[i]) for x in rows)) for i, h in enumerate(hdr)]
    print("  ".join(h.ljust(w[i]) for i, h in enumerate(hdr)))
    for x in rows:
        print("  ".join(c.ljust(w[i]) for i, c in enumerate(x)))
    nfail = sum(1 for r in runs if r["fails"])
    wd = max(runs, key=lambda r: r["dnl_max"]); wi = max(runs, key=lambda r: r["inl_bf_max"])
    verdict = (f"{'PASS' if nfail == 0 else 'FAIL'}: {len(runs) - nfail}/{len(runs)} simulated corners meet "
               f"|DNL| ≤ {a.dnl_spec:g} LSB, |INL| ≤ {a.inl_spec:g} LSB and monotonicity; worst DNL "
               f"{wd['dnl_max']:.3f} LSB ({wd['tag']}), worst INL {wi['inl_bf_max']:.3f} LSB ({wi['tag']})")
    if failed:
        verdict += f"; {len(failed)} corners did not simulate ({', '.join(failed)}), see their .log files"
    print("\n" + verdict)

    if a.csv is not None:
        cp = out_path(a.csv or "corners_dac.csv")
        keys = ["dnl_max", "dnl_worst_code", "inl_bf_max", "inl_ep_max", "monotonic", "lsb_mV", "gain_err_pct",
                "offset_lsb", "v_code0", "v_code255"]
        with open(cp, "w", newline="") as fh:
            cw = csv.writer(fh)
            cw.writerow(["corner", "temp_C", "vdd_V"] + keys + ["fails"])
            for r in runs:
                cw.writerow([r["corner"], r["temp"], r["vdd"]] + [r[k] for k in keys] + [" ".join(r["fails"])])
        print(f"wrote {cp}")

    pngs = make_plots(runs, {r["tag"] for r in runs if r["fails"]}) if (a.plot or a.md is not None) else []
    for _, p in pngs:
        print(f"wrote {p}")

    if a.md is not None:
        mp = out_path(a.md or "corners_dac.md")
        md_dir = os.path.dirname(os.path.abspath(mp))
        temps = sorted({r["temp"] for r in runs}); vdds = sorted({r["vdd"] for r in runs})
        with open(mp, "w") as fh:
            fh.write("# DAC corners\n\n")
            fh.write("DC sweep of all 256 codes through the DAC, switches and buffer (tb_analog_top_parax), measured "
                     "at the pad side of the 500 Ω pad model. MOS corners tt, ss, ff, sf, fs (resistors ss/ff with "
                     "the MOS corner) at " + " / ".join(f"{t} °C" for t in temps) + ", VDD = "
                     + " / ".join(f"{v:g} V" for v in vdds) + ".\n\n")
            fh.write("## Results\n\n")
            fh.write(f"**{verdict}.**\n\n")
            fh.write(md_table(hdr, rows))
            fh.write("\nDNL and INL use each corner's own endpoint LSB, so they measure linearity only. Gain error "
                     "compares that LSB with the ideal (2/3)·VDD/256; offset is the mid-scale output (codes 127 and "
                     "128) minus VDD/2, in ideal LSB.\n")
            for title, p in pngs:
                fh.write(f"\n### {title}\n\n![{title}]({os.path.relpath(os.path.abspath(p), md_dir)})\n")
        print(f"wrote {mp}")


if __name__ == "__main__":
    main()
