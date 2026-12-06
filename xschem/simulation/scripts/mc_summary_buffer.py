#!/usr/bin/env python3
"""Summarize the buffer (op-amp) Monte Carlo runs: output offset, fu, PM, T at 5 MHz.
 
Usage (from any directory):
  python3 mc_summary_buffer.py                         # reads mc_buffer_all/
  python3 mc_summary_buffer.py --mode mm --plot --md --csv
  python3 mc_summary_buffer.py mc_op_amp_glob --plot --md
 
Input: <dir>/summary.txt (from the Monte Carlo shell script) for the per-run offset and
<dir>/mc_<i> loop-gain curves. <dir> is looked up in the current directory, then in
scripts/, simulation/ and results/. The mode (all, mm, glob) comes from --mode or from
the folder name's suffix.
 
Output, all in xschem/simulation/results/ and named after the mode:
  mc_buffer_<mode>.md, mc_buffer_<mode>.csv, mc_buffer_<mode>_hist.png, mc_buffer_<mode>_bode.png
--md / --csv take an optional file name to override this. --md also makes the PNGs and embeds them.
"""
import argparse, csv, glob, os, re, sys
import numpy as np
 
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from simpaths import find_input, mode_of, out_path, MODES
from loop_gain import load, metrics
 
OFFSET_3S_MAX, PM_MIN, T5M_MIN = 20.0, 45.0, 18.0     # pass limits (mV, deg, dB)
 
 
def read_offsets(d):
    off = {}
    p = os.path.join(d, "summary.txt")
    if os.path.exists(p):
        for line in open(p).read().splitlines()[1:]:
            c = line.split()
            if len(c) >= 3 and c[2] != "FAIL":
                off[int(c[0])] = float(c[2])
    return off
 
 
def make_plots(runs, curves, stem, mode):
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    out = []
    specs = [("offset_mV", "output offset (mV)", None), ("PM_deg", "phase margin (deg)", PM_MIN),
             ("T5M_dB", "loop gain at 5 MHz (dB)", T5M_MIN), ("fu_MHz", "crossover fu (MHz)", None)]
    fig, axs = plt.subplots(2, 2, figsize=(10, 7))
    for ax, (k, label, lim) in zip(axs.flat, specs):
        v = np.array([r[k] for r in runs if np.isfinite(r[k])])
        if len(v):
            ax.hist(v, bins=max(8, min(30, len(v) // 5)), color="tab:blue", alpha=0.8)
            mu, sd = v.mean(), v.std()
            ax.axvline(mu, color="k", lw=1); ax.axvline(mu - 3 * sd, color="k", ls=":"); ax.axvline(mu + 3 * sd, color="k", ls=":")
            if lim is not None:
                ax.axvline(lim, color="r", ls="--", label=f"limit {lim:g}"); ax.legend(fontsize=8)
            ax.set_title(f"{label}: mean {mu:.2f}, sigma {sd:.2f}", fontsize=9)
        ax.set_xlabel(label); ax.set_ylabel("runs"); ax.grid(alpha=0.3)
    fig.suptitle(f"Buffer Monte Carlo ({mode}), {len(runs)} runs (dotted: mean +/- 3 sigma)")
    fig.tight_layout(); h = out_path(f"{stem}_hist.png"); fig.savefig(h, dpi=150); plt.close(fig)
    out.append(("Monte Carlo histograms", h))
 
    if curves:
        fig, (a1, a2) = plt.subplots(2, 1, figsize=(9, 7), sharex=True)
        for f, d, p in curves.values():
            a1.semilogx(f, d, color="tab:blue", lw=0.5, alpha=0.25)
            a2.semilogx(f, p, color="tab:blue", lw=0.5, alpha=0.25)
        a1.axhline(0, color="k", lw=0.6); a1.axvline(5e6, color="k", lw=0.6, ls="--")
        a2.axhline(-180, color="k", lw=0.6); a2.axvline(5e6, color="k", lw=0.6, ls="--")
        a1.set_ylabel("|T| (dB)"); a2.set_ylabel("phase T (deg)"); a2.set_xlabel("frequency (Hz)")
        a1.set_title(f"Loop gain, all {len(curves)} Monte Carlo runs ({mode})")
        a1.grid(True, which="both", alpha=0.3); a2.grid(True, which="both", alpha=0.3)
        fig.tight_layout(); b = out_path(f"{stem}_bode.png"); fig.savefig(b, dpi=150); plt.close(fig)
        out.append(("Loop gain overlay, all runs", b))
    return out
 
 
def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("dir", nargs="?", help="Monte Carlo folder (default mc_buffer_<mode>)")
    ap.add_argument("--mode", choices=MODES, help="all, mm or glob (default: from the folder name, else all)")
    ap.add_argument("--csv", nargs="?", const="", help="write per-run CSV (default name mc_buffer_<mode>.csv)")
    ap.add_argument("--md", nargs="?", const="", help="write Markdown (default name mc_buffer_<mode>.md)")
    ap.add_argument("--plot", action="store_true", help="write histogram and Bode overlay PNGs")
    a = ap.parse_args()
 
    mode = a.mode or (mode_of(a.dir) if a.dir else "all")
    d = find_input(a.dir or f"mc_buffer_{mode}")
    if not os.path.isdir(d) and not a.dir:          # older runs were written as mc_op_amp_<mode>
        d = find_input(f"mc_op_amp_{mode}")
    stem = f"mc_buffer_{mode}"
 
    files = sorted((f for f in glob.glob(os.path.join(d, "mc_*")) if re.search(r"mc_\d+$", f)),
                   key=lambda f: int(re.search(r"(\d+)$", f)[1]))
    offsets = read_offsets(d)
    if not files and not offsets:
        sys.exit(f"no Monte Carlo results in {d}/")
 
    runs, curves = [], {}
    for f in files:
        i = int(re.search(r"(\d+)$", f)[1])
        fr, dd, p = load(f); curves[i] = (fr, dd, p)
        runs.append(dict(run=i, offset_mV=offsets.get(i, float("nan")), **metrics(fr, dd, p)))
 
    keys = [("offset_mV", "Output offset (mV)"), ("fu_MHz", "fu (MHz)"), ("PM_deg", "PM (deg)"),
            ("T5M_dB", "T at 5 MHz (dB)"), ("GM_dB", "Gain margin (dB)"), ("A0_dB", "DC loop gain (dB)")]
    hdr = ["Spec", "Mean", "Sigma", "Min", "Max", "Mean - 3 sigma", "Mean + 3 sigma"]
    table = []
    for k, label in keys:
        v = np.array([r[k] for r in runs if np.isfinite(r[k])])
        if not len(v):
            if k == "GM_dB":
                table.append([label, "none"] + [""] * 5)   # phase never reaches -180 deg in the sweep
            continue
        mu, sd = v.mean(), v.std(ddof=1) if len(v) > 1 else 0.0
        table.append([label] + [f"{x:.2f}" for x in (mu, sd, v.min(), v.max(), mu - 3 * sd, mu + 3 * sd)])
 
    w = [max(len(h), *(len(t[i]) for t in table)) for i, h in enumerate(hdr)]
    print("  ".join(h.rjust(w[i]) for i, h in enumerate(hdr)))
    for t in table:
        print("  ".join(c.rjust(w[i]) for i, c in enumerate(t)))
 
    off = np.array([r["offset_mV"] for r in runs if np.isfinite(r["offset_mV"])])
    pm = np.array([r["PM_deg"] for r in runs if np.isfinite(r["PM_deg"])])
    t5 = np.array([r["T5M_dB"] for r in runs if np.isfinite(r["T5M_dB"])])
    lines = [f"{len(runs)} runs from {d}/ (mode {mode}). Checks:"]
    if len(off) > 1:
        o3 = abs(off.mean()) + 3 * off.std(ddof=1)
        lines.append(f"  |offset| at 3 sigma = {o3:.2f} mV (limit {OFFSET_3S_MAX:.0f} mV): {'pass' if o3 <= OFFSET_3S_MAX else 'FAIL'}")
    if len(pm):
        lines.append(f"  min PM = {pm.min():.1f} deg (limit {PM_MIN:.0f}): {'pass' if pm.min() >= PM_MIN else 'FAIL'}")
    if len(t5):
        lines.append(f"  min T(5MHz) = {t5.min():.1f} dB (limit {T5M_MIN:.0f}): {'pass' if t5.min() >= T5M_MIN else 'FAIL'}")
    if len(off) > 1 and np.allclose(off, off[0]):
        lines.append("  WARNING: every run has the same offset; the random seed is probably not taking effect")
    print("\n" + "\n".join(lines))
 
    if a.csv is not None:
        cp = out_path(a.csv or f"{stem}.csv")
        with open(cp, "w", newline="") as fh:
            cw = csv.writer(fh); cols = ["run", "offset_mV", "fu_MHz", "PM_deg", "T5M_dB", "GM_dB", "A0_dB"]
            cw.writerow(cols); cw.writerows([[r[c] for c in cols] for r in runs])
        print(f"wrote {cp}")
    pngs = make_plots(runs, curves, stem, mode) if (a.plot or a.md is not None) else []
    for _, p in pngs:
        print(f"wrote {p}")
    if a.md is not None:
        mp = out_path(a.md or f"{stem}.md")
        md_dir = os.path.dirname(os.path.abspath(mp))
        with open(mp, "w") as fh:
            fh.write(f"# Buffer Monte Carlo ({mode})\n\n## Results\n\n{len(runs)} runs, mode {mode}.\n\n")
            fh.write("| " + " | ".join(hdr) + " |\n|" + "---|" * len(hdr) + "\n")
            for t in table:
                fh.write("| " + " | ".join(t) + " |\n")
            fh.write("\n" + "\n".join(f"- {l.strip()}" for l in lines[1:]) + "\n")
            for title, p in pngs:
                fh.write(f"\n### {title}\n\n![{title}]({os.path.relpath(os.path.abspath(p), md_dir)})\n")
        print(f"wrote {mp}")
 
 
if __name__ == "__main__":
    main()
 
