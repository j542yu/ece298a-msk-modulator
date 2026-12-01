## Statistical Variation Modelling
Note that GF180mcuD PDK does not have support local statistical variation for the ppolyf_u_1k models, so this only takes into account local statistical variation for the MOSFETs, and global statistical variation for all models.

## Results
Monte Carlo (global and local statistical variation), N = 200 runs, Vref = 3.3 V

| Metric (LSB) | Mean | Sigma | Mean+3sigma | Worst run | Spec | Yield (%) |
|---|---|---|---|---|---|---|
| max abs DNL | 0.062 | 0.003 | 0.073 | 0.072 | 0.50 | 100.0 |
| max abs INL best-fit | 0.044 | 0.004 | 0.057 | 0.060 | 1.00 | 100.0 |
| max abs INL endpoint | 0.065 | 0.006 | 0.083 | 0.090 | 1.00 | 100.0 |

Monotonic in 100.0 % of runs.

![Histogram](./mc_all_hist.png)
![DNL INL Graph](./mc_all_dnl_inl.png)
