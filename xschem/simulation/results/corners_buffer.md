# Buffer corners

MOS corners tt, ss, ff, sf, fs (resistors ss/ff with the MOS corner) at 27 °C, VDD = 3.3 V, with the 500 Ω + 5 pF pad load.

## Results

**PASS: every simulated corner meets every hard requirement.**

| Requirement | Limit | Worst | Worst corner | Typical (tt, 27 C, 3.3 V) | Corners passing |
|---|---|---|---|---|---|
| Phase margin | ≥ 45 deg | 72.68 deg | ss_T27_V3.3 | 73.36 deg | 5/5 |
| Output range: max deviation from straight line, 0..VDD in | ≤ 8.63 mV | 0.02 mV | ss_T27_V3.3 | 0.01 mV | 5/5 |
| Slew margin, f_IF/f_s = 0.075 (3.75 MHz) (slower edge / needed) | ≥ 1 × | 1.64 × | ss_T27_V3.3 | 2.13 × | 5/5 |
| Slew margin, f_IF/f_s = 0.1 (5 MHz) (slower edge / needed) | ≥ 1 × | 1.34 × | ss_T27_V3.3 | 1.72 × | 5/5 |
| Slew margin, f_IF/f_s = 0.125 (6.25 MHz) (slower edge / needed) | ≥ 1 × | 1.16 × | ss_T27_V3.3 | 1.46 × | 5/5 |
| Slew margin, f_IF/f_s = 0.15 (7.5 MHz) (slower edge / needed) | ≥ 1 × | 1.03 × | ss_T27_V3.3 | 1.29 × | 5/5 |
| Gain difference between tones, f_IF/f_s = 0.075 (3.75 MHz) | ≤ 1 dB | 0.36 dB | ss_T27_V3.3 | 0.26 dB | 5/5 |
| Gain difference between tones, f_IF/f_s = 0.1 (5 MHz) | ≤ 1 dB | 0.44 dB | ss_T27_V3.3 | 0.33 dB | 5/5 |
| Gain difference between tones, f_IF/f_s = 0.125 (6.25 MHz) | ≤ 1 dB | 0.51 dB | ss_T27_V3.3 | 0.38 dB | 5/5 |
| Gain difference between tones, f_IF/f_s = 0.15 (7.5 MHz) | ≤ 1 dB | 0.55 dB | ss_T27_V3.3 | 0.42 dB | 5/5 |
| Group-delay difference between tones, f_IF/f_s = 0.075 (3.75 MHz) | ≤ 8.89 ns | 1.12 ns | ss_T27_V3.3 | 0.68 ns | 5/5 |
| Group-delay difference between tones, f_IF/f_s = 0.1 (5 MHz) | ≤ 8.89 ns | 1.24 ns | ss_T27_V3.3 | 0.80 ns | 5/5 |
| Group-delay difference between tones, f_IF/f_s = 0.125 (6.25 MHz) | ≤ 8.89 ns | 1.26 ns | ss_T27_V3.3 | 0.86 ns | 5/5 |
| Group-delay difference between tones, f_IF/f_s = 0.15 (7.5 MHz) | ≤ 8.89 ns | 1.20 ns | ss_T27_V3.3 | 0.86 ns | 5/5 |
| Loop gain at the upper tone, f_IF/f_s = 0.075 (3.75 MHz) (soft) | report dB | 21.04 dB | ss_T27_V3.3 | 23.05 dB | — |
| Loop gain at the upper tone, f_IF/f_s = 0.1 (5 MHz) (soft) | report dB | 19.08 dB | ss_T27_V3.3 | 21.01 dB | — |
| Loop gain at the upper tone, f_IF/f_s = 0.125 (6.25 MHz) (soft) | report dB | 17.56 dB | ss_T27_V3.3 | 19.44 dB | — |
| Loop gain at the upper tone, f_IF/f_s = 0.15 (7.5 MHz) (soft) | report dB | 16.33 dB | ss_T27_V3.3 | 18.16 dB | — |
| Output offset (VIN = VDD/2) (soft) | |x| ≤ 20 mV | 8.66 mV | ff_T27_V3.3 | 7.27 mV | 5/5 |
| Static power (soft) | report mW | 3.63 mW | ss_T27_V3.3 | 4.50 mW | — |
| Slew rate, rising (soft) | report V/us | 52.43 V/us | ss_T27_V3.3 | 63.77 V/us | — |
| Slew rate, falling (soft) | report V/us | 121.46 V/us | ss_T27_V3.3 | 127.24 V/us | — |
| Slew needed by a full-scale 8.28125 MHz tone (soft) | report V/us | 46.15 V/us | ff_T27_V3.3 | 49.28 V/us | — |
| Loop crossover fu (soft) | report MHz | 51.87 MHz | ss_T27_V3.3 | 63.48 MHz | — |
| Closed-loop -3 dB bandwidth (soft) | ≥ 8.28 MHz | 11.40 MHz | ss_T27_V3.3 | 13.60 MHz | 5/5 |
| Closed-loop DC gain (soft) | report dB | -4.48 dB | ff_T27_V3.3 | -3.47 dB | — |
| Output at VIN = 0 (soft) | report V | 2.64 V | ff_T27_V3.3 | 2.76 V | — |
| Output at VIN = VDD (soft) | report V | 0.45 V | ss_T27_V3.3 | 0.55 V | — |

Notes on the limits:

- Plans: f_s = 50 MHz, m = 16 (R_b = 3.125 Mb/s), tones at f_IF ± R_b/4: 3.75 MHz → 2.969 / 4.531 MHz; 5 MHz → 4.219 / 5.781 MHz; 6.25 MHz → 5.469 / 7.031 MHz; 7.5 MHz → 6.719 / 8.281 MHz
- Range err: limit = 1 output LSB = (2/3)·VDD/255 (8.6 mV at 3.3 V); a larger error means an op-amp transistor leaves saturation somewhere in the 0.55–2.75 V output range
- Slew margin: needed slew = 2π · f_upper · A_out, where A_out = (VDD/2) · |closed-loop gain at f_upper| is the amplitude a full-scale DAC tone actually reaches at the pad; the slower edge is compared with it
- Δτ: 5° MSK phase error = 5° / (360° · 1.5625 MHz tone spacing) = 8.9 ns
- Offset: soft; |offset| at 3σ for Monte Carlo

### All corners

<details><summary>Table</summary>

| Corner | PM | Range err | SR+ | SR− | SR margin 0.075 | SR margin 0.1 | SR margin 0.125 | SR margin 0.15 | ΔG 0.075 | ΔG 0.1 | ΔG 0.125 | ΔG 0.15 | Δτ 0.075 | Δτ 0.1 | Δτ 0.125 | Δτ 0.15 | Offset | P | Hard fails |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| tt_T27_V3.3 | 73.36 | 0.01 | 63.77 | 127.24 | 2.13 | 1.72 | 1.46 | 1.29 | 0.26 | 0.33 | 0.38 | 0.42 | 0.68 | 0.80 | 0.86 | 0.86 | 7.27 | 4.50 | — |
| ss_T27_V3.3 | 72.68 | 0.02 | 52.43 | 121.46 | 1.64 | 1.34 | 1.16 | 1.03 | 0.36 | 0.44 | 0.51 | 0.55 | 1.12 | 1.24 | 1.26 | 1.20 | 6.28 | 3.63 | — |
| ff_T27_V3.3 | 73.99 | 0.01 | 79.63 | 130.33 | 2.93 | 2.34 | 1.98 | 1.73 | 0.17 | 0.22 | 0.26 | 0.30 | 0.35 | 0.45 | 0.51 | 0.54 | 8.66 | 5.77 | — |
| sf_T27_V3.3 | 72.98 | 0.01 | 65.94 | 127.82 | 2.20 | 1.78 | 1.51 | 1.34 | 0.25 | 0.32 | 0.38 | 0.42 | 0.67 | 0.79 | 0.85 | 0.86 | 7.30 | 4.31 | — |
| fs_T27_V3.3 | 73.71 | 0.01 | 61.60 | 126.59 | 2.05 | 1.66 | 1.42 | 1.25 | 0.26 | 0.33 | 0.38 | 0.43 | 0.69 | 0.81 | 0.86 | 0.87 | 7.33 | 4.02 | — |

</details>

### Loop gain

![Loop gain](corners_buffer_loopgain.png)

### Closed-loop gain and group delay

![Closed-loop gain and group delay](corners_buffer_closedloop.png)

### Large-signal step response

![Large-signal step response](corners_buffer_step.png)

### DC transfer and deviation from a straight line

![DC transfer and deviation from a straight line](corners_buffer_vtc.png)
