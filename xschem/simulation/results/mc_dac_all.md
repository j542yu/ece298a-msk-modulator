# DAC Monte Carlo (all)

## Statistical Variation Modelling

Note that the GF180MCU-D PDK does not support local statistical variation for the ppolyf_u_1k models, so this only takes into account local statistical variation for the MOSFETs, and global statistical variation for all models.

## Results

N = 32 runs, mode all, VDD = 3.3 V, DAC + switches + buffer, measured at the pad side of the 500 Ω pad model. LSB is the endpoint LSB of each run; gain error and offset are relative to an ideal output LSB of (2/3)·VDD/256 and to VDD/2 at mid-scale.

| Metric (LSB) | Mean | Sigma | Mean+3sigma | Worst run | Spec | Yield (%) |
|---|---|---|---|---|---|---|
| max abs DNL | 0.880 | 0.067 | 1.081 | 0.967 | 0.50 | 0.0 |
| max abs INL best-fit | 0.830 | 0.057 | 1.001 | 0.912 | 1.00 | 100.0 |
| max abs INL endpoint | 0.816 | 0.063 | 1.004 | 0.904 | 1.00 | 100.0 |

- Monotonic in 100.0 % of runs.
- Gain error: mean 0.259 %, sigma 0.019 %.
- Offset: mean 1.419 LSB, sigma 0.265 LSB.
- Output at code 0 / 255: mean 0.561 V / 2.758 V (output rising with code).
- DNL sigma at segment boundaries 31->32 ... 223->224 (LSB): 0.062 0.065 0.066 0.065 0.072 0.070 0.064.
- Mean DNL sigma at all other steps: 0.013 LSB.
- Worst-DNL run: mc_31 (0.967 LSB at step 127->128).

### DNL and INL, all runs

![DNL and INL, all runs](mc_dac_all_dnl_inl.png)

### Histograms of max DNL and INL

![Histograms of max DNL and INL](mc_dac_all_hist.png)
