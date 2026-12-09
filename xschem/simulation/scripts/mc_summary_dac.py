#!/usr/bin/env python3
"""Summarise Monte Carlo DNL/INL from the DAC Monte Carlo runs.

Usage (from any directory):
  python3 mc_summary_dac.py                            # reads mc_dac_all/mc_*
  python3 mc_summary_dac.py --mode mm --plot --md --csv
  python3 mc_summary_dac.py mc_dac_glob --vdd 3.3 --dnl-spec 0.5 --inl-spec 1.0 --plot --md

The input is a folder (or a glob such as 'mc_dac_mm/mc_*'), looked up in the current
directory, then in scripts/, simulation/ and results/. The mode (all, mm, glob) comes
from --mode or from the folder name's suffix.

Output, all in xschem/simulation/results/ and named after the mode:
  mc_dac_<mode>.md, mc_dac_<mode>.csv, mc_dac_<mode>_dnl_inl.png, mc_dac_<mode>_hist.png
--md / --csv take an optional file name to override this. --md also makes the PNGs and embeds them.

Reuses load() and linearity() from dnl_inl.py in this folder,
so every run is analysed exactly like a single-file run.
"""
import argparse, csv, glob, os, re, sys
import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from simpaths import find_input, mode_of, out_path, MODES
from dnl_inl import load, linearity

METRICS = [("dnl_max", "max abs DNL", "dnl"), ("inl_bf_max", "max abs INL best-fit", "inl"),
           ("inl_ep_max", "max abs INL endpoint", "inl")]

STAT_NOTE = ("## Statistical Variation Modelling\n\n"
             "Note that the GF180MCU-D PDK does not support local statistical variation for the "
             "ppolyf_u_1k models, so this only takes into account local statistical variation for the "
             "MOSFETs, and global statistical variation for all models.\n\n")


def make_plots(runs, spec, stem, mode):
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    n, out = len(runs), []
    fig, (ax1, ax2) = plt.subplots(2, 1, sharex=True, figsize=(9, 6))
    for _, r in runs:
        ax1.plot(np.arange(1, 256), r["dnl"], lw=0.5, alpha=0.25)
        ax2.plot(np.arange(256), r["inl_bf"], lw=0.5, alpha=0.25)
    ax1.set_ylabel("DNL (LSB)"); ax2.set_ylabel("INL best-fit (LSB)"); ax2.set_xlabel("code")
    ax1.set_title(f"DAC Monte Carlo ({mode}), {n} runs")
    for ax in (ax1, ax2):
        ax.grid(alpha=0.3)
        for k in range(32, 256, 32):
            ax.axvline(k, color="grey", lw=0.4, ls=":")
    fig.tight_layout(); p = out_path(f"{stem}_dnl_inl.png"); fig.savefig(p, dpi=150); plt.close(fig)
    out.append(("DNL and INL, all runs", p))

    fig, axs = plt.subplots(1, 2, figsize=(9, 3.2))
    for ax, (key, label, kind) in zip(axs, METRICS[:2]):
        ax.hist([r[key] for _, r in runs], bins=25)
        ax.axvline(spec[kind], color="red", ls="--", lw=1)
        ax.set_xlabel(f"{label} (LSB)"); ax.set_ylabel("runs")
    fig.suptitle(f"DAC Monte Carlo ({mode})", fontsize=10)
    fig.tight_layout(); p = out_path(f"{stem}_hist.png"); fig.savefig(p, dpi=150); plt.close(fig)
    out.append(("Histograms of max DNL and INL", p))
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("pattern", nargs="?", help="folder or glob (default mc_dac_<mode>/mc_*)")
    ap.add_argument("--mode", choices=MODES, help="all, mm or glob (default: from the folder name, else all)")
    ap.add_argument("--vdd", "--vref", dest="vdd", type=float, default=3.3)
    ap.add_argument("--dnl-spec", type=float, default=0.5)
    ap.add_argument("--inl-spec", type=float, default=1.0)
    ap.add_argument("--csv", nargs="?", const="", help="write one row per run (default name mc_dac_<mode>.csv)")
    ap.add_argument("--md", nargs="?", const="", help="write Markdown (default name mc_dac_<mode>.md)")
    ap.add_argument("--plot", action="store_true", help="write DNL/INL overlay and histogram PNGs")
    a = ap.parse_args()

    mode = a.mode or (mode_of(a.pattern) if a.pattern else "all")
    pat = a.pattern or f"mc_dac_{mode}"
    if not glob.has_magic(pat):                    # a folder name: look for it, then add /mc_*
        pat = os.path.join(find_input(pat), "mc_*")
    else:
        head, tail = os.path.split(pat)
        pat = os.path.join(find_input(head), tail) if head else pat
    stem = f"mc_dac_{mode}"

    files = sorted((f for f in glob.glob(pat) if re.search(r"mc_\d+$", f)),
                   key=lambda f: int(re.search(r"(\d+)$", f).group(1)))
    runs, skipped = [], []
    for f in files:
        try:
            runs.append((f, linearity(load(f), a.vdd)))
        except (SystemExit, Exception) as e:      # failed or truncated run
            skipped.append(f"{f}: {e}")
    if not runs:
        sys.exit(f"no usable runs match {pat}")
    n = len(runs)
    print(f"Monte Carlo ({mode}): {n} runs analysed from {pat}" + (f", {len(skipped)} skipped" if skipped else ""))
    for s in skipped[:5]:
        print("  skipped", s)

    spec = {"dnl": a.dnl_spec, "inl": a.inl_spec}
    rows = []
    for key, label, kind in METRICS:
        x = np.array([r[key] for _, r in runs])
        mu, sd = x.mean(), x.std(ddof=1) if n > 1 else 0.0
        rows.append([label, f"{mu:.3f}", f"{sd:.3f}", f"{mu + 3 * sd:.3f}", f"{x.max():.3f}",
                     f"{spec[kind]:.2f}", f"{100 * np.mean(x < spec[kind]):.1f}"])
    hdr = ["Metric (LSB)", "Mean", "Sigma", "Mean+3sigma", "Worst run", "Spec", "Yield (%)"]
    w = [max(len(h), *(len(r[i]) for r in rows)) for i, h in enumerate(hdr)]
    print("  ".join(h.rjust(w[i]) for i, h in enumerate(hdr)))
    for r in rows:
        print("  ".join(c.rjust(w[i]) for i, c in enumerate(r)))

    mono = 100 * np.mean([r["monotonic"] for _, r in runs])
    gain = np.array([r["gain_err_pct"] for _, r in runs])
    off = np.array([r["offset_lsb"] for _, r in runs])
    gsd = gain.std(ddof=1) if n > 1 else 0.0
    osd = off.std(ddof=1) if n > 1 else 0.0
    notes = [f"Monotonic in {mono:.1f} % of runs.",
             f"Gain error: mean {gain.mean():.3f} %, sigma {gsd:.3f} %.",
             f"Offset: mean {off.mean():.3f} LSB, sigma {osd:.3f} LSB.",
             "Output at code 0 / 255: mean {:.3f} V / {:.3f} V (output {} with code).".format(
                 np.mean([r["v_code0"] for _, r in runs]), np.mean([r["v_code255"] for _, r in runs]),
                 runs[0][1]["direction"])]
    print("\n" + "\n".join(notes))

    dnl = np.array([r["dnl"] for _, r in runs])            # runs x 255
    if n > 1:
        bsig = [dnl[:, k].std(ddof=1) for k in range(31, 255, 32)]
        other = np.delete(dnl, list(range(31, 255, 32)), axis=1).std(axis=0, ddof=1).mean()
        notes.append("DNL sigma at segment boundaries 31->32 ... 223->224 (LSB): " + " ".join(f"{s:.3f}" for s in bsig) + ".")
        notes.append(f"Mean DNL sigma at all other steps: {other:.3f} LSB.")
        print("\n".join(notes[-2:]))
        if dnl.std(axis=0).max() < 1e-6:
            notes.append("WARNING: every run gave the same DNL. The random variation is not active "
                         "(check the seed option and the statistical .lib sections in the Monte Carlo testbench).")
            print("\n" + notes[-1])

    worst = max(runs, key=lambda fr: fr[1]["dnl_max"])
    notes.append(f"Worst-DNL run: {os.path.basename(worst[0])} ({worst[1]['dnl_max']:.3f} LSB at step "
                 f"{worst[1]['dnl_worst_code']}->{worst[1]['dnl_worst_code'] + 1}).")
    print(notes[-1])

    if a.csv is not None:
        cp = out_path(a.csv or f"{stem}.csv")
        with open(cp, "w", newline="") as fh:
            cw = csv.writer(fh)
            cw.writerow(["file", "max_abs_DNL", "DNL_step", "max_abs_INL_bf", "max_abs_INL_ep",
                         "offset_LSB", "gain_err_pct", "monotonic"])
            for f, r in runs:
                cw.writerow([f, f"{r['dnl_max']:.4f}", r["dnl_worst_code"], f"{r['inl_bf_max']:.4f}",
                             f"{r['inl_ep_max']:.4f}", f"{r['offset_lsb']:.4f}",
                             f"{r['gain_err_pct']:.4f}", r["monotonic"]])
        print(f"wrote {cp}")
    pngs = make_plots(runs, spec, stem, mode) if (a.plot or a.md is not None) else []
    for _, p in pngs:
        print(f"wrote {p}")
    if a.md is not None:
        mp = out_path(a.md or f"{stem}.md")
        md_dir = os.path.dirname(os.path.abspath(mp))
        with open(mp, "w") as fh:
            fh.write(f"# DAC Monte Carlo ({mode})\n\n")
            fh.write(STAT_NOTE)
            fh.write(f"## Results\n\nN = {n} runs, mode {mode}, VDD = {a.vdd} V, DAC + switches + buffer, measured at the "
                     "pad side of the 500 Ω pad model. LSB is the endpoint LSB of each run; gain error and offset "
                     "are relative to an ideal output LSB of (2/3)·VDD/256 and to VDD/2 at mid-scale.\n\n")
            fh.write("| " + " | ".join(hdr) + " |\n|" + "---|" * len(hdr) + "\n")
            for r in rows:
                fh.write("| " + " | ".join(r) + " |\n")
            fh.write("\n" + "\n".join(f"- {t}" for t in notes) + "\n")
            for title, p in pngs:
                fh.write(f"\n### {title}\n\n![{title}]({os.path.relpath(os.path.abspath(p), md_dir)})\n")
        print(f"wrote {mp}")


if __name__ == "__main__":
    main()
