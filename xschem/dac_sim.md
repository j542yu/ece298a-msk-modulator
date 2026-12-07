# Driving the DAC + Simulating Ron

## Test Bench
To obtain the value of Ron, an ideal current source is placed at the output of the switch (inverter).

Ron increases as current through the MOSFET increases since it moves from triode towards saturation, where the slope (I/V) decreases thus resistance (V/I) increases.

T0 sets the worst-case PMOS current since there is a scenario where only T0 is high and all other bits are low (decimal 32 == 0b00100000). Thus, Vout = 32/256 * 3.3 = 0.41 V => current = (3.3 - 0.41) / 40k = 72 uA. We subtract Vout from 3.3V since this is a PMOS so VDS = VDD - Vout.

T6 sets the worst-case NMOS current since there is a scenario where only T6 is low and all other bits are high (decimal 223 == 0b11011111). Thus, Vout = 223/256 * 3.3 = 2.87 V => current = 2.87 V / 40k = 72 uA.

Therefore, the value of the current source is swept from 0 uA to 80 uA in 5 uA steps.

The resistance is then Vout / 80 uA.

## Calculating INL and DNL

See comments in `./simulation/dnl_inl.py` for usage. The outputs are:

| Column	| Meaning | 
|-----|-------------------|
| LSB mV	| Measured step size. Ideal is 3.3/256 = 12.89 mV |
| off LSB	| Output at code 0, in LSB. Ideal is 0 |
| gain %	| Measured LSB vs ideal. Ideal is 0% |
| abs DNL	| Largest step error, in LSB |
| @code	| Lower code of that worst step, so 31 means the 31->32 step |
| abs INL ep	| Largest deviation from the endpoint line |
| abs INL bf	| Largest deviation from the best-fit line, which is the usual quoted INL |
| mono	| yes if the output never steps down |

## Directly driving DAC with digital logic
If the DAC is directly driven by the digital logic, we can simulate the Ron of the transistors. From the extracted spice of the .mag file of the hardened digital logic, we can see that the DAC bits are being driven by [`gf180mcu_fd_sc_mcu7t5v0__dffrnq_2`](https://gf180mcu-pdk.readthedocs.io/en/latest/digital/standard_cells/gf180mcu_fd_sc_mcu7t5v0/cells/dffrnq/gf180mcu_fd_sc_mcu7t5v0__dffrnq_2.html).

See embedded link above for the schematic. The SPICE is copied below from `gf180mcuD/libs.ref/gf180mcu_fd_sc_mcu7t5v0.spice`

```
* Copyright 2022 GlobalFoundries PDK Authors
*
* Licensed under the Apache License, Version 2.0 (the "License");
* you may not use this file except in compliance with the License.
* You may obtain a copy of the License at
*
*      http://www.apache.org/licenses/LICENSE-2.0
*
* Unless required by applicable law or agreed to in writing, software
* distributed under the License is distributed on an "AS IS" BASIS,
* WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
* See the License for the specific language governing permissions and
* limitations under the License.

.SUBCKT gf180mcu_fd_sc_mcu7t5v0__dffrnq_2 D RN CLK Q VDD VNW VPW VSS
X_tn10 ncki CLK VSS VPW nfet_05v0 W=4.05e-07 L=6e-07
X_tn13 cki ncki VSS VPW nfet_05v0 W=4.05e-07 L=6e-07
X_tn11 net10 D VSS VPW nfet_05v0 W=3.6e-07 L=6e-07
X_tn15 net10 ncki net1 VPW nfet_05v0 W=3.6e-07 L=6e-07
X_tn14 net1 cki net15 VPW nfet_05v0 W=3.6e-07 L=6e-07
X_tn8 net12 net2 net15 VPW nfet_05v0 W=3.6e-07 L=6e-07
X_tn9 VSS RN net12 VPW nfet_05v0 W=3.6e-07 L=6e-07
X_tn18 VSS net1 net2 VPW nfet_05v0 W=3.6e-07 L=6e-07
X_tn0 net8 cki net2 VPW nfet_05v0 W=3.6e-07 L=6e-07
X_tn1 net11 ncki net8 VPW nfet_05v0 W=3.6e-07 L=6e-07
X_tn12 net11 net4 VSS VPW nfet_05v0 W=3.6e-07 L=6e-07
X_tn5 net0 RN VSS VPW nfet_05v0 W=3.6e-07 L=6e-07
X_tn4 net4 net8 net0 VPW nfet_05v0 W=8.15e-07 L=6e-07
X_tn3_15 Q net4 VSS VPW nfet_05v0 W=8.15e-07 L=6e-07
X_tn3 Q net4 VSS VPW nfet_05v0 W=8.15e-07 L=6e-07
X_tp8 ncki CLK VDD VNW pfet_05v0 W=8.65e-07 L=5e-07
X_tp11 cki ncki VDD VNW pfet_05v0 W=8.65e-07 L=5e-07
X_tp9 VDD D net10 VNW pfet_05v0 W=7.8e-07 L=5e-07
X_tp15 net1 cki net10 VNW pfet_05v0 W=7.8e-07 L=5e-07
X_tp7 net9 ncki net1 VNW pfet_05v0 W=7.8e-07 L=5e-07
X_tp6 VDD net2 net9 VNW pfet_05v0 W=7.8e-07 L=5e-07
X_tp12 net9 RN VDD VNW pfet_05v0 W=7.8e-07 L=5e-07
X_tp18 VDD net1 net2 VNW pfet_05v0 W=5.05e-07 L=5e-07
X_tp2 net2 ncki net8 VNW pfet_05v0 W=5.05e-07 L=5e-07
X_tp3 net8 cki net11 VNW pfet_05v0 W=5.05e-07 L=5e-07
X_tp10 net11 net4 VDD VNW pfet_05v0 W=5.05e-07 L=5e-07
X_tp5 net4 RN VDD VNW pfet_05v0 W=1.215e-06 L=5e-07
X_tp4 VDD net8 net4 VNW pfet_05v0 W=1.215e-06 L=5e-07
X_tp1_13 Q net4 VDD VNW pfet_05v0 W=1.215e-06 L=5e-07
X_tp1 Q net4 VDD VNW pfet_05v0 W=1.215e-06 L=5e-07
.ENDS
```

The output `Q` is driven by an inverter (connected to net4). Since at steady state net4 will sit at a rail, this output inverter is what determines the Ron that the DAC sees. To simulate just that, the following SPICE block is used:

```
* output stage of gf180mcu_fd_sc_mcu7t5v0__dffrnq_2 (Q = NOT in)
.subckt dff_outstage in out vdd vss
X_n1 out in vss vss nfet_05v0 W=8.15e-07 L=6e-07
X_n2 out in vss vss nfet_05v0 W=8.15e-07 L=6e-07
X_p1 out in vdd vdd pfet_05v0 W=1.215e-06 L=5e-07
X_p2 out in vdd vdd pfet_05v0 W=1.215e-06 L=5e-07
.ends
```

### Result
See `./simulation/tb_dff_outstage_ron.sch` (assuming `.` refers to the xschem folder since that's where this md file is placed). Running this writes the results into `./simulation/dac_dff_outstage_ron_sweep.txt`.

The Ron is way too high :( Cannot directly drive DAC with digital logic!
```
Gate low (PMOS): 4005.06 ohm
Gate high (NMOS): 1505.18 ohm
```

Can also run simulation in `tb_dac_ron.sch` then feed the output to `./simulation/dnl_inl.py` by running `python3 dnl_inl.py dac_dc_parax.txt` in `./simulation/`. This yields:

```
file                          LSB mV  off LSB  gain %  |DNL| @code |INL|ep |INL|bf mono
dac_dc_parax.txt              12.878    0.000  -0.097  1.735    31   3.939   2.746 NO
```

Clearly, the DNL of 1.735 LSB is too large.

## Driving DAC with Analog Switches (CMOS Inverter)
Due to time constraints (I may or may not be implementing this one week before the TT deadline due to blindly believing Ron would be sufficiently low from Matt Venn's GF R2R DAC README.md only to actually simulate Ron out of curiosity and realize it's too high...), a simple CMOS inverter is used as an analog switch to drive the DAC. The digital logic is therefore modified to output inverted logic.

### Sizing the switches
`./tb_switch.sch` is the testbench used to sweep a range of widths while keeping length at 0.7 um to determine what transistor sizes yield low enough Ron. As an estimate, since each leg of the DAC is 40 kOhm, the goal is for Ron to be less than 1% * 40k = 400 Ohm.

Length is fixed at 0.7 um because that was the lowest I could make length without Magic complaining that the metal1 gate contacts are too close together.

### Results
See `./simulation/tb_switch.sch` which outputs the sweep results into `./simulation/dac_switch_inv_ron_sweep.txt`. 

This gives: 
```
W  Ron(chord)
Wp = 16u   chord = 595.181 ohm
Wp = 24u   chord = 396.01 ohm
Wp = 32u   chord = 296.72 ohm
Wp = 48u   chord = 197.624 ohm
Wp = 56u   chord = 169.346 ohm
Wp = 64u   chord = 148.148 ohm
Wn = 4u   chord = 728.685 ohm
Wn = 8u   chord = 356.028 ohm
Wn = 16u   chord = 175.941 ohm
Wn = 20u   chord = 140.557 ohm
```

For W_pfet = 24 um and W_nfet = 8 um, running `python3 dnl_inl.py dac_dc_parax_switch.txt` in `./simulation/` gives:

```
file                          LSB mV  off LSB  gain %  |DNL| @code |INL|ep |INL|bf mono
dac_dc_parax_switch.txt       12.888    0.000  -0.021  0.397    31   0.367   0.254 yes
```

DNL of 0.4 LSB is much more acceptable.

If we choose W_pfet = 56 um and W_nfet = 16 um, this gives:
```
file                          LSB mV  off LSB  gain %  |DNL| @code |INL|ep |INL|bf mono
dac_dc_parax_switch.txt       12.890    0.000  -0.009  0.178   191   0.158   0.102 yes
```

To account for each leg being weighted differently in the R-2R section, b4 uses 56u / 16u, b3 uses 28u / 8u, and b2-b0 use 14u / 4u. All of the thermometer bit sections use 56u / 16u. (The sizes refer to W_pfet / W_nfet, not W / L).

```
file                          LSB mV  off LSB  gain %  |DNL| @code |INL|ep |INL|bf mono
dac_dc_parax_switch.txt       12.888    0.000  -0.021  0.112   191   0.118   0.083 yes
```
