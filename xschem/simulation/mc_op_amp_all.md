## Op-amp Monte Carlo (mc_op_amp_all, 200 runs)

| Spec | Mean | Sigma | Min | Max | Mean - 3 sigma | Mean + 3 sigma |
|---|---|---|---|---|---|---|
| Output offset (mV) | -0.01 | 2.43 | -5.76 | 5.93 | -7.31 | 7.29 |
| fu (MHz) | 89.29 | 4.19 | 76.02 | 100.22 | 76.72 | 101.86 |
| PM (deg) | 82.11 | 1.19 | 78.81 | 85.37 | 78.56 | 85.67 |
| T at 5 MHz (dB) | 24.45 | 0.45 | 22.94 | 25.62 | 23.10 | 25.80 |
| Gain margin (dB) | 16.84 | 0.63 | 15.31 | 18.51 | 14.95 | 18.73 |
| DC loop gain (dB) | 80.31 | 0.19 | 79.80 | 80.81 | 79.74 | 80.89 |

- |offset| at 3 sigma = 7.31 mV (limit 20 mV): pass
- min PM = 78.8 deg (limit 45): pass
- min T(5MHz) = 22.9 dB (limit 18): pass

### Monte Carlo histograms

![Monte Carlo histograms](mc_op_amp_all_hist.png)

### Loop gain overlay, all runs

![Loop gain overlay, all runs](mc_op_amp_all_bode.png)
