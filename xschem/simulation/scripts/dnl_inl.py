#!/usr/bin/env python3
"""DNL/INL of the 8-bit segmented DAC (with switches and buffer) from ngspice wrdata files.

Usage
  python3 dnl_inl.py ../corners_dac/tt_T27_V3.3 --plot   # one sweep, with plots
  python3 dnl_inl.py '../corners_dac/*_V*'               # table of several sweeps
  python3 dnl_inl.py tb_dac_tran.txt --tran 20e-9                  # sample a transient ramp

Input: wrdata output with `set wr_singlescale` and `set wr_vecnames`: a header line, then
columns  code  v(out)  (DC sweep, 256 rows) or  time  v(out)  (transient staircase from dac_deck.sh,
sampled automatically at 90 % of each DAC_DWELL, default 20 ns). The output may rise or fall with code (the buffer inverts and the
switches' inverters make the inputs active-low); linearity() works out the direction itself.
"""
import argparse, glob, os, sys
import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from simpaths import out_path

NBITS = 8
NCODES = 2 ** NBITS
BUF_GAIN = 2 / 3          # |closed-loop gain| of the buffer: ideal output LSB = BUF_GAIN * VDD / 256


def load(path, tran_dwell=None):
    with open(path) as f:
        first = f.readline()
    skip = 0 if first.split()[0].replace('.', '', 1).replace('-', '', 1).replace('e', '', 1).isdigit() else 1
    data = np.loadtxt(path, skiprows=skip, ndmin=2)
    x, v = data[:, 0], data[:, -1]
    if not tran_dwell and len(v) != NCODES and x[0] == 0 and np.all(np.diff(x) > 0):
        tran_dwell = float(os.environ.get("DAC_DWELL", 20e-9))   # transient staircase from dac_deck.sh
    if tran_dwell:  # sample the settled value at 90 % of each dwell
        t = (np.arange(NCODES) + 0.9) * tran_dwell
        return np.interp(t, x, v)
    if len(v) != NCODES:
        raise ValueError(f"{path}: expected {NCODES} points, got {len(v)}")
    return v


def linearity(v, vdd=3.3, gain=BUF_GAIN):
    """DNL/INL in LSB for a sweep of all 256 codes, whichever way the output runs.

    lsb_mV, v_code0, v_code255 are in the output's own units; offset_lsb is the mid-scale output
    (mean of codes 127 and 128) minus VDD/2, in ideal output LSB; gain_err_pct compares the
    endpoint LSB with the ideal gain * VDD / 256."""
    v = np.asarray(v, float)
    s = 1.0 if v[-1] >= v[0] else -1.0
    u = s * v                                              # rising version of the transfer curve
    codes = np.arange(NCODES)
    lsb_ep = (u[-1] - u[0]) / (NCODES - 1)                 # endpoint LSB
    dnl = np.diff(u) / lsb_ep - 1                          # 255 values, code k -> k+1
    inl_ep = (u - (u[0] + codes * lsb_ep)) / lsb_ep        # endpoint INL
    slope, icpt = np.polyfit(codes, u, 1)                  # best-fit line
    inl_bf = (u - (icpt + slope * codes)) / slope
    lsb_ideal = gain * vdd / NCODES
    return dict(
        dnl=dnl, inl_ep=inl_ep, inl_bf=inl_bf, v=v,
        direction="rising" if s > 0 else "falling",
        lsb_mV=lsb_ep * 1e3,
        v_code0=float(v[0]), v_code255=float(v[-1]),
        offset_lsb=(0.5 * (v[127] + v[128]) - vdd / 2) / lsb_ideal,
        gain_err_pct=(lsb_ep / lsb_ideal - 1) * 100,
        dnl_max=np.max(np.abs(dnl)), dnl_worst_code=int(np.argmax(np.abs(dnl))),
        inl_ep_max=np.max(np.abs(inl_ep)), inl_bf_max=np.max(np.abs(inl_bf)),
        monotonic=bool(np.all(np.diff(u) > 0)),
    )


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("files", nargs="+")
    ap.add_argument("--vdd", "--vref", dest="vdd", type=float, default=3.3)
    ap.add_argument("--tran", type=float, metavar="DWELL", help="input is a transient ramp with this dwell (s)")
    ap.add_argument("--plot", action="store_true", help="write results/dnl_inl.png")
    a = ap.parse_args()

    files = sorted(f for p in a.files for f in (glob.glob(p) or [p]))
    res = {f: linearity(load(f, a.tran), a.vdd) for f in files}
    print(f"{'file':28s} {'LSB mV':>7s} {'off LSB':>8s} {'gain %':>7s} {'|DNL|':>6s} {'@code':>5s} "
          f"{'|INL|ep':>7s} {'|INL|bf':>7s} mono  dir")
    for f, r in res.items():
        print(f"{f[-28:]:28s} {r['lsb_mV']:7.3f} {r['offset_lsb']:8.3f} {r['gain_err_pct']:7.3f} "
              f"{r['dnl_max']:6.3f} {r['dnl_worst_code']:5d} {r['inl_ep_max']:7.3f} {r['inl_bf_max']:7.3f} "
              f"{'yes ' if r['monotonic'] else 'NO  '} {r['direction']}")

    if a.plot:
        import matplotlib
        matplotlib.use("Agg")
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
        fig.tight_layout(); p = out_path("dnl_inl.png"); fig.savefig(p, dpi=150)
        print(f"\nsaved {p}")


if __name__ == "__main__":
    main()
