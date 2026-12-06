#!/usr/bin/env python3
"""DNL/INL for the 8-bit segmented DAC from ngspice wrdata files.

Usage
  python3 dnl_inl.py corners/tt_T27_V3.3 --plot     # one sweep, with plots
  python3 dnl_inl.py 'corners/*_V*'                 # corner table
  python3 dnl_inl.py 'mc/mc_*' --mc --plot          # Monte Carlo statistics
  python3 dnl_inl.py tb_dac_tran.txt --tran 20e-9   # sample a transient ramp


Input: wrdata output with `set wr_singlescale` and `set wr_vecnames`, i.e. a header
line and columns  code  v(node1)  [v(node2)].
--col picks the output column (1 = node1, 2 = node2).
"""
import argparse, glob, sys
import numpy as np
 
NBITS = 8
NCODES = 2 ** NBITS
 
 
def load(path, col=1, tran_dwell=None):
    with open(path) as f:
        first = f.readline()
    skip = 0 if first.split()[0].replace('.', '', 1).replace('-', '', 1).replace('e', '', 1).isdigit() else 1
    data = np.loadtxt(path, skiprows=skip, ndmin=2)
    x, v = data[:, 0], data[:, col]
    if tran_dwell:  # sample the settled value at 90 % of each dwell
        t = (np.arange(NCODES) + 0.9) * tran_dwell
        return np.interp(t, x, v)
    if len(v) != NCODES:
        sys.exit(f"{path}: expected {NCODES} points, got {len(v)}")
    return v
 
 
def linearity(v, vref):
    codes = np.arange(NCODES)
    lsb_ep = (v[-1] - v[0]) / (NCODES - 1)               # endpoint LSB
    dnl = np.diff(v) / lsb_ep - 1                          # 255 values, code k -> k+1
    inl_ep = (v - (v[0] + codes * lsb_ep)) / lsb_ep        # endpoint INL
    slope, icpt = np.polyfit(codes, v, 1)                  # best-fit line
    inl_bf = (v - (icpt + slope * codes)) / slope
    lsb_ideal = vref / NCODES                              # assumes Vout = code/256 * Vref
    return dict(
        dnl=dnl, inl_ep=inl_ep, inl_bf=inl_bf,
        lsb_mV=lsb_ep * 1e3,
        offset_lsb=v[0] / lsb_ideal,
        gain_err_pct=(lsb_ep / lsb_ideal - 1) * 100,
        dnl_max=np.max(np.abs(dnl)), dnl_worst_code=int(np.argmax(np.abs(dnl))),
        inl_ep_max=np.max(np.abs(inl_ep)), inl_bf_max=np.max(np.abs(inl_bf)),
        monotonic=bool(np.all(np.diff(v) > 0)),
    )
 
 
def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("files", nargs="+")
    ap.add_argument("--col", type=int, default=1, help="1 = schematic, 2 = parax")
    ap.add_argument("--vref", type=float, default=3.3)
    ap.add_argument("--tran", type=float, metavar="DWELL", help="input is a transient ramp with this dwell (s)")
    ap.add_argument("--mc", action="store_true", help="print Monte Carlo statistics")
    ap.add_argument("--dnl-spec", type=float, default=0.5)
    ap.add_argument("--inl-spec", type=float, default=1.0)
    ap.add_argument("--plot", action="store_true")
    a = ap.parse_args()
 
    files = sorted(f for p in a.files for f in (glob.glob(p) or [p]))
    res = {f: linearity(load(f, a.col, a.tran), a.vref) for f in files}
 
    print(f"{'file':28s} {'LSB mV':>7s} {'off LSB':>8s} {'gain %':>7s} {'|DNL|':>6s} {'@code':>5s} "
          f"{'|INL|ep':>7s} {'|INL|bf':>7s} mono")
    for f, r in res.items():
        print(f"{f[-28:]:28s} {r['lsb_mV']:7.3f} {r['offset_lsb']:8.3f} {r['gain_err_pct']:7.3f} "
              f"{r['dnl_max']:6.3f} {r['dnl_worst_code']:5d} {r['inl_ep_max']:7.3f} {r['inl_bf_max']:7.3f} "
              f"{'yes' if r['monotonic'] else 'NO'}")

    # Debug
    v = load("tb_analog_top_parax.txt", col=1)
    print(np.round(v[28:45], 4)); print(np.where(np.abs(np.diff(v)) > 0.1)[0])
 
    if a.mc:
        n = len(res)
        print(f"\nMonte Carlo, {n} runs (LSB)")
        for key, spec in (("dnl_max", a.dnl_spec), ("inl_ep_max", a.inl_spec), ("inl_bf_max", a.inl_spec)):
            x = np.array([r[key] for r in res.values()])
            print(f"  max|{key[:-4]}|".ljust(14) + f" mean {x.mean():.3f}  sigma {x.std(ddof=1):.3f}  "
                  f"mean+3sigma {x.mean() + 3 * x.std(ddof=1):.3f}  worst {x.max():.3f}  "
                  f"yield(<{spec}) {np.mean(x < spec) * 100:.1f} %")
        mono = np.mean([r["monotonic"] for r in res.values()]) * 100
        print(f"  monotonic in {mono:.1f} % of runs")
        dnl_all = np.array([r["dnl"] for r in res.values()])
        print("  per-code DNL sigma at segment boundaries (31->32 ... 223->224):",
              " ".join(f"{dnl_all[:, k].std(ddof=1):.3f}" for k in range(31, 255, 32)))
 
    if a.plot:
        import matplotlib.pyplot as plt
        fig, (ax1, ax2) = plt.subplots(2, 1, sharex=True, figsize=(9, 6))
        for r in res.values():
            kw = dict(lw=0.6, alpha=0.3 if len(res) > 1 else 1)
            ax1.plot(np.arange(1, NCODES), r["dnl"], **kw)
            ax2.plot(np.arange(NCODES), r["inl_bf"], **kw)
        ax1.set_ylabel("DNL (LSB)"); ax2.set_ylabel("INL best-fit (LSB)"); ax2.set_xlabel("code")
        for ax in (ax1, ax2):
            ax.grid(alpha=0.3)
            for k in range(32, NCODES, 32):
                ax.axvline(k, color="grey", lw=0.4, ls=":")
<<<<<<< HEAD:xschem/simulation/dnl_inl.py
        fig.tight_layout(); fig.savefig("dac_linearity.png", dpi=150)
        print("\nsaved dac_linearity.png")
 
 
=======
        fig.tight_layout(); fig.savefig("../results/dac_linearity.png", dpi=150)
        print("\nsaved ../results/dac_linearity.png")


>>>>>>> op_amp:xschem/simulation/scripts/dnl_inl.py
if __name__ == "__main__":
    main()
