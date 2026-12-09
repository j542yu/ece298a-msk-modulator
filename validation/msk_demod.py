#!/usr/bin/env python3
"""MSK demodulator and transmitter-spec check for ngspice runs of the MSK modulator IC.

From an ngspice .raw (or wrdata .txt) file that holds the digital stimulus next to the
analog output, e.g.

    write tb.raw v(parax_out) v(VAPWR) v(rst_n) v(output_valid) v(output_valid_dig)
    + v(analog_test) v(data_in) v(in_sync_dig) v(clk) v(enable) v(out_dig) v(if_sel_dig)
    + v(if_select0) v(if_select1)

the script samples rst_n, enable, data_in, if_select1:0 and analog_test at every clk
rising edge and runs the RTL golden model (rtl_golden_model.py in ../msk_model_py by
default, or --model-dir) on them. That gives the expected DAC code for every cycle and the
IF setting of every bit, so any number of cocotb tests back to back, with any bit count
and any if_select, work without telling the script anything. Bits are m-cycle groups
counted from each enable rising edge.

The analog column (default: every non-digital column that isn't constant, i.e.
v(parax_out)) is aligned to the expected waveform by cross-correlation (the analog delay
from the clk edge), then each if_select segment is decoded (phase difference,
noncoherent, MLSE) and gets transmitter specs (tone gain imbalance, group delay
difference, phase/magnitude error, h, EVM before/after a linear EQ, spectrum, DAC image)
measured against the ideal DAC output. If out_dig is in the file it is checked against the
golden model on every cycle.

    python3 msk_demod.py tb.raw --plot
    python3 msk_demod.py tb.raw --cols parax_out --plot --json-out metrics.json

Without a clk column (an oscilloscope .csv), the classic cocotb msk_golden_model_test
stimulus is assumed: --seeds, --num-bits, --if-select. See README.

Only numpy and matplotlib are needed.
"""
from __future__ import annotations

import argparse
import importlib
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
    if_select: int = 1         # classic timeline only (no clk in the file)
    num_bits: int = 1000       # classic timeline only: bits per seed
    seeds: list = field(default_factory=lambda: [20061128, 20261123])
    reset_cycles: int = 2
    idle_cycles: int = 1
    gap_cycles: int = 5
    tail_cycles: int = 4       # disabled cycles appended so the last bit completes

    @property
    def Ts(self):
        return 1.0 / self.f_s


# ----------------------------------------------------------------------------
# Golden model (rtl_golden_model.py from ../msk_model_py by default)
# ----------------------------------------------------------------------------

DEFAULT_MODEL_DIR = Path(__file__).resolve().parent.parent / "msk_model_py"


def load_golden(model_dir=None):
    d = Path(model_dir) if model_dir else DEFAULT_MODEL_DIR
    if not (d / "rtl_golden_model.py").exists():
        sys.exit(f"rtl_golden_model.py not found in {d.resolve()}; point --model-dir at msk_model_py")
    sys.path.insert(0, str(d.resolve()))
    return importlib.import_module("rtl_golden_model"), str(d.resolve())


class RTLModel:
    """The golden model plus the RTL's analog_test path, which the golden model leaves out:
    analog_test goes through its own 2-flop sync, and while analog_sync is high the phase
    holds, the ramp counts up and the output register takes the ramp."""

    def __init__(self, gm, p):
        self.gm = gm
        self.model = gm.MSKGoldenModel(gm.ModulationParams(n=p.n, k=p.k, j=p.j, m=p.m, f_s=int(p.f_s)))
        self.lut = np.asarray(self.model.lut)
        self.ratios = {int(c): float(r) for c, r in gm.IF_SELECT_RATIOS.items()}
        self.reset()

    def reset(self):
        self.model.reset()
        self.analog_meta = self.analog_sync = 0
        self.ramp = 0
        self.out = 0

    @property
    def phase(self):
        return self.model.phase

    @property
    def stepping(self):
        """True if the next tick advances the phase accumulator."""
        return bool(self.model.enable_sync) and not self.analog_sync

    @property
    def if_sel(self):
        return int(self.model.if_sel)

    def tick(self, enable, sample, if_select, rst_n, analog_test=0):
        if not rst_n:
            self.model.tick(enable, sample, if_select, 0)
            self.analog_meta = self.analog_sync = 0
            self.ramp = 0
            self.out = 0
            return
        old_sync, old_ramp, ph = self.analog_sync, self.ramp, self.model.phase
        self.model.tick(enable, sample, if_select, 1)
        if old_sync:
            self.model.phase = ph               # accumulator holds in analog test mode
            self.ramp = (old_ramp + 1) & 0xFF
            self.out = old_ramp
        else:
            self.out = self.model.get_output()
        self.analog_meta, self.analog_sync = int(analog_test), self.analog_meta


def generate_symbols(num_bits, seed):
    return np.random.default_rng(seed).integers(0, 2, size=num_bits)


@dataclass
class Segment:
    """A run of bits sent with one if_select setting and no reset in between."""
    if_code: int
    f_if: float
    bits: np.ndarray        # global bit indices
    inc: tuple              # (increment for bit 0, increment for bit 1), accumulator LSBs
    p_init: int             # accumulator value when the segment's first bit starts
    label: str = ""
    tag: str = ""           # short name for plot files

    def f0(self, p):
        return self.f_if - p.f_s / (4 * p.m)

    def f1(self, p):
        return self.f_if + p.f_s / (4 * p.m)


@dataclass
class Timeline:
    codes: np.ndarray       # DAC code after clock edge i (held until edge i+1)
    bits: np.ndarray        # transmitted bits (all of them, in time order)
    seed_of_bit: np.ndarray
    bit_start: np.ndarray   # code index where each bit's phase trajectory starts
    enabled: np.ndarray     # True where the phase is advancing
    lut_unit: np.ndarray    # LUT in [-1, 1]
    PB: int                 # accumulator width k+j
    segments: list          # list of Segment
    edges: np.ndarray | None = None   # clock edge times from the sim (None: uniform, classic)
    valid: np.ndarray | None = None   # output_valid high during cycle i (None: no output_valid)


def _finish_timeline(p, model, seq, bit_of, bits, seed_of_bit, edges=None, valid=None):
    """Run the model over seq = [(enable, data, rst_n, if_select, analog_test)], one per
    clock edge. bit_of[i] = bit id driven at edge i (-1: none). Splits the bits into
    segments: a new segment starts on an if_sel change, after a reset or analog_test,
    or around a bit whose steps used two IF settings (if_select changed mid-bit)."""
    N = len(seq)
    bits = np.asarray(bits, dtype=int)
    model.reset()
    codes = np.zeros(N, dtype=int)
    step_bit = -np.ones(N, dtype=int)
    step_if = -np.ones(N, dtype=int)
    phase_before = np.zeros(N, dtype=np.int64)
    breaks = np.zeros(N, dtype=bool)          # reset or analog_test at this edge
    for i, (en, s, rst, ifs, at) in enumerate(seq):
        phase_before[i] = model.phase
        # tick i advances the phase with the data sampled two edges earlier
        if rst and model.stepping and i >= 2:
            step_bit[i] = bit_of[i - 2]
            step_if[i] = model.if_sel
        breaks[i] = (not rst) or bool(at) or bool(model.analog_sync)
        model.tick(en, s, ifs, rst, at)
        codes[i] = model.out

    # rst_n is asynchronous: when it is low at an edge it was already pulled low during the
    # cycle before, and T/B were cleared right then, not at the edge.
    for i in range(N - 1):
        if not seq[i + 1][2]:
            codes[i] = 0

    nb = len(bits)
    PB = p.k + p.j
    bit_start = np.full(nb, -1)
    nsteps = np.zeros(nb, dtype=int)
    ifs_of = [set() for _ in range(nb)]
    for i in range(N):
        b = step_bit[i]
        if b >= 0:
            if bit_start[b] < 0:
                bit_start[b] = i
            nsteps[b] += 1
            ifs_of[b].add(int(step_if[i]))
    ok = (nsteps == p.m) & np.array([len(x) == 1 for x in ifs_of], dtype=bool)
    n_invalid = 0
    if valid is not None:
        # every phase step of the bit must happen while output_valid is high, i.e. output_valid
        # high in the cycle before each of those edges
        for b in np.nonzero(ok)[0]:
            i = bit_start[b]
            if not valid[max(i - 1, 0):i + p.m - 1].all():
                ok[b] = False
                n_invalid += 1
    ok &= bit_start + p.m < N
    dP = np.append(np.diff(phase_before) % (1 << PB), 0)

    segments, cur = [], []
    for b in range(nb + 1):
        new = b == nb or not ok[b]
        if not new and cur:
            prev = cur[-1]
            new = (next(iter(ifs_of[b])) != next(iter(ifs_of[prev]))
                   or breaks[bit_start[prev] + p.m:bit_start[b] + 1].any())
        if new and cur:
            gb = np.array(cur)
            code = next(iter(ifs_of[cur[0]]))
            sel = np.isin(step_bit, gb)
            incs = []
            for v in (0, 1):
                d = dP[sel & (bits[np.maximum(step_bit, 0)] == v)]
                incs.append(int(np.median(d)) if len(d) else
                            int(model.model.increments[code][v]))
            r = model.ratios[code]
            t_us = f" at {edges[bit_start[cur[0]]]*1e6:.2f} us" if edges is not None else ""
            segments.append(Segment(code, r * p.f_s, gb, tuple(incs), int(phase_before[bit_start[cur[0]]]),
                                    f"if_select={code} ({r*p.f_s/1e6:g} MHz){t_us}",
                                    f"if{code}_{len(segments)}"))
            cur = []
        if b < nb and ok[b]:
            cur.append(b)
    if not segments:
        sys.exit("no complete bits found in the stimulus")
    bad = int(np.sum(~ok & (nsteps > 0))) - n_invalid
    if bad:
        print(f"  {bad} bit(s) skipped (incomplete, or if_select changed during the bit)")
    if n_invalid:
        print(f"  {n_invalid} bit(s) skipped because output_valid was low")
    lut_unit = codes_to_unit(model.lut, p.n)
    return Timeline(codes, np.asarray(bits), np.asarray(seed_of_bit), bit_start, step_bit >= 0,
                    lut_unit, PB, segments, edges, valid)


def build_timeline(p, model_dir=None):
    """Classic timeline (no digital signals in the file, e.g. a scope capture): the cocotb
    msk_golden_model_test stimulus with p.seeds, p.num_bits and p.if_select."""
    gm, mdir = load_golden(model_dir)
    model = RTLModel(gm, p)
    code = p.if_select
    seq, bit_of = [], []

    def add(n, en, d, rst, b):
        seq.extend([(en, d, rst, code, 0)] * n)
        bit_of.extend([b] * n)

    add(p.reset_cycles, 0, 0, 0, -1)
    add(p.idle_cycles, 0, 0, 1, -1)
    bits, seed_of_bit = [], []
    for si, seed in enumerate(p.seeds):
        if si > 0:
            add(p.gap_cycles, 0, 0, 1, -1)
        for b in generate_symbols(p.num_bits, seed):
            add(p.m, 1, int(b), 1, len(bits))
            bits.append(int(b))
            seed_of_bit.append(seed)
    add(p.tail_cycles, 0, 0, 1, -1)
    tl = _finish_timeline(p, model, seq, bit_of, bits, seed_of_bit)
    return tl, f"rtl_golden_model from {mdir}"


DIGITAL = ("clk", "rst_n", "enable", "data_in", "if_select0", "if_select1", "analog_test",
           "output_valid", "output_valid_dig", "in_sync_dig", "out_dig", "if_sel_dig")


def find_col(names, name):
    low = [s.lower() for s in names]
    for cand in (name.lower(), f"v({name.lower()})"):
        if cand in low:
            return low.index(cand)
    return None


def build_timeline_from_sim(p, t, data, names, model_dir=None):
    """Timeline from the sim's own digital stimulus: every clk rising edge, sample rst_n,
    enable, data_in, if_select1:0 and analog_test just before the edge, and run the golden
    model on them. Works for any mix of tests in one record (several cocotb tests back to
    back, any bit count, resets, mid-run if_select changes). Bits are m-cycle groups counted
    from the start of each run of enabled cycles."""
    gm, mdir = load_golden(model_dir)
    model = RTLModel(gm, p)
    ci = {nm: find_col(names, nm) for nm in DIGITAL}
    clk = data[:, ci["clk"]]
    vdd = clk.max()
    thr = 0.5 * vdd
    up = np.nonzero((clk[:-1] < thr) & (clk[1:] >= thr))[0]
    edges = t[up] + (thr - clk[up]) / (clk[up + 1] - clk[up]) * (t[up + 1] - t[up])
    if len(edges) < 10:
        sys.exit("fewer than 10 clk edges in the record")
    Tc = float(np.median(np.diff(edges)))
    if abs(Tc * p.f_s - 1) > 1e-3:
        print(f"warning: clk period {Tc*1e9:.4f} ns, but --fs is {p.f_s/1e6:g} MHz; using the clk period")
        p.f_s = 1 / Tc

    def sample(nm, default=0):
        if ci[nm] is None:
            return np.full(len(edges), default, dtype=int)
        return (np.interp(edges - 0.25 * Tc, t, data[:, ci[nm]]) > thr).astype(int)

    rst, en, d = sample("rst_n", 1), sample("enable"), sample("data_in")
    at = sample("analog_test")
    # output_valid: the circuit's own pin if saved, else the digital one from the VCD.
    # Read just before each edge, so valid[i] is the level during cycle i (edge i to i+1).
    vname = next((nm for nm in ("output_valid", "output_valid_dig") if ci[nm] is not None), None)
    if vname:
        vs = (np.interp(edges - 0.25 * Tc, t, data[:, ci[vname]]) > thr)
        valid = np.append(vs[1:], vs[-1])
        print(f"  gating on v({vname}): high for {int(valid.sum())} of {len(valid)} cycles")
    else:
        valid = None
        print("  no output_valid in the file: every complete bit is used")
    ifs = sample("if_select0") | (sample("if_select1") << 1)
    for nm in ("rst_n", "enable", "data_in"):
        if ci[nm] is None:
            sys.exit(f"{nm} not in the file; it is needed to rebuild the stimulus")
    if ci["if_select0"] is None and ci["if_select1"] is None:
        print("  if_select0/1 not in the file: assuming if_select = 0")

    # bits: m-cycle groups from the start of each run of enabled, non-reset, non-ramp edges
    run = (en == 1) & (rst == 1) & (at == 0)
    bit_of = -np.ones(len(edges), dtype=int)
    bits, mixed, i = [], 0, 0
    while i < len(edges):
        if not run[i]:
            i += 1
            continue
        j = i
        while j < len(edges) and run[j]:
            j += 1
        for s in range(i, j - p.m + 1, p.m):
            grp = d[s:s + p.m]
            if grp.min() != grp.max():
                mixed += 1
            bit_of[s:s + p.m] = len(bits)
            bits.append(int(round(grp.mean())))
        i = j
    if mixed:
        print(f"  warning: data_in changed inside {mixed} bit window(s); bit timing assumption "
              f"(m = {p.m} cycles per bit, from the enable edge) may be off")
    seq = list(zip(en, d, rst, ifs, at))
    edges_ext = np.append(edges, edges[-1] + Tc)
    tl = _finish_timeline(p, model, seq, bit_of, bits, np.zeros(len(bits), dtype=int), edges_ext, valid)
    return tl, f"rtl_golden_model from {mdir}", ci, vdd


def viterbi_msk(x, k_first, seg, tl, p):
    """MLSE over the accumulator's data-phase states.
    x: (nbits, m) measured, normalized samples t = 1..m of each bit.
    k_first: index of x's first bit within the segment.
    Uses only the segment's starting phase, the two increments and the LUT, never the tx bits.
    State s = (#ones so far) mod L; accumulator at bit k = p_init + k*m*inc0 + s*m*(inc1-inc0)."""
    inc0, inc1 = seg.inc
    mod = 1 << tl.PB
    d = (p.m * (inc1 - inc0)) % mod
    L = 1
    while (L * d) % mod and L < 256:
        L += 1
    nb, m = x.shape
    t = np.arange(1, m + 1)
    kk = (k_first + np.arange(nb))[:, None, None]           # bit index within the segment
    ss = np.arange(L)[None, :, None]
    base = seg.p_init + kk * p.m * inc0 + ss * d            # (nb, L, 1)
    tmpl0 = tl.lut_unit[((base + t * inc0) % mod) >> p.j]   # (nb, L, m)
    tmpl1 = tl.lut_unit[((base + t * inc1) % mod) >> p.j]
    bm0 = ((x[:, None, :] - tmpl0) ** 2).sum(-1)            # (nb, L)
    bm1 = ((x[:, None, :] - tmpl1) ** 2).sum(-1)
    pm = np.zeros(L)                                        # unknown start state
    back = np.zeros((nb, L), dtype=np.int64)                # predecessor state
    bitd = np.zeros((nb, L), dtype=np.int8)
    for k in range(nb):
        c0 = pm + bm0[k]                                    # s -> s
        c1 = np.roll(pm + bm1[k], 1)                        # s -> s+1
        take1 = c1 < c0
        new = np.where(take1, c1, c0)
        back[k] = np.where(take1, (np.arange(L) - 1) % L, np.arange(L))
        bitd[k] = take1
        pm = new - new.min()
    out = np.zeros(nb, dtype=int)
    s_ = int(np.argmin(pm))
    for k in range(nb - 1, -1, -1):
        out[k] = bitd[k, s_]
        s_ = back[k, s_]
    return out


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


def _num(x):
    try:
        return float(x)
    except ValueError:
        return None


def load_scope_csv(path):
    """Oscilloscope CSV export. Handles the common layouts:
      Keysight/Agilent  'x-axis,1' / 'second,Volt' / time,value rows
      Tektronix (new)   header block, then 'TIME,CH1[,CH2..]' and rows
      Tektronix (old)   metadata in columns 0-2, time,value in columns 3-4
      Rigol/Siglent     'X,CH1,Start,Increment,' then 'Sequence,Volt,<start>,<inc>,'
                        and sample-index rows (time = start + index*increment)
      plain             'time,v1,v2' or headerless numeric columns
    Returns names (first = 'time') and data like the other loaders."""
    text = open(path, errors="replace").read().splitlines()
    delim = max([",", ";", "\t"], key=lambda d: sum(l.count(d) for l in text[:200]))
    rows = [[f.strip().strip('"') for f in l.rstrip().rstrip(delim).split(delim)] for l in text]
    isdata = [bool(r) and r[-1] != "" and _num(r[-1]) is not None for r in rows]
    # longest run of rows whose last field is numeric
    best, cur, start = (0, 0), 0, 0
    for i, d in enumerate(isdata + [False]):
        if d:
            if cur == 0:
                start = i
            cur += 1
        else:
            if cur > best[1] - best[0]:
                best = (start, start + cur)
            cur = 0
    b0, b1 = best
    if b1 - b0 < 10:
        sys.exit(f"{path}: no numeric data block found")
    block = rows[b0:b1]
    ncol = max(len(r) for r in block)
    arr = np.full((len(block), ncol), np.nan)
    for i, r in enumerate(block):
        for c, f in enumerate(r):
            v = _num(f) if f else None
            if v is not None:
                arr[i, c] = v
    keep = [c for c in range(ncol) if np.mean(np.isfinite(arr[:, c])) > 0.9]
    arr = arr[:, keep]
    arr = arr[np.all(np.isfinite(arr), axis=1)]
    pre = rows[:b0]
    hdrs = [r for r in pre if any(f for f in r)][-2:]

    def names_from(h):
        return [h[c] if c < len(h) and h[c] else "" for c in keep]

    names = names_from(hdrs[-1]) if hdrs else [""] * len(keep)
    if len(set(names[1:])) < len(names) - 1 and len(hdrs) == 2:   # e.g. Keysight 'second,Volt,Volt'
        names = names_from(hdrs[0])
    nch = 0
    for i in range(len(names)):
        if i == 0:
            continue
        if names[i].isdigit():
            names[i] = f"CH{names[i]}"
        elif not names[i] or names[i] in names[:i]:
            nch += 1
            names[i] = f"CH{nch}"

    # Rigol/Siglent: sample index + Start/Increment in the lines above the data
    t_start = t_inc = None
    for i, r in enumerate(pre):
        low = [f.lower() for f in r]
        if "increment" in low and i + 1 < len(rows):
            vals = rows[i + 1]
            ci = low.index("increment")
            if ci < len(vals) and _num(vals[ci]) is not None:
                t_inc = _num(vals[ci])
            if "start" in low and low.index("start") < len(vals):
                t_start = _num(vals[low.index("start")]) or 0.0
        for kkey in ("sample interval", "xincrement", "x increment", "horizontal resolution"):
            if low and low[0] == kkey and len(r) > 1 and _num(r[1]) is not None:
                t_inc = _num(r[1])
    first = names[0].lower()
    col0 = arr[:, 0]
    is_index = np.allclose(np.diff(col0[:1000]), np.round(np.diff(col0[:1000]))) and \
        np.all(np.diff(col0[:1000]) > 0) and (np.median(np.diff(col0)) >= 1)
    if t_inc is not None and (is_index or first in ("x", "sequence", "index", "no.")):
        arr[:, 0] = (t_start or 0.0) + (col0 - col0[0]) * t_inc
    elif t_inc is not None and len(keep) == 1:
        arr = np.column_stack([np.arange(len(arr)) * t_inc, arr])
        names = ["time"] + names
    names[0] = "time"
    print(f"{path}: scope CSV, {len(arr)} points, dt = {np.median(np.diff(arr[:, 0]))*1e9:.4g} ns, "
          f"columns: {' '.join(names)}")
    return names, arr


def load_any(path, raw_plot=None):
    with open(path, "rb") as f:
        head = f.read(64)
    if str(path).lower().endswith(".raw") or head.lstrip().lower().startswith(b"title:"):
        return load_raw(path, raw_plot)
    if str(path).lower().endswith(".csv"):
        return load_scope_csv(path)
    return load_wrdata(path)


def estimate_clock(t, v, tl, p, a, chunk_cycles=1000, win_cycles=8):
    """Ratio (actual chip clock period)/(nominal 1/f_s), as seen on the capture's
    time axis. Global xcorr gives the mean alignment; each chunk of the expected
    waveform is then located within ±win_cycles and a line is fitted."""
    Ts = p.Ts
    os_ = 8
    dt = Ts / os_
    ng = int(np.floor((t[-1] - t[0]) / dt)) + 1
    _, vg = resample(t, v, t[0], dt, ng)
    vg = vg - vg.mean()
    unit = codes_to_unit(tl.codes, p.n)
    ref = np.repeat(unit, os_)
    ref = ref - ref.mean()
    L0, _, _ = xcorr_lag(vg, ref, -len(ref), ng)
    L0 = int(round(L0))
    rec_cycles = int((t[-1] - t[0]) / Ts)
    chunk_cycles = max(150, min(chunk_cycles, rec_cycles // 6))
    cl, W = chunk_cycles * os_, win_cycles * os_
    xs, ys, ws = [], [], []
    for c in range(0, len(ref) - cl + 1, cl):
        if not tl.enabled[c // os_:(c + cl) // os_].any():
            continue
        lo, hi = L0 + c - W, L0 + c + cl + W
        if lo < 0 or hi > ng:
            continue
        seg, r = vg[lo:hi], ref[c:c + cl]
        cc = np.correlate(seg, r, mode="valid")          # lags 0..2W
        k = int(np.argmax(cc))
        if 0 < k < len(cc) - 1:
            den = cc[k - 1] - 2 * cc[k] + cc[k + 1]
            k = k + (0.5 * (cc[k - 1] - cc[k + 1]) / den if den else 0)
        xs.append(c + cl / 2)
        ys.append(k - W)
        ws.append(cc.max())
    if len(xs) < 3:
        return 1.0, None
    xs, ys = np.array(xs), np.array(ys)
    slope, icpt = np.polyfit(xs, ys, 1)
    resid = ys - (slope * xs + icpt)
    return 1.0 + slope, np.std(resid) * dt


def pick_col(names, sel):
    if sel is None:
        return None
    if sel.lstrip("-").isdigit():
        return int(sel)
    low = [s.lower() for s in names]
    for cand in (sel.lower(), f"v({sel.lower()})"):   # 'parax_out' also matches 'v(parax_out)'
        if cand in low:
            return low.index(cand)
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
    name: str               # column [+ segment label]
    col: str
    seg: Segment
    t0: float
    gain: float
    offset: float
    bits_tx: np.ndarray
    bits_phase: np.ndarray
    bits_nc: np.ndarray
    dphi: np.ndarray
    nc_metric: np.ndarray
    bits_mlse: np.ndarray
    seeds: np.ndarray
    evm_pct: float
    snr_db: float
    sweep: dict
    tx: dict                # transmitter specs, see tx_specs()
    plot: dict


def _band_avg(f, Y, X, fc, half):
    """Cross-spectral estimate of H = Y/X averaged over |f - fc| < half."""
    s = np.abs(f - fc) < half
    return np.sum(Y[s] * np.conj(X[s])) / (np.sum(np.abs(X[s]) ** 2) + 1e-300)


def _band_pow(f, P, lo, hi):
    s = (f >= lo) & (f < hi)
    return float(np.sum(P[s]))


def tx_specs(tg, xn, xi, tcs, tb0, w0, w1, guard, seg, p, a, tx, eq_taps=(1, 2)):
    """MSK transmitter specs over the segment window [w0, w1] (enabled bits only).
    xn: measured, normalized to ±1. xi: ideal DAC output (ZOH golden codes) on the same grid
    and alignment. tb0: start time of each bit. tcs: clock-sample
    centres; the time-domain errors are taken there, away from the DAC step edges.
    Everything is relative to the ideal DAC output, so it measures what the analog chain
    does to the signal."""
    dt = tg[1] - tg[0]
    Ts, Rb = p.Ts, p.f_s / p.m
    f0, f1, fif = seg.f0(p), seg.f1(p), seg.f_if
    out = {}

    # --- channel response across the MSK main lobe ------------------------------
    # H(f) = Y/X per FFT bin (Hann window over the segment), then a weighted (|X|^2)
    # quadratic fit of log|H| and of the unwrapped phase over the main lobe. Gains and
    # group delays at f0/f1 come from the fit, which is far less noisy than single bins.
    # A pure delay (including any t0 alignment error) only adds a linear phase, so the
    # gain imbalance, the group-delay difference and the phase-linearity error are
    # independent of it.
    s = (tg >= w0) & (tg <= w1)
    win = np.hanning(s.sum())
    Y = np.fft.rfft((xn[s] - xn[s].mean()) * win)
    X = np.fft.rfft((xi[s] - xi[s].mean()) * win)
    f = np.fft.rfftfreq(s.sum(), dt)
    band = (f >= max(fif - 0.75 * Rb, 0.25 * Rb / 4)) & (f <= fif + 0.75 * Rb)
    wgt = np.abs(X[band]) ** 2
    band_idx = np.nonzero(band)[0][wgt > 1e-3 * wgt.max()]
    fb, Hb = f[band_idx], Y[band_idx] / X[band_idx]
    wb = np.abs(X[band_idx])
    u = (fb - fif) / Rb                                     # scaled frequency for conditioning
    k_ref = np.argmax(wb)
    ph = np.unwrap(np.angle(Hb * np.conj(Hb[k_ref])))      # unwrap from the strongest bin
    cph = np.polyfit(u, ph, 2, w=wb)
    cmag = np.polyfit(u, 20 * np.log10(np.abs(Hb)), 2, w=wb)

    def gain_db(fx):
        return float(np.polyval(cmag, (fx - fif) / Rb))

    def gdelay(fx):                                         # -dphi/domega
        return float(-np.polyval(np.polyder(cph), (fx - fif) / Rb) / (2 * np.pi * Rb))

    out["gain0_db"], out["gain1_db"] = gain_db(f0), gain_db(f1)
    out["gain_imb_db"] = out["gain1_db"] - out["gain0_db"]
    out["gd0_ns"], out["gd1_ns"] = gdelay(f0) * 1e9, gdelay(f1) * 1e9
    out["dgd_ns"] = out["gd0_ns"] - out["gd1_ns"]
    out["H_curve"] = (fb, Hb, np.polyval(cmag, u), np.polyval(cph, u))

    # --- phase / magnitude / frequency error vs the ideal (GSM-style) ----------
    # Taken on the clock-sample sequence (one value per clock at the sample centres), so DAC
    # step edges and the record's time-step don't enter. Ideal vs ideal gives exactly 0.
    xs = np.interp(tcs, tg, xn)
    us = np.interp(tcs, tg, xi)
    zsm = analytic(xs - xs.mean(), Ts, p.f_s / 2) * np.exp(-2j * np.pi * fif * tcs)
    zsi = analytic(us - us.mean(), Ts, p.f_s / 2) * np.exp(-2j * np.pi * fif * tcs)
    sel = (tcs >= w0 + guard) & (tcs <= w1 - guard)
    zmc, zic, tq = zsm[sel], zsi[sel], tcs[sel]
    keep = np.abs(zic) > 0.5 * np.median(np.abs(zic))   # skip near-zero envelope (low IF)
    if keep.sum() > 10:
        ratio = zmc[keep] * np.conj(zic[keep]) / np.abs(zic[keep]) ** 2
        ph = np.unwrap(np.angle(ratio))
        tq = tq[keep]
        tt = tq - tq.mean()
        slope, icpt = np.polyfit(tt, ph, 1)
        pe = ph - (slope * tt + icpt)
        out["freq_err_hz"] = slope / (2 * np.pi)
        out["phase_err_rms_deg"] = float(np.degrees(np.sqrt(np.mean(pe ** 2))))
        out["phase_err_peak_deg"] = float(np.degrees(np.max(np.abs(pe))))
        mag = np.abs(ratio) / np.mean(np.abs(ratio))
        out["mag_err_rms_pct"] = float(100 * np.sqrt(np.mean((mag - 1) ** 2)))
        out["pe_trace"] = (tq, np.degrees(pe))
    # deviation: measured vs ideal phase change per bit on the clock-sample sequence (ideal h = 0.5)
    sgn = np.where(tx == 1, 1, -1)
    kb = np.round((tb0 - tcs[0]) / Ts).astype(int)
    inr = (kb >= 0) & (kb + p.m < len(tcs))
    okb = inr & (tb0 >= w0 + guard) & (tb0 + p.m * Ts <= w1 - guard)
    if okb.sum() < 2:                      # very short segment: use the edge bits too
        okb = inr
    dm = np.angle(zsm[kb[okb] + p.m] * np.conj(zsm[kb[okb]]))
    di = np.angle(zsi[kb[okb] + p.m] * np.conj(zsi[kb[okb]]))
    rdev = np.mean(sgn[okb] * dm) / np.mean(sgn[okb] * di) if okb.any() else float("nan")
    out["h_eff"] = 0.5 * rdev
    out["dev_err_pct"] = 100 * (rdev - 1)

    # --- linear vs nonlinear: EVM after a short LS equalizer (FIR on the ideal) -
    os_ = int(round(Ts / dt))
    lags = np.arange(-eq_taps[0] * os_, eq_taps[1] * os_ + 1, max(os_ // 4, 1))
    ii = np.round((tcs[(tcs >= w0) & (tcs <= w1)] - tg[0]) / dt).astype(int)
    ii = ii[(ii + lags.min() >= 0) & (ii + lags.max() < len(xi))]
    A = np.column_stack([xi[ii + L] for L in lags] + [np.ones(len(ii))])
    coef, *_ = np.linalg.lstsq(A, xn[ii], rcond=None)
    res = xn[ii] - A @ coef
    ref_p = np.mean((xi[ii] - xi[ii].mean()) ** 2)
    out["evm_eq_pct"] = float(100 * np.sqrt(np.mean(res ** 2) / ref_p))
    out["sndr_db"] = float(-10 * np.log10(np.mean(res ** 2) / ref_p))

    # --- spectrum ---------------------------------------------------------------
    Pm, Pi = np.abs(Y) ** 2, np.abs(X) ** 2
    out["spec"] = (f, Pm / Pm.max(), Pi / Pi.max())

    def obw(P):
        P = np.where(f < p.f_s / 2, P, 0)     # IF band only (ZOH images are counted below)
        c = np.cumsum(P) / P.sum()
        return f[np.searchsorted(c, 0.995)] - f[np.searchsorted(c, 0.005)]

    out["obw99_mhz"], out["obw99_ideal_mhz"] = obw(Pm) / 1e6, obw(Pi) / 1e6
    lo_m, hi_m = max(fif - 0.75 * Rb, 0), fif + 0.75 * Rb   # MSK main lobe (first nulls)
    main_m, main_i = _band_pow(f, Pm, lo_m, hi_m), _band_pow(f, Pi, lo_m, hi_m)
    fim = p.f_s - fif                                      # first DAC (ZOH) image
    main_m, main_i = main_m + 1e-30, main_i + 1e-30
    out["image_dbc"] = 10 * np.log10(_band_pow(f, Pm, fim - 0.75 * Rb, fim + 0.75 * Rb) / main_m + 1e-30)
    out["image_ideal_dbc"] = 10 * np.log10(_band_pow(f, Pi, fim - 0.75 * Rb, fim + 0.75 * Rb) / main_i + 1e-30)
    for h in (2, 3):
        fh = h * fif
        if fh - 0.75 * Rb >= hi_m and fh + 0.75 * Rb < p.f_s / 2:
            out[f"h{h}_dbc"] = 10 * np.log10(_band_pow(f, Pm, fh - 0.75 * Rb, fh + 0.75 * Rb) / main_m + 1e-30)
            out[f"h{h}_ideal_dbc"] = 10 * np.log10(_band_pow(f, Pi, fh - 0.75 * Rb, fh + 0.75 * Rb) / main_i + 1e-30)
        else:
            out[f"h{h}_dbc"] = out[f"h{h}_ideal_dbc"] = None   # overlaps the main lobe
    # out-of-band: all power outside the main lobe and below f_s/2, measured vs ideal
    oob_m = _band_pow(f, Pm, 0, p.f_s / 2) - main_m
    oob_i = _band_pow(f, Pi, 0, p.f_s / 2) - main_i
    out["oob_dbc"] = 10 * np.log10(max(oob_m, 1e-30) / main_m)
    out["oob_ideal_dbc"] = 10 * np.log10(max(oob_i, 1e-30) / main_i)
    return out


def demod_column(name, t, v, tl, p, a):
    """Align, normalize and decode one column. Returns one Result per IF segment."""
    Ts = p.Ts
    os_ = a.oversample
    dt = Ts / os_
    unit = codes_to_unit(tl.codes, p.n)

    # 1. uniform grid over the record
    ng = int(np.floor((t[-1] - t[0]) / dt)) + 1
    tg, vg = resample(t, v, t[0], dt, ng)
    if a.invert:
        vg = -vg

    if tl.edges is not None:
        # 2-3 (sim): the expected waveform is known in absolute time (code i from clk edge i
        # to edge i+1), so only the analog delay is searched for.
        edges = tl.edges

        def ideal_at(tt, delay):
            i = np.searchsorted(edges, tt - delay, side="right") - 1
            return unit[np.clip(i, 0, len(unit) - 1)]

        if a.delay is not None:
            delay = a.delay
            lags, cc = np.array([0]), np.array([0.0])
        else:
            ref = ideal_at(tg, 0.0)
            # only where output_valid is high: elsewhere the output need not follow the codes
            if tl.valid is not None:
                k = np.searchsorted(edges, tg, side="right") - 1
                mg = (k >= 0) & tl.valid[np.clip(k, 0, len(tl.valid) - 1)]
            else:
                mg = np.ones(len(tg), dtype=bool)
            if mg.sum() < 10 * os_:
                sys.exit(f"{name}: output_valid is high for too short a time to align on")
            L, lags, cc = xcorr_lag(np.where(mg, vg - vg[mg].mean(), 0.0),
                                    np.where(mg, ref - ref[mg].mean(), 0.0),
                                    int(-a.delay_min / dt), int(a.delay_max / dt))
            delay = L * dt
        cs = edges[:-1] + delay                            # cycle start at the output
        ce = edges[1:] + delay
        t0 = cs[0]
        lags_t0 = edges[0]
    else:
        # 2-3 (classic): expected ZOH waveform with cycle 0 at grid index 0; find t0
        ref = np.repeat(unit, os_)
        ref = ref - ref.mean()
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
        cs = t0 + np.arange(len(unit)) * Ts
        ce = cs + Ts
        delay = None
        lags_t0 = t[0]

    # Re-grid so that grid points sit half a step away from the ideal DAC edges.
    # Otherwise a point that lands on an edge of a stepped waveform flips between two
    # codes on a tiny alignment error.
    g0 = cs[0] + (np.ceil((t[0] - cs[0]) / dt) + 0.5) * dt
    ng = int(np.floor((t[-1] - g0) / dt)) + 1
    tg, vg = resample(t, v, g0, dt, ng)
    if a.invert:
        vg = -vg

    # 4. gain/offset fit over the overlap (measured ≈ gain*unit + offset)
    tc = 0.5 * (cs + ce)                                   # sample centres
    inside = (tc >= t[0]) & (tc <= t[-1])
    if tl.valid is not None:
        inside &= tl.valid[:len(tc)]               # fit only where output_valid is high
    vc = np.interp(tc[inside], tg, vg)
    A = np.vstack([unit[inside], np.ones(inside.sum())]).T
    (gain, off), *_ = np.linalg.lstsq(A, vc, rcond=None)
    r2 = 1 - np.sum((vc - A @ [gain, off]) ** 2) / np.sum((vc - vc.mean()) ** 2)
    print(f"{name}: fit v = {gain:.5f} * code + {off:.5f} over {int(inside.sum())} cycles, R^2 = {r2:.4f}")
    if r2 < 0.8:
        print(f"  warning: poor fit; the alignment (delay) is probably wrong. Try --delay-max, "
              f"--delay, or check that output_valid marks where {name} follows the codes")
    xn = (vg - off) / gain                                 # normalized to ±1

    # time spans where output_valid is low (grey in the overview plot)
    invalid_spans = []
    if tl.valid is not None:
        iv = ~tl.valid[:len(cs)]
        d = np.diff(np.concatenate([[0], iv.astype(int), [0]]))
        for a0, a1 in zip(np.nonzero(d == 1)[0], np.nonzero(d == -1)[0]):
            invalid_spans.append((cs[a0], ce[a1 - 1]))

    # ideal DAC output (ZOH golden codes) on the same grid and alignment
    ci = np.clip(np.searchsorted(cs, tg, side="right") - 1, 0, len(unit) - 1)
    xi = unit[ci]

    # 5. analytic signals (mixed down per segment below)
    f_hi = a.f_hi if a.f_hi else p.f_s / 2
    zb = analytic(xn - xn.mean(), dt, f_hi)

    nseg = p.m * os_
    tt = np.arange(nseg) * dt

    def proj(f):
        B = np.column_stack([np.cos(2 * np.pi * f * tt), np.sin(2 * np.pi * f * tt)])
        return B @ np.linalg.pinv(B)

    results = []
    multi = len(tl.segments) > 1 or tl.edges is not None
    for seg in tl.segments:
        label = f"{name} [{seg.label}]" if multi else name
        tb0 = tc[tl.bit_start[seg.bits]]
        tb1 = tb0 + p.m * Ts
        ok = (tb0 - p.m * Ts / 2 >= t[0]) & (tb1 + p.m * Ts / 2 <= t[-1])
        idx = seg.bits[ok]
        if len(idx) < 4:
            print(f"{label}: only {len(idx)} complete bits in the record, skipped")
            continue
        if not np.all(np.diff(idx) == 1):
            sys.exit(f"{label}: decoded bits are not contiguous")
        tb0, tb1 = tc[tl.bit_start[idx]], tc[tl.bit_start[idx]] + p.m * Ts
        tx = tl.bits[idx]
        mix = np.exp(-2j * np.pi * seg.f_if * (tg - t0))
        z = zb * mix
        # Noncoherent detector for a *real* signal: energy of the bit segment after
        # least-squares projection onto span{cos, sin} at f0 or f1. With only
        # f_if*m/f_s carrier cycles per bit the plain complex correlation is biased
        # by the negative-frequency image, the projection is not.
        P0, P1 = proj(seg.f0(p)), proj(seg.f1(p))

        def interp_c(zz, g):
            return np.interp(g, np.arange(ng), zz.real) + 1j * np.interp(g, np.arange(ng), zz.imag)

        def decode(off_s, zz=z):
            """off_s: sampling offset in seconds applied to both bit edges."""
            g0 = (tb0 + off_s - tg[0]) / dt
            g1 = (tb1 + off_s - tg[0]) / dt
            dphi = np.angle(interp_c(zz, g1) * np.conj(interp_c(zz, g0)))
            gi = np.round(g0).astype(int)[:, None] + np.arange(nseg)[None, :]
            gi = np.clip(gi, 0, ng - 1)
            sgm = xn[gi]
            e0 = np.einsum("bi,ij,bj->b", sgm, P0, sgm)
            e1 = np.einsum("bi,ij,bj->b", sgm, P1, sgm)
            ncm = (e1 - e0) / (e1 + e0 + 1e-30)
            tcs = tc[tl.bit_start[idx][:, None] + np.arange(1, p.m + 1)[None, :]] + off_s
            bv = viterbi_msk(np.interp(tcs, tg, xn), int(idx[0] - seg.bits[0]), seg, tl, p)
            return (dphi > 0).astype(int), dphi, (ncm > 0).astype(int), ncm, bv

        bp, dphi, bn, ncm, bv = decode(a.sample_offset * Ts)

        # EVM / SNR at sample centres over this segment's enabled cycles
        c0, c1 = tl.bit_start[idx[0]], tl.bit_start[idx[-1]] + p.m + 1
        mask = np.zeros(len(unit), bool)
        mask[c0:c1] = True
        mask &= inside
        err = np.interp(tc[mask], tg, xn) - unit[mask]
        evm = 100 * np.sqrt(np.mean(err ** 2) / np.mean(unit[mask] ** 2))
        snr = 10 * np.log10(np.mean(unit[mask] ** 2) / np.mean(err ** 2))

        # sampling-offset sweep
        offs = np.arange(-p.m / 2, p.m / 2 + 1e-9, a.sweep_step)
        sw = {"offset_samples": offs, "ber_phase": [], "ber_nc": [], "ber_mlse": [],
              "margin_deg": [], "nc_margin": []}
        sgn = np.where(tx == 1, 1, -1)
        for o in offs:
            b1, d1, b2, n2, b3 = decode(o * Ts)
            sw["ber_mlse"].append(np.mean(b3 != tx))
            sw["ber_phase"].append(np.mean(b1 != tx))
            sw["ber_nc"].append(np.mean(b2 != tx))
            sw["margin_deg"].append(np.degrees(np.min(sgn * d1)))
            sw["nc_margin"].append(np.min(sgn * n2))
        for kk in list(sw):
            sw[kk] = np.asarray(sw[kk])

        pad = 2 * p.m
        tcs = tc[max(c0 - pad, 0):c1 + pad]
        tcs = tcs[(tcs >= tg[0]) & (tcs <= tg[-1])]
        txs = tx_specs(tg, xn, xi, tcs, tb0, tb0[0], tb1[-1], a.tx_guard_bits * p.m * Ts,
                       seg, p, a, tx)
        plot = dict(tg=tg, xn=xn, t0=t0, unit=unit, tc=tc, cs=cs, tb0=tb0, tb1=tb1,
                    lags=lags, cc=cc, dt=dt, t_first=0.0 if delay is not None else lags_t0,
                    delay=delay, invalid_spans=invalid_spans)
        results.append(Result(label, name, seg, t0, gain, off, tx, bp, bn, dphi, ncm, bv,
                              tl.seed_of_bit[idx], evm, snr, sw, txs, plot))
    return results


# ----------------------------------------------------------------------------
# Reporting & plots
# ----------------------------------------------------------------------------


def _rng(sw, key):
    good = sw["offset_samples"][sw[key] == 0]
    return (good.min(), good.max()) if len(good) else None


def report_column(rs, p, valid_edge):
    Ts = p.Ts
    r = rs[0]
    print(f"\n=== {r.col} ===")
    if r.plot["delay"] is not None:
        print(f"  analog delay, clk edge to output (cross-correlation) = {r.plot['delay']*1e9:.3f} ns "
              f"= {r.plot['delay']/Ts:.3f} clock periods")
    else:
        print(f"  t0 (cycle 0 of the stimulus, incl. analog delay) = {r.t0*1e9:.3f} ns "
              f"= {r.t0/Ts:.3f} clock periods from t=0")
    if valid_edge is not None and r.plot["delay"] is None:
        print(f"  output_valid rising edge = {valid_edge*1e9:.3f} ns ; t0 - edge = "
              f"{(r.t0-valid_edge)*1e9:.3f} ns = {(r.t0-valid_edge)/Ts:.3f} cycles")
    print(f"  fit: v = {r.gain:.5f} * y + {r.offset:.5f}   (y in [-1, 1]; "
          f"swing {2*abs(r.gain):.4f} Vpp, mid-code level {r.offset:.4f} V)")
    for r in rs:
        report_segment(r, p)


def report_segment(r, p):
    seg = r.seg
    print(f"\n  --- {seg.label}: f0 {seg.f0(p)/1e6:g} MHz, f1 {seg.f1(p)/1e6:g} MHz, "
          f"{len(r.bits_tx)} bits from {r.plot['tb0'][0]*1e9:.1f} ns ---")
    sgn = np.where(r.bits_tx == 1, 1, -1)
    useeds = np.unique(r.seeds)
    for seed in useeds:
        s = r.seeds == seed
        ep, en = int(np.sum(r.bits_phase[s] != r.bits_tx[s])), int(np.sum(r.bits_nc[s] != r.bits_tx[s]))
        lab = f"seed {seed}: " if r.plot["delay"] is None else ""
        print(f"  {lab}{s.sum()} bits   errors: phase-diff {ep}   noncoherent {en}   "
              f"MLSE {int(np.sum(r.bits_mlse[s] != r.bits_tx[s]))}")
    d = np.degrees(sgn * r.dphi)
    print(f"  phase step toward correct sign: mean {d.mean():.1f}°, min {d.min():.1f}° (ideal 90°)")
    print(f"  noncoherent metric (E1-E0)/(E1+E0) toward correct sign: min {np.min(sgn*r.nc_metric):.3f}")
    for key, lab in (("ber_phase", "phase diff"), ("ber_nc", "noncoherent"), ("ber_mlse", "MLSE")):
        g = _rng(r.sweep, key)
        rng = f"error-free from {g[0]:+.2f} to {g[1]:+.2f}" if g else "no error-free offset"
        print(f"  offset sweep, {lab:11s}: {rng} (bit = {p.m} clocks)")
    x = r.tx
    print(f"  TX: EVM {r.evm_pct:.2f} % (SNR {r.snr_db:.1f} dB) at sample centres; "
          f"after linear EQ {x['evm_eq_pct']:.2f} % (SNDR {x['sndr_db']:.1f} dB)")
    print(f"  TX: tone gain f0 {x['gain0_db']:+.3f} dB, f1 {x['gain1_db']:+.3f} dB -> "
          f"imbalance (f1-f0) {x['gain_imb_db']:+.3f} dB")
    print(f"  TX: group delay f0 {x['gd0_ns']:+.2f} ns, f1 {x['gd1_ns']:+.2f} ns (after the t0 alignment) -> "
          f"difference (f0-f1) {x['dgd_ns']:+.3f} ns")
    if "phase_err_rms_deg" in x:
        print(f"  TX: phase error {x['phase_err_rms_deg']:.2f}° rms, {x['phase_err_peak_deg']:.2f}° peak; "
              f"magnitude error {x['mag_err_rms_pct']:.2f} % rms; frequency error {x['freq_err_hz']:+.0f} Hz")
    print(f"  TX: modulation index h = {x['h_eff']:.4f} (ideal 0.5; deviation error {x['dev_err_pct']:+.2f} %)")

    def hs(k):
        return "n/a (inside main lobe)" if x[k] is None else f"{x[k]:.1f} dBc (ideal DAC {x[k.replace('_dbc', '_ideal_dbc')]:.1f})"
    print(f"  TX: 99% occupied BW {x['obw99_mhz']:.2f} MHz (ideal DAC {x['obw99_ideal_mhz']:.2f}); "
          f"out-of-main-lobe power {x['oob_dbc']:.1f} dBc (ideal DAC {x['oob_ideal_dbc']:.1f})")
    print(f"  TX: DAC image at f_s-f_if {x['image_dbc']:.1f} dBc (ideal ZOH {x['image_ideal_dbc']:.1f}); "
          f"2nd harmonic {hs('h2_dbc')}; 3rd {hs('h3_dbc')}")


def metrics_dict(r, p):
    """Flat per-segment metrics (for --json-out and scripted sweeps)."""
    sgn = np.where(r.bits_tx == 1, 1, -1)
    d = {"column": r.col, "if_select": r.seg.if_code, "f_if_hz": r.seg.f_if, "bits": int(len(r.bits_tx)),
         "segment": r.seg.label, "t0_s": r.t0, "delay_s": r.plot["delay"],
         "gain_v": r.gain, "offset_v": r.offset,
         "err_phase": int(np.sum(r.bits_phase != r.bits_tx)), "err_nc": int(np.sum(r.bits_nc != r.bits_tx)),
         "err_mlse": int(np.sum(r.bits_mlse != r.bits_tx)),
         "phase_step_min_deg": float(np.degrees(np.min(sgn * r.dphi))),
         "nc_metric_min": float(np.min(sgn * r.nc_metric)),
         "evm_pct": r.evm_pct, "snr_db": r.snr_db}
    for key in ("ber_phase", "ber_nc", "ber_mlse"):
        g = _rng(r.sweep, key)
        d[f"win_{key[4:]}"] = [float(g[0]), float(g[1])] if g else None
    for k, v in r.tx.items():
        if k in ("H_curve", "spec", "pe_trace"):
            continue
        d[k] = None if v is None else float(v)
    return d


def summary_table(results, p):
    if len(results) < 2:
        return
    print("\n=== summary ===")
    hdr = (f"{'column':<16}{'IF MHz':>7}{'bits':>6}{'err P/N/M':>11}{'MLSE win':>14}"
           f"{'EVM%':>7}{'EVMeq%':>8}{'dG dB':>8}{'dGD ns':>8}{'PhErr rms':>10}{'h':>8}")
    print(hdr)
    for r in results:
        g = _rng(r.sweep, "ber_mlse")
        win = f"{g[0]:+.2f}..{g[1]:+.2f}" if g else "none"
        e = f"{int(np.sum(r.bits_phase != r.bits_tx))}/{int(np.sum(r.bits_nc != r.bits_tx))}/" \
            f"{int(np.sum(r.bits_mlse != r.bits_tx))}"
        x = r.tx
        print(f"{r.col[:15]:<16}{r.seg.f_if/1e6:>7.2f}{len(r.bits_tx):>6}{e:>11}{win:>14}"
              f"{r.evm_pct:>7.2f}{x['evm_eq_pct']:>8.2f}{x['gain_imb_db']:>8.3f}"
              f"{x['dgd_ns']:>8.2f}{x.get('phase_err_rms_deg', float('nan')):>10.2f}{x['h_eff']:>8.4f}")
    print("  err P/N/M = bit errors for phase-diff / noncoherent / MLSE. MLSE win = error-free sampling "
          "offsets (clocks).\n  dG = gain at f1 relative to f0; dGD = group delay f0 - f1 (both relative to the ideal DAC output).")


def _volts_axis(ax, r):
    """Right-hand axis in volts: the left axis is normalized (v = gain*y + offset)."""
    sec = ax.secondary_yaxis("right", functions=(lambda y: r.gain * y + r.offset,
                                                 lambda v: (v - r.offset) / r.gain))
    sec.set_ylabel(f"{r.col} (V)")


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
    used = set()
    for r in results:
        q = r.plot
        safe = "".join(ch if ch.isalnum() else "_" for ch in r.col).strip("_")
        if r.name != r.col:
            safe = f"{safe}_{r.seg.tag}"
        used.add(safe)

        # --- overlay -------------------------------------------------------
        nb = min(nbits_plot, len(r.bits_tx))
        ta, tb = q["tb0"][0] - 2 * Ts, q["tb1"][nb - 1] + 2 * Ts
        sel = (q["tg"] >= ta) & (q["tg"] <= tb)
        fig, (ax1, ax2) = plt.subplots(2, 1, figsize=(14, 7), sharex=True,
                                       gridspec_kw={"height_ratios": [3, 1]})
        ts = q["cs"]
        s2 = (ts >= ta) & (ts <= tb)
        ax1.step(ts[s2] * 1e6, q["unit"][s2], where="post", color=MUTED, lw=1.2,
                 ls="--", label="golden model codes (ZOH, delayed)")
        ax1.plot(q["tg"][sel] * 1e6, q["xn"][sel], color=BLUE, label=f"{r.name} (normalized)")
        for tt in q["tb0"][:nb]:
            ax1.axvline(tt * 1e6, color="#cccccc", lw=0.8, zorder=0)
        ax1.set_ylabel("normalized amplitude")
        _volts_axis(ax1, r)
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
            dl = q["delay"]
            a3.axvline((dl if dl is not None else r.t0) * 1e9, color=MUTED, ls="--", lw=1)
            a3.set_xlabel(("analog delay" if dl is not None else "t0") + " candidate (ns)")
            a3.set_ylabel("normalized xcorr")
            a3.set_title(f"Alignment: delay = {dl*1e9:.2f} ns" if dl is not None
                         else f"Alignment: t0 = {r.t0*1e9:.2f} ns")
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
        b2.semilogy(sw["offset_samples"], np.maximum(sw["ber_mlse"], fl), color=AQUA,
                    marker="^", ms=4, label="MLSE (Viterbi)")
        b2.set_ylim(fl / 2, 1); b2.set_ylabel(f"BER (0 errors plotted at {fl:.0e})")
        b2.set_xlabel("sampling offset (clock periods)")
        b2.legend(frameon=False)
        fig.tight_layout(); fig.savefig(outdir / f"{safe}_offset_sweep.png", dpi=130)

        # --- transmitter specs: spectrum, tone response, phase error -------
        x = r.tx
        fig, (c1, c2, c3) = plt.subplots(1, 3, figsize=(16, 4.4))
        f, Pm, Pi = x["spec"]
        sel = f <= 1.2 * p.f_s
        c1.plot(f[sel] / 1e6, 10 * np.log10(Pi[sel] + 1e-15), color=MUTED, lw=1, label="ideal DAC (ZOH codes)")
        c1.plot(f[sel] / 1e6, 10 * np.log10(Pm[sel] + 1e-15), color=BLUE, lw=1, label=r.col)
        for fx in (r.seg.f0(p), r.seg.f1(p)):
            c1.axvline(fx / 1e6, color=ORANGE, lw=0.8, ls="--")
        c1.set_ylim(-100, 5); c1.set_xlabel("frequency (MHz)"); c1.set_ylabel("dB (peak = 0)")
        c1.set_title("Spectrum over the segment (Hann)", loc="left"); c1.legend(frameon=False, fontsize=8)
        fH, HH, gfit, pfit = x["H_curve"]
        c2.plot(fH / 1e6, 20 * np.log10(np.abs(HH)), ".", color=BLUE, ms=3, alpha=0.5)
        c2.plot(fH / 1e6, gfit, color=BLUE, label="gain (dB)")
        c2.set_xlabel("frequency (MHz)"); c2.set_ylabel("gain vs ideal DAC (dB)", color=BLUE)
        c2b = c2.twinx()
        gdc = -np.gradient(pfit, 2 * np.pi * fH) * 1e9
        c2b.plot(fH / 1e6, gdc, color=ORANGE, label="group delay (ns)")
        c2b.set_ylabel("group delay (ns, fitted)", color=ORANGE)
        for fx in (r.seg.f0(p), r.seg.f1(p)):
            c2.axvline(fx / 1e6, color=MUTED, lw=0.8, ls="--")
        c2.set_title(f"Tone response: dG {x['gain_imb_db']:+.2f} dB, dGD {x['dgd_ns']:+.2f} ns",
                     loc="left")
        if "pe_trace" in x:
            tp, pe = x["pe_trace"]
            c3.plot(tp * 1e6, pe, color=BLUE, lw=0.8)
            c3.set_title(f"Phase error: {x['phase_err_rms_deg']:.2f}° rms, "
                         f"{x['phase_err_peak_deg']:.2f}° peak", loc="left")
            c3.set_xlabel("time (µs)"); c3.set_ylabel("deg")
        fig.tight_layout(); fig.savefig(outdir / f"{safe}_tx.png", dpi=130)
        print(f"  plots: {outdir}/{safe}_{{overlay,decisions,offset_sweep,tx}}.png")
        plt.close("all")

    # --- whole-record overview per column (one panel per IF segment) -------
    cols = {}
    for r in results:
        cols.setdefault(r.col, []).append(r)
    for col, rs in cols.items():
        if len(rs) < 2:
            continue
        q = rs[0].plot
        fig, ax = plt.subplots(figsize=(max(16, min(40, 0.25 * len(rs) + 14)), 4.2))
        ts = q["cs"]
        ax.step(ts * 1e6, q["unit"], where="post", color=MUTED, lw=0.6, ls="--", label="golden codes")
        ax.plot(q["tg"] * 1e6, q["xn"], color=BLUE, lw=0.6, label=f"{col} (normalized)")
        cols4 = [BLUE, ORANGE, AQUA, "#8e44ad"]
        for i, r in enumerate(rs):
            c = cols4[r.seg.if_code % 4]
            ax.axvspan(r.plot["tb0"][0] * 1e6, r.plot["tb1"][-1] * 1e6, color=c, alpha=0.10, lw=0)
            ax.text(r.plot["tb0"][0] * 1e6, 1.13 + 0.12 * (i % 2), f"{r.seg.f_if/1e6:g}",
                    fontsize=8, color=c)
        from matplotlib.patches import Patch
        codes_seen = sorted({r.seg.if_code for r in rs})
        handles = [Patch(color=cols4[c % 4], alpha=0.3,
                         label=f"if_select={c} ({next(r.seg.f_if for r in rs if r.seg.if_code == c)/1e6:g} MHz)")
                   for c in codes_seen]
        ax.legend(handles=ax.get_legend_handles_labels()[0] + handles, loc="lower right",
                  frameon=False, ncol=2 + len(handles), fontsize=8)
        ax.set_ylim(-1.3, 1.35); ax.set_xlabel("time (µs)")
        _volts_axis(ax, rs[0])
        if rs[0].plot.get("invalid_spans"):
            for a0, a1 in rs[0].plot["invalid_spans"]:
                ax.axvspan(a0 * 1e6, a1 * 1e6, color="#999999", alpha=0.15, lw=0)
        ax.set_title(f"{col}: whole record (shaded: decoded segments, labels: f_if in MHz)", loc="left")
        safe = "".join(ch if ch.isalnum() else "_" for ch in col).strip("_")
        fig.tight_layout(); fig.savefig(outdir / f"{safe}_overview.png", dpi=130)
        print(f"  plot: {outdir}/{safe}_overview.png")
        plt.close("all")
    if show:
        plt.show()


# ----------------------------------------------------------------------------
# CLI
# ----------------------------------------------------------------------------


def out_dig_mismatch(t, data, ci, tl, vdd, p):
    """out_dig is the digital DAC code from the VCD, as a PWL voltage (code/255 * VDD). Read
    it mid-cycle and compare it with the golden model's code for every cycle."""
    mid = 0.5 * (tl.edges[:-1] + tl.edges[1:])
    inside = (mid >= t[0]) & (mid <= t[-1])
    got = np.round(np.interp(mid[inside], t, data[:, ci["out_dig"]]) / vdd * ((1 << p.n) - 1)).astype(int)
    exp = tl.codes[inside]
    return mid[inside], got, exp, np.nonzero(got != exp)[0]


def check_out_dig(t, data, ci, tl, vdd, p):
    if ci.get("out_dig") is None:
        return
    mid, got, exp, bad = out_dig_mismatch(t, data, ci, tl, vdd, p)
    print(f"golden model vs out_dig: {len(exp) - len(bad)} of {len(exp)} cycles match", end="")
    if len(bad):
        i = bad[0]
        print(f"; {len(bad)} differ, first at {mid[i]*1e6:.4f} us "
              f"(out_dig {got[i]}, model {exp[i]})")
        print("  check --model-dir, m/n/k/j, and that the sim used the same RTL as the golden model")
    else:
        print(" (identical)")


def main(argv=None):
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("file", help="ngspice .raw (binary or ASCII), wrdata .txt, or scope .csv")
    ap.add_argument("--raw-plot", default=None,
                    help=".raw with several plots: index or Plotname substring (default: last transient)")
    ap.add_argument("--cols", nargs="+", default=None,
                    help="analog columns to demodulate (names like parax_out or v(parax_out), or indices). "
                         "Default: every column that is not a digital stimulus signal and not constant")
    ap.add_argument("--valid-col", default=None, help="output_valid column (classic mode: reported, and --anchor valid)")
    g = ap.add_argument_group("modulation (match the RTL)")
    g.add_argument("--fs", type=float, default=50e6, help="nominal clock (sim mode uses the clk period)")
    g.add_argument("--m", type=int, default=None,
                   help="samples per symbol (default: found from out_dig, else the golden model's "
                        "ModulationParams default, else 8)")
    g.add_argument("--n", type=int, default=None, help="DAC bits (default: ModulationParams, else 8)")
    g.add_argument("--k", type=int, default=None, help="LUT address bits (default: ModulationParams, else 8)")
    g.add_argument("--j", type=int, default=None, help="extra accumulator bits (default: ModulationParams, else 8)")
    g.add_argument("--model-dir", default=None,
                   help=f"folder with rtl_golden_model.py (default {DEFAULT_MODEL_DIR})")
    g = ap.add_argument_group("sim mode (file has clk, rst_n, enable, data_in, if_select0/1)")
    g.add_argument("--delay", type=float, default=None, help="force the analog delay (s), skips the search")
    g.add_argument("--delay-min", type=float, default=20e-9, help="search the delay from -this (s)")
    g.add_argument("--delay-max", type=float, default=500e-9, help="... to +this (s)")
    g = ap.add_argument_group("classic mode (no clk in the file, e.g. a scope capture)")
    g.add_argument("--if-select", type=int, default=1)
    g.add_argument("--num-bits", type=int, default=1000)
    g.add_argument("--seeds", type=int, nargs="+", default=[20061128, 20261123])
    g.add_argument("--reset-cycles", type=int, default=2)
    g.add_argument("--idle-cycles", type=int, default=1)
    g.add_argument("--gap-cycles", type=int, default=5)
    g.add_argument("--t0", type=float, default=None, help="force time of cycle 0 (s), skips the search")
    g.add_argument("--t0-guess", type=float, default=None, help="centre of the t0 search window (s)")
    g.add_argument("--search", type=float, default=200e-9, help="± search window around --t0-guess (s)")
    g.add_argument("--clock-fit", choices=["auto", "on", "off"], default="auto",
                   help="estimate chip-clock vs capture-timebase error and rescale time "
                        "(auto: only if the drift is significant)")
    g.add_argument("--anchor", choices=["none", "valid"], default="none",
                   help="valid: t0 guess = output_valid rising edge + --valid-offset-cycles")
    g.add_argument("--valid-offset-cycles", type=float, default=0.0)
    g = ap.add_argument_group("receiver")
    g.add_argument("--oversample", type=int, default=16, help="grid points per clock period")
    g.add_argument("--f-hi", type=float, default=None, help="receiver band edge (default fs/2)")
    g.add_argument("--sample-offset", type=float, default=0.0, help="decision offset in clock periods")
    g.add_argument("--sweep-step", type=float, default=0.25, help="offset sweep step (clock periods)")
    g.add_argument("--tx-guard-bits", type=float, default=1.0,
                   help="bits skipped at each end of a segment for the phase-error measurement")
    g.add_argument("--invert", action="store_true", help="flip the waveform sign (not needed for the current chip)")
    g = ap.add_argument_group("output")
    g.add_argument("--plot", action="store_true")
    g.add_argument("--show", action="store_true", help="open plot windows too")
    g.add_argument("--plot-bits", type=int, default=24)
    g.add_argument("--outdir", default="demod_plots")
    g.add_argument("--json-out", default=None, help="write the per-column, per-IF metrics to this JSON file")
    a = ap.parse_args(argv)

    # n, k, j, m: command line, else the golden model's ModulationParams defaults, else 8
    gm, _ = load_golden(a.model_dir)
    try:
        mp_def = gm.ModulationParams()
    except TypeError:
        mp_def = None
    m_given = a.m is not None
    for key in ("n", "k", "j", "m"):
        if getattr(a, key) is None:
            setattr(a, key, int(getattr(mp_def, key, 8) or 8))
    p = DemodParams(n=a.n, k=a.k, j=a.j, m=a.m, f_s=a.fs, if_select=a.if_select, num_bits=a.num_bits,
                    seeds=a.seeds, reset_cycles=a.reset_cycles, idle_cycles=a.idle_cycles,
                    gap_cycles=a.gap_cycles)

    names, data = load_any(a.file, a.raw_plot)
    if names[0].lower() != "time" or len(data) < 2:
        sys.exit(f"{a.file}: first vector is {names[0]!r}, not a transient time axis (try --raw-plot)")
    t = data[:, 0]
    _, keep = np.unique(t, return_index=True)     # ngspice can repeat time points
    data = data[np.sort(keep)]
    t = data[:, 0]

    sim = find_col(names, "clk") is not None
    if sim:
        if not m_given and find_col(names, "out_dig") is not None:
            # pick the m for which the golden model reproduces out_dig
            import contextlib
            import io
            best = None
            for mc in dict.fromkeys([p.m, 16, 8, 32, 4, 64, 2]):
                p.m = mc
                with contextlib.redirect_stdout(io.StringIO()):
                    try:
                        tl_, _, dc_, vdd_ = build_timeline_from_sim(p, t, data, names, a.model_dir)
                    except SystemExit:
                        continue
                nbad = len(out_dig_mismatch(t, data, dc_, tl_, vdd_, p)[3])
                if best is None or nbad < best[1]:
                    best = (mc, nbad)
                if nbad == 0:
                    break
            p.m = best[0]
            print(f"m = {p.m} samples/symbol (the value for which the golden model matches out_dig; "
                  f"set --m to override)")
        else:
            print(f"m = {p.m} samples/symbol ({'--m' if m_given else 'golden model default'})")
        tl, desc, dcols, vdd = build_timeline_from_sim(p, t, data, names, a.model_dir)
        print(f"golden model: {desc}")
        print(f"sim mode: {len(tl.edges) - 1} clk edges, f_s {p.f_s/1e6:.4f} MHz, m {p.m}, "
              f"{len(tl.bits)} bits, {len(tl.segments)} segment(s)")
        check_out_dig(t, data, dcols, tl, vdd, p)
        skip = {i for i in dcols.values() if i is not None}
    else:
        tl, desc = build_timeline(p, a.model_dir)
        print(f"golden model: {desc}")
        print(f"classic mode (no clk column): if_select {p.if_select}, seeds {p.seeds}, "
              f"{len(tl.bits)} bits over {len(tl.codes)} cycles")
        skip = set()
    for seg in tl.segments:
        print(f"  {seg.label}: {len(seg.bits)} bits, f0 {seg.f0(p)/1e6:g} MHz, f1 {seg.f1(p)/1e6:g} MHz")

    vcol = pick_col(names, a.valid_col)
    if a.valid_col is None:
        vcol = find_col(names, "output_valid")
    valid_edge = None
    if vcol is not None:
        vv = data[:, vcol]
        thr = 0.5 * (vv.min() + vv.max())
        up = np.nonzero((vv[:-1] < thr) & (vv[1:] >= thr))[0]
        if len(up):
            i = up[0]
            valid_edge = t[i] + (thr - vv[i]) / (vv[i + 1] - vv[i]) * (t[i + 1] - t[i])
    if a.anchor == "valid" and not sim:
        if valid_edge is None:
            sys.exit("--anchor valid but no output_valid rising edge found")
        a.t0_guess = valid_edge + a.valid_offset_cycles * p.Ts

    if a.cols:
        cols = a.cols
    elif find_col(names, "parax_out") is not None:
        cols = [names[find_col(names, "parax_out")]]
    else:
        supplies = ("vapwr", "vdpwr", "vdd", "vss", "vgnd", "vpwr", "avdd", "dvdd")
        cols = [nm for i, nm in enumerate(names)
                if i != 0 and i != vcol and i not in skip and np.ptp(data[:, i]) > 1e-6
                and nm.lower().removeprefix("v(").rstrip(")") not in supplies]
        print(f"analysing: {' '.join(cols)}")
    results = []
    for c in cols:
        ci = pick_col(names, c)
        tt = t
        if not sim and a.clock_fit != "off":
            scale, jit = estimate_clock(t, data[:, ci], tl, p, a)
            ppm = (scale - 1) * 1e6
            msg = f"{names[ci]}: chip clock vs capture timebase {ppm:+.1f} ppm"
            if jit is not None:
                msg += f" (chunk timing residual {jit*1e12:.0f} ps rms)"
            drift = abs(scale - 1) * (t[-1] - t[0]) / p.Ts     # clock periods over the record
            if a.clock_fit == "on" or (abs(ppm) > 2 and drift > 0.05):
                tt = t[0] + (t - t[0]) / scale      # rescale so the chip clock is nominal
                msg += f"; time axis rescaled (effective f_s = {p.f_s/scale/1e6:.6f} MHz)"
            print(msg)
        rs = demod_column(names[ci], tt, data[:, ci], tl, p, a)
        report_column(rs, p, valid_edge)
        results += rs
    summary_table(results, p)
    if a.json_out:
        import json
        with open(a.json_out, "w") as f:
            json.dump([metrics_dict(r, p) for r in results], f, indent=1)
        print(f"metrics written to {a.json_out}")
    if a.plot or a.show:
        make_plots(results, p, Path(a.outdir), a.plot_bits, a.show)
    return results


if __name__ == "__main__":
    main()
