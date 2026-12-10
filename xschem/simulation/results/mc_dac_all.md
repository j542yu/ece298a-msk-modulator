# DAC Monte Carlo (all)

## Statistical Variation Modelling

Note that the GF180MCU-D PDK does not support local statistical variation for the ppolyf_u_1k models, so this only takes into account local statistical variation for the MOSFETs, and global statistical variation for all models.

## Results

N = 100 runs, mode all, VDD = 3.3 V, DAC + switches + buffer, measured at the pad side of the 500 Ω pad model. LSB is the endpoint LSB of each run; gain error and offset are relative to an ideal output LSB of (2/3)·VDD/256 and to VDD/2 at mid-scale.

| Metric (LSB) | Mean | Sigma | Mean+3sigma | Worst run | Spec | Yield (%) |
|---|---|---|---|---|---|---|
| max abs DNL | 0.903 | 0.073 | 1.121 | 1.044 | 0.50 | 0.0 |
| max abs INL best-fit | 0.850 | 0.063 | 1.041 | 0.984 | 1.00 | 100.0 |
| max abs INL endpoint | 0.840 | 0.070 | 1.048 | 0.985 | 1.00 | 100.0 |

- Monotonic in 100.0 % of runs.
- Gain error: mean 0.253 %, sigma 0.021 %.
- Offset: mean 1.418 LSB, sigma 0.275 LSB.
- Output at code 0 / 255: mean 0.561 V / 2.758 V (output rising with code).
- DNL sigma at segment boundaries 31->32 ... 223->224 (LSB): 0.073 0.071 0.075 0.073 0.074 0.073 0.074.
- Mean DNL sigma at all other steps: 0.014 LSB.
- Worst-DNL run: mc_45 (1.044 LSB at step 63->64).

### DNL and INL, all runs

![DNL and INL, all runs](mc_dac_all_dnl_inl.png)

### Histograms of max DNL and INL

![Histograms of max DNL and INL](mc_dac_all_hist.png)
