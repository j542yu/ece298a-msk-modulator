#!/usr/bin/env python3
"""MSK demodulator for ngspice transient output of the MSK modulator IC.
 
Reads an ngspice `wrdata` file, rebuilds the expected DAC code sequence from the
RTL golden model (same stimulus as the cocotb golden-model test), finds the
analog delay by cross-correlation, demodulates each bit, and reports BER, phase
margin, a sampling-offset sweep and EVM/SNR against the ideal codes.
 
Only numpy and matplotlib are needed.
 
Input file (ngspice): a .raw file (binary or ASCII, from `write out.raw ...` or
`ngspice -b -r out.raw`), or a wrdata text file:
    set wr_singlescale
    set wr_vecnames
    wrdata out.txt v(dac_ideal) veq output_valid
gives a header line, then  time  col1  col2 ... . Pick columns by name or by
index (0 = time) with --cols. Each column is analysed on its own.
 
Typical use:
    python3 msk_demod.py out.txt --cols veq v(dac_ideal) --plot
    python3 msk_demod.py out.raw --cols veq v(dac_ideal) --plot
    python3 msk_demod.py out.txt --cols 2 --valid-col output_valid --plot
 
Stimulus timeline (cycle 0 = first rising edge of the golden-model test):
    reset_cycles x (rst_n=0)  ->  idle_cycles x (enable=0)
    -> seed[0]: num_bits*m cycles enabled
    -> gap_cycles x (enable=0)  -> seed[1]: num_bits*m cycles enabled -> ...
Anything before cycle 0 in the sim (e.g. the 256-code ramp) is ignored: the
cross-correlation finds where cycle 0 lands. Use --t0-guess/--search or
--t0 to pin it if the record is ambiguous.
"""
from __future__ import annotations
 
import argparse
import importlib
import math
import sys
from dataclasses import dataclass, field
from pathlib import Path
 
import numpy as np
 
# ----------------------------------------------------------------------------
# Parameters
# ----------------------------------------------------------------------------
 
 
@dataclass
class DemodParams:
    n: int = 8                 # LUT/DAC bits
    k: int = 8                 # LUT address bits
    j: int = 8                 # extra accumulator bits
    m: int = 8                 # samples per symbol
    f_s: float = 50e6          # sample (clock) rate
    f_if: float = 5e6          # IF carrier
    num_bits: int = 1000       # bits per seed
    seeds: list = field(default_factory=lambda: [20061128, 20261123])
    reset_cycles: int = 2
    idle_cycles: int = 1
    gap_cycles: int = 5
    tail_cycles: int = 4       # disabled cycles appended so the last bit completes
 
    @property
    def Ts(self):
        return 1.0 / self.f_s
 
    @property
    def f0(self):
        return self.f_if - self.f_s / (4 * self.m)
 
    @property
    def f1(self):
        return self.f_if + self.f_s / (4 * self.m)
 
def make_model(p, model_dir):
    sys.path.insert(0, str(Path(model_dir).resolve()))
    gm = importlib.import_module("rtl_golden_model")
    mp = gm.ModulationParams(n=p.n, k=p.k, j=p.j, m=p.m, f_s=int(p.f_s), f_if=int(p.f_if))
    return gm.MSKGoldenModel(mp), f"rtl_golden_model from {model_dir}"
 
 
@dataclass
class Timeline:
    codes: np.ndarray       # out_reg after tick i (what the DAC sees during cycle i)
    step_bit: np.ndarray    # global bit index driving the phase step from code i to i+1 (-1 = none)
    bits: np.ndarray        # transmitted bits, all seeds concatenated
    seed_of_bit: np.ndarray
    bit_start: np.ndarray   # output-sample index where each bit's phase trajectory starts
    enabled: np.ndarray     # True where the phase is advancing (for EVM masks etc.)
 
 
def build_timeline(p, model_dir=None):
    model, desc = make_model(p, model_dir)
    seq = []  # (enable, sample, rst_n, global bit id or -1)
    seq += [(0, 0, 0, -1)] * p.reset_cycles
    seq += [(0, 0, 1, -1)] * p.idle_cycles
    bits, seed_of_bit = [], []
    for si, seed in enumerate(p.seeds):
        if si > 0:
            seq += [(0, 0, 1, -1)] * p.gap_cycles
        for b in generate_symbols(p.num_bits, seed):
            gid = len(bits)
            bits.append(int(b))
            seed_of_bit.append(seed)
            seq += [(1, int(b), 1, gid)] * p.m
    seq += [(0, 0, 1, -1)] * p.tail_cycles
 
    model.reset()
    N = len(seq)
    codes = np.zeros(N, dtype=int)
    step_bit = -np.ones(N, dtype=int)
    for i, (en, s, rst, _) in enumerate(seq):
        # tick i advances the phase with whatever was in the sync flops before
        # the edge: that is the input applied at tick i-2.
        if rst and model.enable_sync and i >= 2:
            step_bit[i] = seq[i - 2][3]
        model.tick(en, s, rst)
        codes[i] = model.get_output()
 
    bits = np.array(bits)
    bit_start = np.full(len(bits), -1)
    for i in range(N - 1, -1, -1):
        if step_bit[i] >= 0:
            bit_start[step_bit[i]] = i
    if (bit_start < 0).any():
        raise RuntimeError("some bits never reached the phase accumulator")
    return Timeline(codes, step_bit, bits, np.array(seed_of_bit), bit_start, step_bit >= 0), desc
 
 
def codes_to_unit(codes, n):
    return -1 + 2 * np.asarray(codes, float) / ((1 << n) - 1)
 
 
# ----------------------------------------------------------------------------
# File reading
# ----------------------------------------------------------------------------
 
 
def load_wrdata(path):
    with open(path) as f:
        header = f.readline().split()
    try:
        [float(x) for x in header]
        names, skip = None, 0
    except ValueError:
        names, skip = header, 1
    data = np.loadtxt(path, skiprows=skip, ndmin=2)
    if names is None or len(names) != data.shape[1]:
        names = ["time"] + [f"col{i}" for i in range(1, data.shape[1])]
    return names, data
 
 
def load_raw(path, plot=None):
    """ngspice .raw (binary or ASCII). A file can hold several plots (e.g. op then
    tran); by default the last plot whose first vector is time is used, or pick
    one with --raw-plot (index or a substring of its Plotname)."""
    with open(path, "rb") as f:
        buf = f.read()
    plots, pos = [], 0
    while pos < len(buf):
        hdr = {}
        names = []
        while True:
            eol = buf.index(b"\n", pos)
            line = buf[pos:eol].decode("latin-1").rstrip("\r")
            pos = eol + 1
            key, _, val = line.partition(":")
            k = key.strip().lower()
            if k == "variables":
                nvar = int(hdr["no. variables"])
                if val.strip():                      # first variable on the same line
                    names.append(val.split()[1])
                while len(names) < nvar:
                    eol = buf.index(b"\n", pos)
                    names.append(buf[pos:eol].decode("latin-1").split()[1])
                    pos = eol + 1
            elif k in ("binary", "values"):
                break
            else:
                hdr[k] = val.strip()
        nvar, npts = int(hdr["no. variables"]), int(hdr["no. points"])
        cplx = "complex" in hdr.get("flags", "").lower()
        width = 2 if cplx else 1
        if k == "binary":
            cnt = npts * nvar * width
            arr = np.frombuffer(buf, dtype="<f8", count=cnt, offset=pos)
            pos += cnt * 8
        else:
            vals = []
            need = npts * nvar
            while len(vals) < need * width and pos < len(buf):
                eol = buf.find(b"\n", pos)
                eol = len(buf) if eol < 0 else eol
                tok = buf[pos:eol].decode("latin-1").split()
                pos = eol + 1
                if not tok:
                    continue
                if len(vals) % (nvar * width) == 0 and len(tok) == 2:
                    tok = tok[1:]                    # drop point index
                for tkn in tok:
                    vals.extend(float(x) for x in tkn.split(","))
            arr = np.array(vals)
        arr = arr.reshape(npts, nvar * width)
        if cplx:
            arr = arr[:, 0::2]                       # real part (time is real)
        plots.append((hdr.get("plotname", ""), names, arr))
        while pos < len(buf) and buf[pos:pos + 1] in (b"\n", b"\r", b" "):
            pos += 1
    if plot is None:
        cand = [p for p in plots if p[1][0].lower() == "time"] or plots
        chosen = cand[-1]
    elif str(plot).isdigit():
        chosen = plots[int(plot)]
    else:
        chosen = next(p for p in plots if str(plot).lower() in p[0].lower())
    if len(plots) > 1:
        print(f"{path}: {len(plots)} plots ({'; '.join(p[0] for p in plots)}), using '{chosen[0]}'")
    return chosen[1], chosen[2]
 
 
def load_any(path, raw_plot=None):
    with open(path, "rb") as f:
        head = f.read(64)
    if str(path).lower().endswith(".raw") or head.lstrip().lower().startswith(b"title:"):
        return load_raw(path, raw_plot)
    return load_wrdata(path)
 
 
def pick_col(names, sel):
    if sel is None:
        return None
    if sel.lstrip("-").isdigit():
        return int(sel)
    low = [s.lower() for s in names]
    if sel.lower() in low:
        return low.index(sel.lower())
    sys.exit(f"column {sel!r} not found; file has: {' '.join(names)}")
 
 
# ----------------------------------------------------------------------------
# DSP helpers
# ----------------------------------------------------------------------------
 
 
def resample(t, v, t0, dt, n):
    tg = t0 + np.arange(n) * dt
    return tg, np.interp(tg, t, v)
 
 
def xcorr_lag(meas, ref, lag_min, lag_max):
    """Lag L (grid samples) maximising sum meas[g+L]*ref[g]; parabolic refine."""
    n = len(meas) + len(ref)
    nfft = 1 << (n - 1).bit_length()
    c = np.fft.irfft(np.fft.rfft(meas, nfft) * np.conj(np.fft.rfft(ref, nfft)), nfft)
    lags = np.arange(nfft)
    lags[lags > nfft // 2] -= nfft
    order = np.argsort(lags)
    lags, c = lags[order], c[order]
    sel = (lags >= lag_min) & (lags <= lag_max)
    lags, c = lags[sel], c[sel]
    i = int(np.argmax(c))
    frac = 0.0
    if 0 < i < len(c) - 1:
        a, b, d = c[i - 1], c[i], c[i + 1]
        den = a - 2 * b + d
        frac = 0.5 * (a - d) / den if den != 0 else 0.0
    return lags[i] + frac, lags, c
 
 
def analytic(x, dt, f_hi):
    """Analytic signal with an ideal band-pass 0 < f < f_hi (removes ZOH images)."""
    N = len(x)
    X = np.fft.fft(x)
    f = np.fft.fftfreq(N, dt)
    H = np.where((f > 0) & (f < f_hi), 2.0, 0.0)
    H[0] = 1.0
    return np.fft.ifft(X * H)
 
 
# ----------------------------------------------------------------------------
# Demod core
# ----------------------------------------------------------------------------
 
 
@dataclass
class Result:
    name: str
    t0: float
    gain: float
    offset: float
    bits_tx: np.ndarray
    bits_phase: np.ndarray
    bits_nc: np.ndarray
    dphi: np.ndarray
    nc_metric: np.ndarray
    seeds: np.ndarray
    evm_pct: float
    snr_db: float
    sweep: dict
    plot: dict
 
 
def demod_column(name, t, v, tl, p, a):
    Ts = p.Ts
    os_ = a.oversample
    dt = Ts / os_
    unit = codes_to_unit(tl.codes, p.n)
 
    # 1. uniform grid over the record
    ng = int(np.floor((t[-1] - t[0]) / dt)) + 1
    tg, vg = resample(t, v, t[0], dt, ng)
    if a.invert:
        vg = -vg
 
    # 2. expected ZOH waveform, cycle 0 starts at grid index 0
    ref = np.repeat(unit, os_)
    ref = ref - ref.mean()
 
    # 3. find t0 (time at which output sample 0 starts, incl. analog delay)
    if a.t0 is not None:
        t0 = a.t0
        lags, cc = np.array([0]), np.array([0.0])
    else:
        lo, hi = -len(ref), len(vg)
        if a.t0_guess is not None:
            g = (a.t0_guess - t[0]) / dt
            w = a.search / dt
            lo, hi = int(g - w), int(g + w)
        L, lags, cc = xcorr_lag(vg - vg.mean(), ref, lo, hi)
        t0 = t[0] + L * dt
 
    # 4. gain/offset fit over the overlap (measured ≈ gain*unit + offset)
    tc = t0 + (np.arange(len(unit)) + 0.5) * Ts          # sample centres
    inside = (tc >= t[0]) & (tc <= t[-1])
    vc = np.interp(tc[inside], tg, vg)
    A = np.vstack([unit[inside], np.ones(inside.sum())]).T
    (gain, off), *_ = np.linalg.lstsq(A, vc, rcond=None)
    xn = (vg - off) / gain                                 # normalized to ±1
 
    # EVM / SNR at sample centres over the enabled region
    mask = inside & np.convolve(tl.enabled, np.ones(3), "same").astype(bool)
    err = (np.interp(tc[mask], tg, xn) - unit[mask])
    evm = 100 * np.sqrt(np.mean(err ** 2) / np.mean(unit[mask] ** 2))
    snr = 10 * np.log10(np.mean(unit[mask] ** 2) / np.mean(err ** 2))
 
    # 5. complex baseband for the phase decoder
    z = analytic(xn - xn.mean(), dt, a.f_hi if a.f_hi else p.f_s / 2)
    z *= np.exp(-2j * np.pi * p.f_if * (tg - t0))
 
    # bits fully inside the record
    tb0 = tc[tl.bit_start]
    tb1 = tc[tl.bit_start] + p.m * Ts
    ok = (tb0 - p.m * Ts / 2 >= t[0]) & (tb1 + p.m * Ts / 2 <= t[-1])
    idx = np.nonzero(ok)[0]
    if len(idx) == 0:
        sys.exit(f"{name}: no complete bits in the record (t0 = {t0*1e9:.2f} ns); check --t0 / --cols")
    tb0, tb1 = tb0[idx], tb1[idx]
    tx = tl.bits[idx]
 
    # Noncoherent detector for a *real* signal: energy of the bit segment after
    # least-squares projection onto span{cos, sin} at f0 or f1. With only
    # f_if*m/f_s carrier cycles per bit the plain complex correlation is biased
    # by the negative-frequency image, the projection is not.
    nseg = p.m * os_
    tt = np.arange(nseg) * dt
 
    def proj(f):
        B = np.column_stack([np.cos(2 * np.pi * f * tt), np.sin(2 * np.pi * f * tt)])
        return B @ np.linalg.pinv(B)
 
    P0, P1 = proj(p.f0), proj(p.f1)
 
    def decode(off_s):
        """off_s: sampling offset in seconds applied to both bit edges."""
        g0 = (tb0 + off_s - tg[0]) / dt
        g1 = (tb1 + off_s - tg[0]) / dt
        z0 = np.interp(g0, np.arange(ng), z.real) + 1j * np.interp(g0, np.arange(ng), z.imag)
        z1 = np.interp(g1, np.arange(ng), z.real) + 1j * np.interp(g1, np.arange(ng), z.imag)
        dphi = np.angle(z1 * np.conj(z0))
        # noncoherent: tone energy at f0 vs f1 over the bit
        gi = np.round(g0).astype(int)[:, None] + np.arange(nseg)[None, :]
        gi = np.clip(gi, 0, ng - 1)
        seg = xn[gi]
        e0 = np.einsum("bi,ij,bj->b", seg, P0, seg)
        e1 = np.einsum("bi,ij,bj->b", seg, P1, seg)
        ncm = (e1 - e0) / (e1 + e0 + 1e-30)
        return (dphi > 0).astype(int), dphi, (ncm > 0).astype(int), ncm
 
    bp, dphi, bn, ncm = decode(a.sample_offset * Ts)
 
    # 6. sampling-offset sweep
    offs = np.arange(-p.m / 2, p.m / 2 + 1e-9, a.sweep_step)
    sw = {"offset_samples": offs, "ber_phase": [], "ber_nc": [], "margin_deg": [], "nc_margin": []}
    for o in offs:
        b1, d1, b2, n2 = decode(o * Ts)
        sgn = np.where(tx == 1, 1, -1)
        sw["ber_phase"].append(np.mean(b1 != tx))
        sw["ber_nc"].append(np.mean(b2 != tx))
        sw["margin_deg"].append(np.degrees(np.min(sgn * d1)))
        sw["nc_margin"].append(np.min(sgn * n2))
    for kk in list(sw):
        sw[kk] = np.asarray(sw[kk])
 
    plot = dict(tg=tg, xn=xn, t0=t0, unit=unit, tc=tc, tb0=tb0, tb1=tb1,
                lags=lags, cc=cc, dt=dt, t_first=t[0])
    return Result(name, t0, gain, off, tx, bp, bn, dphi, ncm, tl.seed_of_bit[idx],
                  evm, snr, sw, plot)
 
 
# ----------------------------------------------------------------------------
# Reporting & plots
# ----------------------------------------------------------------------------
 
 
def report(r, p, valid_edge):
    Ts = p.Ts
    print(f"\n=== {r.name} ===")
    print(f"  t0 (cycle 0 of golden test, incl. analog delay) = {r.t0*1e9:.3f} ns "
          f"= {r.t0/Ts:.3f} clock periods from t=0")
    if valid_edge is not None:
        print(f"  output_valid rising edge = {valid_edge*1e9:.3f} ns ; t0 - edge = "
              f"{(r.t0-valid_edge)*1e9:.3f} ns = {(r.t0-valid_edge)/Ts:.3f} cycles")
    first = r.plot["tb0"][0]
    print(f"  first decoded bit window starts at {first*1e9:.3f} ns")
    print(f"  fit: v = {r.gain:.5f} * y + {r.offset:.5f}   (y in [-1, 1])")
    print(f"  EVM vs ideal codes at sample centres = {r.evm_pct:.2f} %   SNR = {r.snr_db:.2f} dB")
    sgn = np.where(r.bits_tx == 1, 1, -1)
    for seed in np.unique(r.seeds):
        s = r.seeds == seed
        ep, en = int(np.sum(r.bits_phase[s] != r.bits_tx[s])), int(np.sum(r.bits_nc[s] != r.bits_tx[s]))
        print(f"  seed {seed}: {s.sum()} bits   phase-diff errors {ep} (BER {ep/s.sum():.2e})   "
              f"noncoherent errors {en} (BER {en/s.sum():.2e})")
    d = np.degrees(sgn * r.dphi)
    print(f"  phase step toward correct sign: mean {d.mean():.1f}°, min {d.min():.1f}° (ideal 90°)")
    print(f"  noncoherent metric (E1-E0)/(E1+E0) toward correct sign: min {np.min(sgn*r.nc_metric):.3f}")
    sw = r.sweep
    good = sw["offset_samples"][(sw["ber_phase"] == 0)]
    if len(good):
        print(f"  sampling-offset sweep: phase decoder error-free from {good.min():+.2f} to "
              f"{good.max():+.2f} samples (bit = {p.m} samples)")
    else:
        print("  sampling-offset sweep: no error-free offset")
 
 
def make_plots(results, p, outdir, nbits_plot, show):
    import matplotlib
    if not show:
        matplotlib.use("Agg")
    import matplotlib.pyplot as plt
 
    BLUE, ORANGE, AQUA, INK, MUTED = "#257de0", "#f47230", "#00b894", "#191919", "#666666"
    plt.rcParams.update({"axes.spines.top": False, "axes.spines.right": False,
                         "axes.edgecolor": MUTED, "axes.labelcolor": INK, "xtick.color": MUTED,
                         "ytick.color": MUTED, "grid.color": "#e6e6e6", "axes.grid": True,
                         "lines.linewidth": 1.6})
    outdir.mkdir(parents=True, exist_ok=True)
    Ts = p.Ts
    for r in results:
        q = r.plot
        safe = "".join(ch if ch.isalnum() else "_" for ch in r.name)
 
        # --- overlay -------------------------------------------------------
        nb = min(nbits_plot, len(r.bits_tx))
        ta, tb = q["tb0"][0] - 2 * Ts, q["tb1"][nb - 1] + 2 * Ts
        sel = (q["tg"] >= ta) & (q["tg"] <= tb)
        fig, (ax1, ax2) = plt.subplots(2, 1, figsize=(14, 7), sharex=True,
                                       gridspec_kw={"height_ratios": [3, 1]})
        ts = q["t0"] + np.arange(len(q["unit"])) * Ts
        s2 = (ts >= ta) & (ts <= tb)
        ax1.step(ts[s2] * 1e6, q["unit"][s2], where="post", color=MUTED, lw=1.2,
                 ls="--", label="golden model codes (ZOH, delayed)")
        ax1.plot(q["tg"][sel] * 1e6, q["xn"][sel], color=BLUE, label=f"{r.name} (normalized)")
        for tt in q["tb0"][:nb]:
            ax1.axvline(tt * 1e6, color="#cccccc", lw=0.8, zorder=0)
        ax1.set_ylabel("normalized amplitude")
        ax1.set_title(f"{r.name}: measured vs expected, first {nb} bits", loc="left")
        ax1.legend(loc="lower right", bbox_to_anchor=(1, 1.0), frameon=False, ncol=2)
        mid = (q["tb0"][:nb] + q["tb1"][:nb]) / 2 * 1e6
        ax2.step(q["tb0"][:nb] * 1e6, r.bits_tx[:nb], where="post", color=INK, label="transmitted")
        ax2.plot(mid, r.bits_phase[:nb], "o", color=BLUE, ms=8, label="decoded (phase diff)")
        ax2.plot(mid, r.bits_nc[:nb] * 0.9 + 0.05, "s", color=ORANGE, ms=8, mfc="none",
                 label="decoded (noncoherent)")
        ax2.set_yticks([0, 1]); ax2.set_ylim(-0.25, 1.25)
        ax2.set_xlabel("time (µs)"); ax2.set_ylabel("bit")
        ax2.legend(loc="lower right", bbox_to_anchor=(1, 1.0), frameon=False, ncol=3)
        fig.tight_layout(); fig.savefig(outdir / f"{safe}_overlay.png", dpi=130)
 
        # --- decision statistics ------------------------------------------
        fig, (a1, a2, a3) = plt.subplots(1, 3, figsize=(15, 4.2))
        d = np.degrees(r.dphi)
        a1.hist(d[r.bits_tx == 0], bins=60, color=ORANGE, alpha=0.85, label="tx 0")
        a1.hist(d[r.bits_tx == 1], bins=60, color=BLUE, alpha=0.85, label="tx 1")
        a1.axvline(0, color=INK, lw=1)
        a1.set_xlabel("phase change over bit (deg)"); a1.set_ylabel("bits")
        a1.set_title("Phase-difference decision"); a1.legend(frameon=False)
        a2.hist(r.nc_metric[r.bits_tx == 0], bins=60, color=ORANGE, alpha=0.85, label="tx 0")
        a2.hist(r.nc_metric[r.bits_tx == 1], bins=60, color=BLUE, alpha=0.85, label="tx 1")
        a2.axvline(0, color=INK, lw=1)
        a2.set_xlabel("(E1 − E0)/(E1 + E0)"); a2.set_title("Noncoherent decision")
        a2.legend(frameon=False)
        if len(q["lags"]) > 1:
            L = q["lags"] * q["dt"] + q["t_first"]
            pk = np.argmax(q["cc"])
            w = slice(max(pk - 40 * 16, 0), pk + 40 * 16)
            a3.plot(L[w] * 1e9, q["cc"][w] / q["cc"][pk], color=BLUE)
            a3.axvline(r.t0 * 1e9, color=MUTED, ls="--", lw=1)
            a3.set_xlabel("t0 candidate (ns)"); a3.set_ylabel("normalized xcorr")
            a3.set_title(f"Alignment: t0 = {r.t0*1e9:.2f} ns")
        else:
            a3.set_axis_off()
        fig.tight_layout(); fig.savefig(outdir / f"{safe}_decisions.png", dpi=130)
 
        # --- sampling offset sweep ----------------------------------------
        sw = r.sweep
        fig, (b1, b2) = plt.subplots(2, 1, figsize=(9, 6), sharex=True)
        b1.plot(sw["offset_samples"], sw["margin_deg"], color=BLUE, marker="o", ms=4,
                label="phase diff: worst-case step (deg)")
        b1.axhline(0, color=INK, lw=1)
        b1.set_ylabel("worst-case margin (deg)")
        b1.set_title(f"{r.name}: sampling-offset sweep (bit = {p.m} samples)")
        fl = 0.5 / len(r.bits_tx)
        b2.semilogy(sw["offset_samples"], np.maximum(sw["ber_phase"], fl), color=BLUE,
                    marker="o", ms=4, label="phase diff")
        b2.semilogy(sw["offset_samples"], np.maximum(sw["ber_nc"], fl), color=ORANGE,
                    marker="s", ms=4, label="noncoherent")
        b2.set_ylim(fl / 2, 1); b2.set_ylabel(f"BER (0 errors plotted at {fl:.0e})")
        b2.set_xlabel("sampling offset (clock periods)")
        b2.legend(frameon=False)
        fig.tight_layout(); fig.savefig(outdir / f"{safe}_offset_sweep.png", dpi=130)
        print(f"  plots: {outdir}/{safe}_{{overlay,decisions,offset_sweep}}.png")
    if show:
        plt.show()
 
# ----------------------------------------------------------------------------
# CLI
# ----------------------------------------------------------------------------
 
 
def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("file", nargs="?", help="ngspice wrdata .txt or .raw file (binary or ASCII)")
    ap.add_argument("--raw-plot", default=None,
                    help=".raw with several plots: index or Plotname substring (default: last transient)")
    ap.add_argument("--cols", nargs="+", default=None,
                    help="columns to demodulate (names like veq or v(dac_ideal), or indices; default: all but time/valid)")
    ap.add_argument("--valid-col", default=None, help="output_valid column (only reported, and for --anchor valid)")
    g = ap.add_argument_group("modulation (match the RTL)")
    g.add_argument("--fs", type=float, default=50e6)
    g.add_argument("--fif", type=float, default=None, help="IF in Hz (default fs*ratio)")
    g.add_argument("--ratio", type=float, default=0.1, help="f_if/f_s if --fif not given")
    g.add_argument("--m", type=int, default=8)
    g.add_argument("--n", type=int, default=8)
    g.add_argument("--k", type=int, default=8)
    g.add_argument("--j", type=int, default=8)
    g.add_argument("--num-bits", type=int, default=1000)
    g.add_argument("--seeds", type=int, nargs="+", default=[20061128, 20261123])
    g.add_argument("--reset-cycles", type=int, default=2)
    g.add_argument("--idle-cycles", type=int, default=1)
    g.add_argument("--gap-cycles", type=int, default=5)
    g.add_argument("--model-dir", default="../msk_model_py",
                   help="folder with rtl_golden_model.py (+ lut_logic etc.)")
    g = ap.add_argument_group("timing")
    g.add_argument("--t0", type=float, default=None, help="force time of cycle 0 (s), skips the search")
    g.add_argument("--t0-guess", type=float, default=None, help="centre of the t0 search window (s)")
    g.add_argument("--search", type=float, default=200e-9, help="± search window around --t0-guess (s)")
    g.add_argument("--anchor", choices=["none", "valid"], default="none",
                   help="valid: t0 guess = output_valid rising edge + --valid-offset-cycles")
    g.add_argument("--valid-offset-cycles", type=float, default=0.0)
    g = ap.add_argument_group("receiver")
    g.add_argument("--oversample", type=int, default=16, help="grid points per clock period")
    g.add_argument("--f-hi", type=float, default=None, help="receiver band edge (default fs/2)")
    g.add_argument("--sample-offset", type=float, default=0.0, help="decision offset in clock periods")
    g.add_argument("--sweep-step", type=float, default=0.25, help="offset sweep step (clock periods)")
    g.add_argument("--invert", action="store_true", help="flip the waveform sign (not needed for the current chip)")
    g = ap.add_argument_group("output")
    g.add_argument("--plot", action="store_true")
    g.add_argument("--show", action="store_true", help="open plot windows too")
    g.add_argument("--plot-bits", type=int, default=24)
    g.add_argument("--outdir", default="demod_plots")
    a = ap.parse_args(argv)
 
    p = DemodParams(n=a.n, k=a.k, j=a.j, m=a.m, f_s=a.fs,
                    f_if=a.fif if a.fif else a.ratio * a.fs, num_bits=a.num_bits,
                    seeds=a.seeds, reset_cycles=a.reset_cycles, idle_cycles=a.idle_cycles,
                    gap_cycles=a.gap_cycles)
    if not (p.f_s / (4 * p.m) < p.f_if < p.f_s / 2 - p.f_s / (4 * p.m)):
        print(f"warning: f_if = {p.f_if/1e6} MHz outside ({p.f_s/(4*p.m)/1e6}, "
              f"{(p.f_s/2-p.f_s/(4*p.m))/1e6}) MHz")
    tl, desc = build_timeline(p, a.model_dir)
    print(f"golden model: {desc}")
    print(f"f_s {p.f_s/1e6:g} MHz, f_if {p.f_if/1e6:g} MHz, f0 {p.f0/1e6:g} MHz, f1 {p.f1/1e6:g} MHz, "
          f"m {p.m}, {len(tl.bits)} bits over {len(tl.codes)} cycles; seeds {p.seeds}")
 
    if not a.file:
        ap.error("give a wrdata file")
 
    names, data = load_any(a.file, a.raw_plot)
    if names[0].lower() != "time" or len(data) < 2:
        sys.exit(f"{a.file}: first vector is {names[0]!r}, not a transient time axis (try --raw-plot)")
    t = data[:, 0]
    _, keep = np.unique(t, return_index=True)     # ngspice can repeat time points
    data = data[np.sort(keep)]
    t = data[:, 0]
    vcol = pick_col(names, a.valid_col)
    if a.valid_col is None:
        hits = [i for i, s in enumerate(names) if s.lower() in ("output_valid", "v(output_valid)")]
        vcol = hits[0] if hits else None
    valid_edge = None
    if vcol is not None:
        vv = data[:, vcol]
        thr = 0.5 * (vv.min() + vv.max())
        up = np.nonzero((vv[:-1] < thr) & (vv[1:] >= thr))[0]
        if len(up):
            i = up[0]
            valid_edge = t[i] + (thr - vv[i]) / (vv[i + 1] - vv[i]) * (t[i + 1] - t[i])
    if a.anchor == "valid":
        if valid_edge is None:
            sys.exit("--anchor valid but no output_valid rising edge found")
        a.t0_guess = valid_edge + a.valid_offset_cycles * p.Ts
 
    cols = a.cols or [nm for i, nm in enumerate(names) if i != 0 and i != vcol]
    results = []
    for c in cols:
        ci = pick_col(names, c)
        r = demod_column(names[ci], t, data[:, ci], tl, p, a)
        report(r, p, valid_edge)
        results.append(r)
    if a.plot or a.show:
        make_plots(results, p, Path(a.outdir), a.plot_bits, a.show)
    return results
 
 
if __name__ == "__main__":
    main()
 
