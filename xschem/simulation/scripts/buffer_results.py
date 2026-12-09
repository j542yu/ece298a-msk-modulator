"""buffer_results.py: requirement list, log parsing and plots shared by
corners_summary_buffer.py and mc_summary_buffer.py.

Each run (from buffer_deck.sh) leaves TAG.log, TAG_T, TAG_G, TAG_vtc and TAG_step in its folder.
run_metrics() turns those into one dict of numbers, and check() compares them with REQS.
Edit REQS to change a limit; everything else (tables, pass/fail, histograms) follows it.
"""
import glob, os, re
import numpy as np

# Channel plans (keep in step with BUF_FS / BUF_M / BUF_RATIOS in buffer_deck.sh)
FS = 50e6                                   # DAC update rate
M = 16                                      # samples per bit
RATIOS = [0.075, 0.1, 0.125, 0.15]          # f_IF / f_s for if_select = 0..3
RB = FS / M                                 # bit rate
DF = RB / 2                                 # MSK tone spacing
PHASE_BUDGET_DEG = 5.0                      # allowed MSK phase error from unequal tone delay
DT_MAX_NS = 1e9 * PHASE_BUDGET_DEG / (360 * DF)


def _plan(r):
    fc = r * FS
    return dict(key=f"p{round(r * 1000):03d}", ratio=r, fc=fc, lo=fc - RB / 4, hi=fc + RB / 4,
                name=f"f_IF/f_s = {r:g} ({fc / 1e6:g} MHz)")


PLANS = [_plan(r) for r in RATIOS]
TOP = max(PLANS, key=lambda p: p["hi"])

# key, label, unit, limit, sense ('min' = value must be >= limit, 'max' = <=, 'absmax' = |value| <=), hard?
REQS = [("PM_deg", "Phase margin", "deg", 45.0, "min", True),
        ("range_err_mV", "Output range: max deviation from straight line, 0..VDD in", "mV", None, "max", True)]
REQS += [(f"SRx_{p['key']}", f"Slew margin, {p['name']} (slower edge / needed)", "×", 1.0, "min", True) for p in PLANS]
REQS += [(f"flat_{p['key']}", f"Gain difference between tones, {p['name']}", "dB", 1.0, "max", True) for p in PLANS]
REQS += [(f"dgd_{p['key']}", f"Group-delay difference between tones, {p['name']}", "ns", round(DT_MAX_NS, 2), "max", True)
         for p in PLANS]
REQS += [(f"T_{p['key']}", f"Loop gain at the upper tone, {p['name']}", "dB", None, None, False) for p in PLANS]
REQS += [
    ("offset_mV",    "Output offset (VIN = VDD/2)",               "mV",   20.0, "absmax", False),
    ("P_mW",         "Static power",                              "mW",   None, None, False),
    ("SR_rise",      "Slew rate, rising",                         "V/us", None, None, False),
    ("SR_fall",      "Slew rate, falling",                        "V/us", None, None, False),
    ("SR_need_top",  f"Slew needed by a full-scale {TOP['hi'] / 1e6:g} MHz tone", "V/us", None, None, False),
    ("fu_MHz",       "Loop crossover fu",                         "MHz",  None, None, False),
    ("f3db_MHz",     "Closed-loop -3 dB bandwidth",               "MHz",  round(TOP["hi"] / 1e6, 3), "min", False),
    ("gdc_dB",       "Closed-loop DC gain",                       "dB",   None, None, False),
    ("vout_hi",      "Output at VIN = 0",                         "V",    None, None, False),
    ("vout_lo",      "Output at VIN = VDD",                       "V",    None, None, False),
]
NOTES = {
    "Plans": f"f_s = {FS / 1e6:g} MHz, m = {M} (R_b = {RB / 1e6:g} Mb/s), tones at f_IF ± R_b/4: "
             + "; ".join(f"{p['fc'] / 1e6:g} MHz → {p['lo'] / 1e6:.4g} / {p['hi'] / 1e6:.4g} MHz" for p in PLANS),
    "Range err": "limit = 1 output LSB = (2/3)·VDD/255 (8.6 mV at 3.3 V); a larger error means an op-amp "
                 "transistor leaves saturation somewhere in the 0.55–2.75 V output range",
    "Slew margin": "needed slew = 2π · f_upper · A_out, where A_out = (VDD/2) · |closed-loop gain at f_upper| is the "
                   "amplitude a full-scale DAC tone actually reaches at the pad; the slower edge is compared with it",
    "Δτ": f"{PHASE_BUDGET_DEG:g}° MSK phase error = {PHASE_BUDGET_DEG:g}° / (360° · {DF / 1e6:g} MHz tone spacing) "
          f"= {DT_MAX_NS:.1f} ns",
    "Offset": "soft; |offset| at 3σ for Monte Carlo",
}
_NUM = r"[-+]?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?"
_LINE = re.compile(rf"^\s*(r_\w+)\s*=\s*({_NUM})", re.I | re.M)


def limit_of(key, vdd=3.3):
    for k, _, _, lim, sense, _ in REQS:
        if k == key:
            if key == "range_err_mV":
                return 1000 * (2 / 3) * vdd / 255
            return lim
    return None


def parse_log(path):
    """{'r_fu': 6.3e7, ...}; the last value wins if a name repeats."""
    try:
        txt = open(path, errors="replace").read()
    except OSError:
        return {}
    return {k.lower(): float(v) for k, v in _LINE.findall(txt)}


def load(path, cols):
    """wrdata file (wr_singlescale + wr_vecnames) -> x, and the last `cols` columns."""
    try:
        d = np.loadtxt(path, skiprows=1, ndmin=2)
    except (OSError, ValueError):
        return None
    if not len(d):
        return None
    return [np.abs(d[:, 0])] + [d[:, -cols + i] for i in range(cols)]


def vtc_metrics(path):
    r = load(path, 1)
    if r is None:
        return {}
    vin, vout = r
    p = np.polyfit(vin, vout, 1)
    err = vout - np.polyval(p, vin)
    return dict(range_err_mV=1000 * float(np.max(np.abs(err))), vout_hi=float(vout[0]),
                vout_lo=float(vout[-1]), gain_dc=float(p[0]))


def run_metrics(folder, tag, vdd=3.3):
    r = parse_log(os.path.join(folder, tag + ".log"))
    g = lambda k, s=1.0: r.get(k, np.nan) * s
    m = dict(PM_deg=g("r_pm"), fu_MHz=g("r_fu", 1e-6), SR_rise=g("r_sr_rise"), SR_fall=-g("r_sr_fall"),
             offset_mV=g("r_offset_mv"), P_mW=g("r_pstat_mw"), gdc_dB=g("r_gdc"), f3db_MHz=g("r_f3db", 1e-6))
    srs = [x for x in (m["SR_rise"], m["SR_fall"]) if np.isfinite(x)]
    sr = min(srs) if srs else np.nan
    for p in PLANS:
        k = p["key"]
        need = 2 * np.pi * p["hi"] * (vdd / 2) * 10 ** (g(f"r_g_{k}_hi") / 20) / 1e6
        m[f"SRx_{k}"] = sr / need
        m[f"flat_{k}"] = g(f"r_flat_{k}_db")
        m[f"dgd_{k}"] = g(f"r_dgd_{k}_ns")
        m[f"T_{k}"] = g(f"r_t_{k}")
        if p is TOP:
            m["SR_need_top"] = need
    m.update(dict(range_err_mV=np.nan, vout_hi=np.nan, vout_lo=np.nan))
    m.update(vtc_metrics(os.path.join(folder, tag + "_vtc")))
    m["ok"] = bool(r)                 # False: ngspice produced no measurements at all
    return m


def passes(key, val, vdd=3.3):
    """True / False, or None when there is no limit or no value."""
    lim = limit_of(key, vdd)
    sense = next(s for k, _, _, _, s, _ in REQS if k == key)
    if lim is None or sense is None or not np.isfinite(val):
        return None if lim is None or sense is None else False
    if sense == "min":
        return val >= lim
    if sense == "max":
        return val <= lim
    return abs(val) <= lim


def limit_text(key, vdd=3.3):
    lim = limit_of(key, vdd)
    sense = next(s for k, _, _, _, s, _ in REQS if k == key)
    if lim is None or sense is None:
        return "report"
    return {"min": "≥ ", "max": "≤ ", "absmax": "|x| ≤ "}[sense] + f"{lim:.3g}"


def tags_in(folder, pattern):
    out = []
    for p in glob.glob(os.path.join(folder, "*.log")):
        t = os.path.basename(p)[:-4]
        if re.fullmatch(pattern, t):
            out.append(t)
    return out


# ---------------------------------------------------------------- plots
PLAN_COLORS = ["tab:green", "tab:orange", "tab:purple", "tab:brown"]


def plan_lines(ax):
    """Dotted line at each IF centre and dashed lines at its two tones, one colour per plan."""
    for p, c in zip(PLANS, PLAN_COLORS * 2):
        ax.axvline(p["fc"], color=c, lw=0.9, ls=":", label=f"{p['name']}: centre (dotted), tones (dashed)")
        for f in (p["lo"], p["hi"]):
            ax.axvline(f, color=c, lw=0.9, ls="--")

def overlay_plots(folder, tags, stem, title, out_path, highlight=None):
    """Four overlays (loop gain, closed loop, step, VTC error) for every run. Returns [(title, png)]."""
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    pngs = []
    hl = set(highlight or [])

    def style(t):
        return dict(color="tab:red", lw=1.2, alpha=0.9, zorder=3) if t in hl else \
               dict(color="tab:blue", lw=0.5, alpha=0.3)

    # loop gain
    fig, (a1, a2) = plt.subplots(2, 1, figsize=(9, 7), sharex=True)
    for t in tags:
        r = load(os.path.join(folder, t + "_T"), 2)
        if r is None:
            continue
        a1.semilogx(r[0], r[1], **style(t)); a2.semilogx(r[0], r[2], **style(t))
    for a in (a1, a2):
        plan_lines(a)
        a.grid(True, which="both", alpha=0.3)
    a1.axhline(0, color="k", lw=0.6); a2.axhline(-180, color="k", lw=0.6)
    a1.set_ylabel("|T| (dB)"); a2.set_ylabel("phase T (deg)"); a2.set_xlabel("frequency (Hz)")
    a1.set_title(f"{title}: loop gain"); a1.legend(fontsize=7, loc="lower left")
    fig.tight_layout(); p = out_path(f"{stem}_loopgain.png"); fig.savefig(p, dpi=150); plt.close(fig)
    pngs.append(("Loop gain", p))

    # closed loop, in band
    fig, (a1, a2) = plt.subplots(2, 1, figsize=(9, 7), sharex=True)
    for t in tags:
        r = load(os.path.join(folder, t + "_G"), 3)
        if r is None:
            continue
        k = (r[0] >= 5e5) & (r[0] <= 3e7)
        a1.semilogx(r[0][k], r[1][k], **style(t)); a2.semilogx(r[0][k], 1e9 * r[3][k], **style(t))
    for a in (a1, a2):
        plan_lines(a)
        a.grid(True, which="both", alpha=0.3)
    a1.set_ylabel("closed-loop gain (dB)"); a2.set_ylabel("group delay (ns)"); a2.set_xlabel("frequency (Hz)")
    a1.set_title(f"{title}: closed-loop response"); a1.legend(fontsize=7, loc="lower left")
    fig.tight_layout(); p = out_path(f"{stem}_closedloop.png"); fig.savefig(p, dpi=150); plt.close(fig)
    pngs.append(("Closed-loop gain and group delay", p))

    # step
    fig, ax = plt.subplots(figsize=(9, 4))
    for t in tags:
        r = load(os.path.join(folder, t + "_step"), 1)
        if r is not None:
            ax.plot(1e9 * r[0], r[1], **style(t))
    ax.set_xlabel("time (ns)"); ax.set_ylabel("v(vout) at pad (V)"); ax.grid(alpha=0.3)
    ax.set_title(f"{title}: full-scale step into 500 Ω + 5 pF")
    fig.tight_layout(); p = out_path(f"{stem}_step.png"); fig.savefig(p, dpi=150); plt.close(fig)
    pngs.append(("Large-signal step response", p))

    # VTC error
    fig, (a1, a2) = plt.subplots(2, 1, figsize=(9, 6), sharex=True)
    for t in tags:
        r = load(os.path.join(folder, t + "_vtc"), 1)
        if r is None:
            continue
        vin, vout = r
        e = vout - np.polyval(np.polyfit(vin, vout, 1), vin)
        a1.plot(vin, vout, **style(t)); a2.plot(vin, 1000 * e, **style(t))
    a1.set_ylabel("v(vout) (V)"); a2.set_ylabel("deviation from line (mV)"); a2.set_xlabel("VIN (V)")
    a2.axhline(8.6, color="r", ls="--", lw=0.8); a2.axhline(-8.6, color="r", ls="--", lw=0.8)
    for a in (a1, a2):
        a.grid(alpha=0.3)
    a1.set_title(f"{title}: DC transfer (red dashed: ±1 output LSB at 3.3 V)")
    fig.tight_layout(); p = out_path(f"{stem}_vtc.png"); fig.savefig(p, dpi=150); plt.close(fig)
    pngs.append(("DC transfer and deviation from a straight line", p))
    return pngs


def md_table(hdr, rows):
    return "| " + " | ".join(hdr) + " |\n|" + "---|" * len(hdr) + "\n" + \
           "".join("| " + " | ".join(r) + " |\n" for r in rows)


def fmt(v, nd=2):
    return "—" if v is None or (isinstance(v, float) and not np.isfinite(v)) else f"{v:.{nd}f}"
