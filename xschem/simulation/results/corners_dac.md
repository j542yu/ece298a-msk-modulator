# DAC corners

DC sweep of all 256 codes through the DAC, switches and buffer (tb_analog_top_parax), measured at the pad side of the 500 Ω pad model. MOS corners tt, ss, ff, sf, fs (resistors ss/ff with the MOS corner) at 27 °C, VDD = 3.3 V.

## Results

| Corner | max \|DNL\| (LSB) | at step | max \|INL\| bf (LSB) | max \|INL\| ep (LSB) | Monotonic | LSB (mV) | Gain err (%) | Offset (LSB) | Out @ code 0 (V) | Out @ code 255 (V) | Result |
|---|---|---|---|---|---|---|---|---|---|---|---|
| tt_T27_V3.3 | 0.915 | 63→64 | 0.857 | 0.874 | yes | 8.615 | 0.25 | 1.42 | 0.561 | 2.758 | pass |
| ss_T27_V3.3 | 1.226 | 63→64 | 1.145 | 1.169 | NO | 8.610 | 0.18 | 1.31 | 0.560 | 2.756 | FAIL: DNL, INL, monotonic |
| ff_T27_V3.3 | 0.597 | 31→32 | 0.583 | 0.538 | yes | 8.621 | 0.31 | 1.63 | 0.563 | 2.761 | pass |
| sf_T27_V3.3 | 0.880 | 127→128 | 0.832 | 0.802 | yes | 8.616 | 0.26 | 1.40 | 0.561 | 2.758 | pass |
| fs_T27_V3.3 | 0.916 | 159→160 | 0.865 | 0.847 | yes | 8.616 | 0.25 | 1.47 | 0.562 | 2.759 | pass |

DNL and INL use each corner's own endpoint LSB, so they measure linearity only. Gain error compares that LSB with the ideal (2/3)·VDD/256; offset is the mid-scale output (codes 127 and 128) minus VDD/2, in ideal LSB.

### DNL and INL

![DNL and INL](corners_dac_dnl_inl.png)

### DC transfer

![DC transfer](corners_dac_transfer.png)
