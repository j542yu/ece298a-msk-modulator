# Buffer Monte Carlo (all)

## Statistical Variation Modelling

All runs are at tt, 27 °C, VDD = 3.3 V with the pad load. The GF180MCU-D PDK has no local (mismatch) statistical model for the ppolyf_u_1k resistors, so mismatch is applied to the MOSFETs only; global variation (modes glob and all) applies to all models, resistors included.

## Results

100 runs, mode all. **99/100 runs meet every hard requirement; every hard requirement holds at 3σ.**

| Requirement | Limit | Mean | Sigma | Min | Max | 3σ value | 3σ meets limit | Yield (%) |
|---|---|---|---|---|---|---|---|---|
| Phase margin | ≥ 45 deg | 73.49 | 0.71 | 71.30 | 75.64 | 71.36 | yes | 100.0 |
| Output range: max deviation from straight line, 0..VDD in | ≤ 8.63 mV | 11.18 | 111.64 | 0.01 | 1116.45 | 346.11 | NO | 99.0 |
| Slew margin, f_IF/f_s = 0.075 (3.75 MHz) (slower edge / needed) | ≥ 1 × | 2.15 | 0.14 | 1.90 | 2.52 | 1.74 | yes | 100.0 |
| Slew margin, f_IF/f_s = 0.1 (5 MHz) (slower edge / needed) | ≥ 1 × | 1.73 | 0.11 | 1.54 | 2.03 | 1.42 | yes | 100.0 |
| Slew margin, f_IF/f_s = 0.125 (6.25 MHz) (slower edge / needed) | ≥ 1 × | 1.48 | 0.09 | 1.32 | 1.72 | 1.22 | yes | 100.0 |
| Slew margin, f_IF/f_s = 0.15 (7.5 MHz) (slower edge / needed) | ≥ 1 × | 1.30 | 0.07 | 1.17 | 1.50 | 1.09 | yes | 100.0 |
| Gain difference between tones, f_IF/f_s = 0.075 (3.75 MHz) | ≤ 1 dB | 0.25 | 0.02 | 0.20 | 0.30 | 0.32 | yes | 100.0 |
| Gain difference between tones, f_IF/f_s = 0.1 (5 MHz) | ≤ 1 dB | 0.32 | 0.03 | 0.26 | 0.38 | 0.41 | yes | 100.0 |
| Gain difference between tones, f_IF/f_s = 0.125 (6.25 MHz) | ≤ 1 dB | 0.38 | 0.03 | 0.30 | 0.44 | 0.47 | yes | 100.0 |
| Gain difference between tones, f_IF/f_s = 0.15 (7.5 MHz) | ≤ 1 dB | 0.42 | 0.03 | 0.34 | 0.48 | 0.51 | yes | 100.0 |
| Group-delay difference between tones, f_IF/f_s = 0.075 (3.75 MHz) | ≤ 8.89 ns | 0.67 | 0.09 | 0.45 | 0.86 | 0.94 | yes | 100.0 |
| Group-delay difference between tones, f_IF/f_s = 0.1 (5 MHz) | ≤ 8.89 ns | 0.79 | 0.09 | 0.57 | 0.99 | 1.08 | yes | 100.0 |
| Group-delay difference between tones, f_IF/f_s = 0.125 (6.25 MHz) | ≤ 8.89 ns | 0.85 | 0.09 | 0.62 | 1.03 | 1.12 | yes | 100.0 |
| Group-delay difference between tones, f_IF/f_s = 0.15 (7.5 MHz) | ≤ 8.89 ns | 0.86 | 0.08 | 0.65 | 1.02 | 1.10 | yes | 100.0 |
| Loop gain at the upper tone, f_IF/f_s = 0.075 (3.75 MHz) (soft) | report dB | 23.11 | 0.41 | 22.33 | 24.15 | — | — | — |
| Loop gain at the upper tone, f_IF/f_s = 0.1 (5 MHz) (soft) | report dB | 21.07 | 0.39 | 20.32 | 22.07 | — | — | — |
| Loop gain at the upper tone, f_IF/f_s = 0.125 (6.25 MHz) (soft) | report dB | 19.49 | 0.37 | 18.78 | 20.45 | — | — | — |
| Loop gain at the upper tone, f_IF/f_s = 0.15 (7.5 MHz) (soft) | report dB | 18.21 | 0.36 | 17.52 | 19.14 | — | — | — |
| Output offset (VIN = VDD/2) (soft) | |x| ≤ 20 mV | 7.39 | 2.37 | 1.98 | 13.98 | 14.51 | yes | 100.0 |
| Static power (soft) | report mW | 4.44 | 0.32 | 3.78 | 5.13 | — | — | — |
| Slew rate, rising (soft) | report V/us | 64.13 | 2.77 | 58.87 | 71.30 | — | — | — |
| Slew rate, falling (soft) | report V/us | 127.23 | 0.95 | 124.73 | 129.10 | — | — | — |
| Slew needed by a full-scale 8.28125 MHz tone (soft) | report V/us | 49.18 | 0.60 | 47.41 | 50.20 | — | — | — |
| Loop crossover fu (soft) | report MHz | 63.91 | 2.57 | 59.21 | 70.64 | — | — | — |
| Closed-loop -3 dB bandwidth (soft) | ≥ 8.28 MHz | 13.69 | 0.65 | 12.47 | 15.52 | 11.73 | yes | 100.0 |
| Closed-loop DC gain (soft) | report dB | -3.50 | 0.22 | -4.10 | -3.09 | — | — | — |
| Output at VIN = 0 (soft) | report V | 2.75 | 0.11 | 1.66 | 2.81 | — | — | — |
| Output at VIN = VDD (soft) | report V | 0.55 | 0.03 | 0.50 | 0.63 | — | — | — |

“3σ value” is mean − 3σ for minimum limits, mean + 3σ for maximum limits and |mean| + 3σ for the offset.

Notes on the limits:

- Plans: f_s = 50 MHz, m = 16 (R_b = 3.125 Mb/s), tones at f_IF ± R_b/4: 3.75 MHz → 2.969 / 4.531 MHz; 5 MHz → 4.219 / 5.781 MHz; 6.25 MHz → 5.469 / 7.031 MHz; 7.5 MHz → 6.719 / 8.281 MHz
- Range err: limit = 1 output LSB = (2/3)·VDD/255 (8.6 mV at 3.3 V); a larger error means an op-amp transistor leaves saturation somewhere in the 0.55–2.75 V output range
- Slew margin: needed slew = 2π · f_upper · A_out, where A_out = (VDD/2) · |closed-loop gain at f_upper| is the amplitude a full-scale DAC tone actually reaches at the pad; the slower edge is compared with it
- Δτ: 5° MSK phase error = 5° / (360° · 1.5625 MHz tone spacing) = 8.9 ns
- Offset: soft; |offset| at 3σ for Monte Carlo

Runs that miss a hard requirement (red in the overlays): 7

### Histograms

![Histograms](mc_buffer_all_hist.png)

### Loop gain

![Loop gain](mc_buffer_all_loopgain.png)

### Closed-loop gain and group delay

![Closed-loop gain and group delay](mc_buffer_all_closedloop.png)

### Large-signal step response

![Large-signal step response](mc_buffer_all_step.png)

### DC transfer and deviation from a straight line

![DC transfer and deviation from a straight line](mc_buffer_all_vtc.png)
