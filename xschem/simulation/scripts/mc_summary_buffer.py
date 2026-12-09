#!/usr/bin/env python3
"""Summarise the buffer Monte Carlo runs (from mc_buffer.sh) against the buffer requirements.

Usage:
  python3 mc_summary_buffer.py                          # reads mc_buffer_all/
  python3 mc_summary_buffer.py --mode mm --md --csv
  python3 mc_summary_buffer.py mc_buffer_glob --md

For every requirement: mean, sigma, min, max, the mean -/+ 3 sigma value on the failing side,
whether that 3-sigma value meets the limit, and the yield (share of runs that pass).
Output, in xschem/simulation/results/ and named after the mode:
  mc_buffer_<mode>.md, mc_buffer_<mode>.csv, mc_buffer_<mode>_hist.png and the overlay PNGs
--md / --csv take an optional file name; --md also makes and embeds the PNGs.
"""
import argparse, csv, os, re, sys
import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from simpaths import find_input, mode_of, out_path, MODES
from buffer_results import REQS, NOTES, run_metrics, passes, limit_of, limit_text, tags_in, overlay_plots, md_table, fmt

VDD = 3.3
STAT_NOTE = ("## Statistical Variation Modelling\n\n"
             "All runs are at tt, 27 °C, VDD = 3.3 V with the pad load. The GF180MCU-D PDK has no local "
             "(mismatch) statistical model for the ppolyf_u_1k resistors, so mismatch is applied to the "
             "MOSFETs only; global variation (modes glob and all) applies to all models, resistors included.\n\n")


def three_sigma(v, sense):
    mu, sd = v.mean(), v.std(ddof=1) if len(v) > 1 else 0.0
    if sense == "min":
        return mu - 3 * sd
    if sense == "max":
        return mu + 3 * sd
    if sense == "absmax":
        return abs(mu) + 3 * sd
    return np.nan


def make_hist(runs, stem, mode):
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    keys = [r for r in REQS if r[5]] + [r for r in REQS if r[0] in ("offset_mV", "SR_rise", "SR_fall", "P_mW")]
    nc = 4
    nr = int(np.ceil(len(keys) / nc))
    fig, axs = plt.subplots(nr, nc, figsize=(15, 3 * nr))
    for ax, (k, label, unit, _, sense, hard) in zip(axs.flat, keys):
        v = np.array([r[k] for r in runs if np.isfinite(r[k])])
        if len(v):
            ax.hist(v, bins=max(8, min(30, len(v) // 5)), color="tab:blue", alpha=0.8)
            mu, sd = v.mean(), v.std()
            for x, ls in ((mu, "-"), (mu - 3 * sd, ":"), (mu + 3 * sd, ":")):
                ax.axvline(x, color="k", lw=1, ls=ls)
            lim = limit_of(k, VDD)
            if lim is not None and sense is not None:
                for L in ((lim, -lim) if sense == "absmax" else (lim,)):
                    ax.axvline(L, color="r", ls="--", lw=1)
            ax.set_title(f"{label}\nmean {mu:.3g}, σ {sd:.3g}", fontsize=8)
        ax.set_xlabel(unit, fontsize=8); ax.tick_params(labelsize=7); ax.grid(alpha=0.3)
        ax.ticklabel_format(axis="x", useOffset=False)
    for ax in list(axs.flat)[len(keys):]:
        ax.axis("off")
    fig.suptitle(f"Buffer Monte Carlo ({mode}), {len(runs)} runs (black dotted: mean ± 3σ, red dashed: limit)")
    fig.tight_layout(); p = out_path(f"{stem}_hist.png"); fig.savefig(p, dpi=150); plt.close(fig)
    return ("Histograms", p)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("dir", nargs="?", help="Monte Carlo folder (default mc_buffer_<mode>)")
    ap.add_argument("--mode", choices=MODES, help="all, mm or glob (default: from the folder name, else all)")
    ap.add_argument("--csv", nargs="?", const="", help="write per-run CSV (default mc_buffer_<mode>.csv)")
    ap.add_argument("--md", nargs="?", const="", help="write Markdown (default mc_buffer_<mode>.md); implies plots")
    ap.add_argument("--plot", action="store_true", help="write histogram and overlay PNGs")
    a = ap.parse_args()

    mode = a.mode or (mode_of(a.dir) if a.dir else "all")
    d = find_input(a.dir or f"mc_buffer_{mode}")
    stem = f"mc_buffer_{mode}"
    tags = sorted(tags_in(d, r"mc_\d+"), key=lambda t: int(t[3:]))
    if not tags:
        sys.exit(f"no Monte Carlo logs (mc_<i>.log) in {d}/")

    runs = []
    for t in tags:
        m = run_metrics(d, t, VDD)
        m["run"] = int(t[3:])
        m["fails"] = [k for k, *_, hard in REQS if hard and passes(k, m[k], VDD) is False]
        runs.append(m)
    bad = [r["run"] for r in runs if not r["ok"]]
    good = [r for r in runs if r["ok"]]
    print(f"{len(runs)} runs from {d}/ (mode {mode})" + (f", {len(bad)} without measurements (runs {bad[:8]})" if bad else ""))

    hdr = ["Requirement", "Limit", "Mean", "Sigma", "Min", "Max", "3σ value", "3σ meets limit", "Yield (%)"]
    rows, all3 = [], True
    for k, label, unit, _, sense, hard in REQS:
        v = np.array([r[k] for r in good if np.isfinite(r[k])])
        name = label + ("" if hard else " (soft)")
        if not len(v):
            rows.append([name, limit_text(k, VDD) + f" {unit}"] + ["—"] * 7)
            continue
        mu, sd = v.mean(), v.std(ddof=1) if len(v) > 1 else 0.0
        t3 = three_sigma(v, sense)
        ok3 = passes(k, t3 if sense != "absmax" else t3, VDD) if sense else None
        if hard and ok3 is False:
            all3 = False
        res = [passes(k, r[k], VDD) for r in good]
        yld = 100 * sum(1 for p in res if p) / len(good) if sense and limit_of(k, VDD) is not None else None
        rows.append([name, limit_text(k, VDD) + f" {unit}", fmt(mu), fmt(sd), fmt(v.min()), fmt(v.max()),
                     fmt(t3) if sense else "—", {True: "yes", False: "NO", None: "—"}[ok3], fmt(yld, 1) if yld is not None else "—"])

    w = [max(len(h), *(len(x[i]) for x in rows)) for i, h in enumerate(hdr)]
    print("  ".join(h.ljust(w[i]) for i, h in enumerate(hdr)))
    for x in rows:
        print("  ".join(c.ljust(w[i]) for i, c in enumerate(x)))
    nfail = sum(1 for r in good if r["fails"])
    verdict = (f"{len(good) - nfail}/{len(good)} runs meet every hard requirement; "
               + ("every hard requirement holds at 3σ" if all3 else "at least one hard requirement is NOT met at 3σ"))
    print("\n" + verdict)
    offs = np.array([r["offset_mV"] for r in good if np.isfinite(r["offset_mV"])])
    if len(offs) > 1 and np.allclose(offs, offs[0]):
        print("WARNING: every run has the same offset; the random variation is probably not active")

    keys = [k for k, *_ in REQS]
    if a.csv is not None:
        cp = out_path(a.csv or f"{stem}.csv")
        with open(cp, "w", newline="") as fh:
            cw = csv.writer(fh)
            cw.writerow(["run"] + keys + ["hard_fails"])
            for r in runs:
                cw.writerow([r["run"]] + [r[k] for k in keys] + [" ".join(r["fails"])])
        print(f"wrote {cp}")

    pngs = []
    if a.plot or a.md is not None:
        pngs.append(make_hist(good, stem, mode))
        pngs += overlay_plots(d, [f"mc_{r['run']}" for r in good], stem, f"Buffer Monte Carlo ({mode})", out_path,
                              highlight=[f"mc_{r['run']}" for r in good if r["fails"]])
        for _, p in pngs:
            print(f"wrote {p}")

    if a.md is not None:
        mp = out_path(a.md or f"{stem}.md")
        md_dir = os.path.dirname(os.path.abspath(mp))
        with open(mp, "w") as fh:
            fh.write(f"# Buffer Monte Carlo ({mode})\n\n")
            fh.write(STAT_NOTE)
            fh.write(f"## Results\n\n{len(good)} runs, mode {mode}. **{verdict}.**\n\n")
            fh.write(md_table(hdr, rows))
            fh.write("\n“3σ value” is mean − 3σ for minimum limits, mean + 3σ for maximum limits and |mean| + 3σ for "
                     "the offset.\n\nNotes on the limits:\n\n" + "".join(f"- {k}: {v}\n" for k, v in NOTES.items()))
            if nfail:
                fh.write("\nRuns that miss a hard requirement (red in the overlays): "
                         + ", ".join(str(r["run"]) for r in good if r["fails"]) + "\n")
            if bad:
                fh.write(f"\nRuns with no measurements (simulation failed): {', '.join(map(str, bad))}\n")
            for title, p in pngs:
                fh.write(f"\n### {title}\n\n![{title}]({os.path.relpath(os.path.abspath(p), md_dir)})\n")
        print(f"wrote {mp}")


if __name__ == "__main__":
    main()
