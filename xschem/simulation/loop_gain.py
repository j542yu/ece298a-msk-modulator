#!/usr/bin/env python3
"""Loop-gain helpers for the op-amp scripts (the op-amp counterpart of dnl_inl.py).

load(path)     -> (freq_Hz, Tdb, Tph_deg) from an ngspice wrdata file written with
                  wr_singlescale + wr_vecnames and vectors "tdb tph".
metrics(f,d,p) -> dict with fu_MHz, PM_deg, T5M_dB, GM_dB, A0_dB.

Run directly on one file to print its numbers:
  python3 loop_gain.py corners/op_amp_tt_T27_V3.3
"""
import sys
import numpy as np

F_SIG = 5e6          # IF frequency where loop gain is reported


def load(path):
    """Read freq, Tdb, Tph. Takes column 0 as frequency and the last two columns as
    Tdb and Tph, so it also works if ngspice wrote the frequency as real + imag."""
    data = np.loadtxt(path, skiprows=1, ndmin=2)
    f = np.abs(data[:, 0])
    tdb, tph = data[:, -2], data[:, -1]
    keep = f > 0
    return f[keep], tdb[keep], tph[keep]


def _cross(x, y, level, logx=True):
    """x where y first crosses `level` going down (linear interpolation in log x)."""
    s = y - level
    idx = np.where((s[:-1] > 0) & (s[1:] <= 0))[0]
    if not len(idx):
        return None
    i = idx[0]
    xa, xb = (np.log10(x[i]), np.log10(x[i + 1])) if logx else (x[i], x[i + 1])
    xc = xa + (xb - xa) * s[i] / (s[i] - s[i + 1])
    return 10 ** xc if logx else xc


def _at(x, y, x0):
    return float(np.interp(np.log10(x0), np.log10(x), y))


def metrics(f, tdb, tph):
    fu = _cross(f, tdb, 0.0)
    pm = 180.0 + _at(f, tph, fu) if fu else float("nan")
    f180 = _cross(f, tph, -180.0)
    gm = -_at(f, tdb, f180) if f180 else float("inf")   # inf: phase never reaches -180 in the sweep
    return dict(fu_MHz=fu / 1e6 if fu else float("nan"),
                PM_deg=pm,
                T5M_dB=_at(f, tdb, F_SIG),
                GM_dB=gm,
                A0_dB=float(tdb[0]))


if __name__ == "__main__":
    for p in sys.argv[1:]:
        m = metrics(*load(p))
        print(p, "  ".join(f"{k}={v:.2f}" for k, v in m.items()))
