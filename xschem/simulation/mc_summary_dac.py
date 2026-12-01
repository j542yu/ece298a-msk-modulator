#!/usr/bin/env python3
"""Summarise Monte Carlo DNL/INL from run_mc.sh output.

Usage (from xschem/simulation):
  python3 mc_summary_dac.py                          # reads mc_dac_all/mc_*
  python3 mc_summary_dac.py 'mc_dac_all/mc_*' --vref 3.3 --dnl-spec 0.5 --inl-spec 1.0 \
          --csv mc_dac_runs.csv --md mc_summary_dac.md --plot

Reuses load() and linearity() from dnl_inl.py (or dac_linearity.py) in the
same directory, so every run is analysed exactly like a single-file run.
"""
import argparse, csv, glob, os, re, sys
import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
try:
    from dnl_inl import load, linearity
except ImportError:
    from dac_linearity import load, linearity

METRICS = [("dnl_max", "max abs DNL", "dnl"), ("inl_bf_max", "max abs INL best-fit", "inl"),
           ("inl_ep_max", "max abs INL endpoint", "inl")]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("pattern", nargs="?", default="mc_dac_all/mc_*")
    ap.add_argument("--vref", type=float, default=3.3)
    ap.add_argument("--dnl-spec", type=float, default=0.5)
    ap.add_argument("--inl-spec", type=float, default=1.0)
    ap.add_argument("--csv", help="write one row per run")
    ap.add_argument("--md", help="write the summary table as Markdown")
    ap.add_argument("--plot", action="store_true", help="save mc_dac_dnl_inl.png and mc_dac_hist.png")
    a = ap.parse_args()

    files = sorted((f for f in glob.glob(a.pattern) if re.search(r"mc_\d+$", f)),
                   key=lambda f: int(re.search(r"(\d+)$", f).group(1)))
    runs, skipped = [], []
    for f in files:
        try:
            runs.append((f, linearity(load(f), a.vref)))
        except (SystemExit, Exception) as e:      # failed or truncated run
            skipped.append(f"{f}: {e}")
    if not runs:
        sys.exit(f"no usable runs match {a.pattern}")
    n = len(runs)
    print(f"Monte Carlo: {n} runs analysed" + (f", {len(skipped)} skipped" if skipped else ""))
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
    print(f"\nmonotonic in {mono:.1f} % of runs")
    print(f"gain error: mean {gain.mean():.3f} %, sigma {gain.std(ddof=1) if n > 1 else 0:.3f} %")
    print(f"offset:     mean {off.mean():.3f} LSB, sigma {off.std(ddof=1) if n > 1 else 0:.3f} LSB")

    dnl = np.array([r["dnl"] for _, r in runs])            # runs x 255
    if n > 1:
        bsig = [dnl[:, k].std(ddof=1) for k in range(31, 255, 32)]
        print("DNL sigma at segment boundaries 31->32 ... 223->224 (LSB):",
              " ".join(f"{s:.3f}" for s in bsig))
        other = np.delete(dnl, list(range(31, 255, 32)), axis=1).std(axis=0, ddof=1).mean()
        print(f"mean DNL sigma at all other steps: {other:.3f} LSB")
        if dnl.std(axis=0).max() < 1e-6:
            print("\nWARNING: every run gave the same DNL. The random variation is not active "
                  "(check the seed option and the statistical .lib sections in mc/tb_mc_1.spice).")

    worst = max(runs, key=lambda fr: fr[1]["dnl_max"])
    print(f"worst-DNL run: {worst[0]} ({worst[1]['dnl_max']:.3f} LSB at step "
          f"{worst[1]['dnl_worst_code']}->{worst[1]['dnl_worst_code'] + 1})")

    if a.csv:
        with open(a.csv, "w", newline="") as fh:
            cw = csv.writer(fh)
            cw.writerow(["file", "max_abs_DNL", "DNL_step", "max_abs_INL_bf", "max_abs_INL_ep",
                         "offset_LSB", "gain_err_pct", "monotonic"])
            for f, r in runs:
                cw.writerow([f, f"{r['dnl_max']:.4f}", r["dnl_worst_code"], f"{r['inl_bf_max']:.4f}",
                             f"{r['inl_ep_max']:.4f}", f"{r['offset_lsb']:.4f}",
                             f"{r['gain_err_pct']:.4f}", r["monotonic"]])
        print(f"wrote {a.csv}")
    if a.md:
        with open(a.md, "w") as fh:
            fh.write(f"Monte Carlo, N = {n} runs, Vref = {a.vref} V\n\n")
            fh.write("| " + " | ".join(hdr) + " |\n|" + "---|" * len(hdr) + "\n")
            for r in rows:
                fh.write("| " + " | ".join(r) + " |\n")
            fh.write(f"\nMonotonic in {mono:.1f} % of runs.\n")
        print(f"wrote {a.md}")
    if a.plot:
        import matplotlib
        matplotlib.use("Agg")
        import matplotlib.pyplot as plt
        fig, (ax1, ax2) = plt.subplots(2, 1, sharex=True, figsize=(9, 6))
        for _, r in runs:
            ax1.plot(np.arange(1, 256), r["dnl"], lw=0.5, alpha=0.25)
            ax2.plot(np.arange(256), r["inl_bf"], lw=0.5, alpha=0.25)
        ax1.set_ylabel("DNL (LSB)"); ax2.set_ylabel("INL best-fit (LSB)"); ax2.set_xlabel("code")
        ax1.set_title(f"Monte Carlo, {n} runs")
        for ax in (ax1, ax2):
            ax.grid(alpha=0.3)
            for k in range(32, 256, 32):
                ax.axvline(k, color="grey", lw=0.4, ls=":")
        fig.tight_layout(); fig.savefig("mc_dac_dnl_inl.png", dpi=150)
        fig, axs = plt.subplots(1, 2, figsize=(9, 3.2))
        for ax, (key, label, kind) in zip(axs, METRICS[:2]):
            ax.hist([r[key] for _, r in runs], bins=25)
            ax.axvline(spec[kind], color="red", ls="--", lw=1)
            ax.set_xlabel(f"{label} (LSB)"); ax.set_ylabel("runs")
        fig.tight_layout(); fig.savefig("mc_dac_hist.png", dpi=150)
        print("saved mc_dac_dnl_inl.png, mc_dac_hist.png")


if __name__ == "__main__":
    main()
