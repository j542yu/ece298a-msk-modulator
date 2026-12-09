# Design Document

Our design is essentially a direct digital synthesizer (DDS), specifically for performing minimum shift keying (MSK) modulation. For more information, see this [Wikipedia](https://en.wikipedia.org/wiki/Direct_digital_synthesis) page.

It consists of two parts: the modulator (NCO), which is implemented digitally with Verilog, and the digital to analog converter (DAC) with a buffer. 

## Digital Logic
### Digital System Block Diagram
![block_diagram_revised.png](images/block_diagram_revised.png)
#### Changes from proposal:
- Two stage flip flop synchronizer has been added to inputs to protect against metastability
- Output format has changed to 7 bit thermometer and 5 bit binary to interface with the DAC
- The option to output a ramp waveform was included for testing the DAC
- Can now output multiple different intermediate frequencies

### How it Works
The modulator itself is a numerically controlled oscillator, where:

1. Bit stream decides whether we increment or decrement pi/2 in phase
    * This is the FTW or frequency tuning word. In MSK, each input bit causes a phase shift of $\pm\frac{\pi}{2}$, depending on if it is a $0$ or $1$. Since our system takes 16 samples per symbol, each sample causes a phase shift of $\pm\frac{\pi}{32}$. 
2. Use an accumulator to add the change in phase to the current phase
    * Due to fixed bit width, this will eventually overflow, but it’s actually harmless since phase will wrap around every ${2\pi}$ anyways
3. Feed this phase (in radians) into a look-up table (LUT) to determine the appropriate cosine value for that phase
    * To reduce the LUT area, we truncate the output from the accumulator since the bit width of the LUT address directly affects its size

### Determining Bit Widths
See `msk_model_py/ModulationParams.py` for more details on how the mapping to integer codes was done, and naming convention of the bit widths of the signal between each sub-block.
* For reference, `k` and `j` refer to bit widths. `k` is the width of the LUT address while `k+j` is the width of the phase vector

* We chose `k=8` more or less through trial and error, by seeing how much area the hardened digital logic takes up. We initially tried with `k=16`, which resulted in a LUT larger than one tile. That's when we played around with `j` instead and realized `k` doesn't make nearly as big of a difference as `j`. Using `k=8` results in the LUT plus wiring taking up about 25% of one tile.

* If `j=0` (meaning the phase accumulator is 8 bits like the LUT - purple line), the waveform deviates quickly from the ideal waveform due to accumulating errors over time; while the overflow is harmless since phase also wraps around, the erorr stems from rounding as we round the phase change to something between 0 to 2^(k+j) - 1, so the lower j is, the higher the rounding error. Similarly, using `j=4` (yellow line) also results in the waveform beginning to deviate, but it occurs later as it takes more time for the error to accumulate. Since increasing `j` only affects the register width for the phase accumulator which is relatively inexpensive, we chose `j=8` which means the phase accumulator is a total of `k + j = 16` bits.

![comparing bit widths](images/comparing_bit_widths.png)

![LUT hardened](images/LUT_hardened.png)

### Intermediate Frequency
The output is mixed to some intermediate frequency (IF) instead of baseband. The two reasons for this are:

* Baseband would require outputting I/Q data in order to properly demodulate the signal, which requires 2x the hardware for the DAC. If only the I-part is outputted, the two frequencies resulting from 0 and 1 would appear identical because they would be symmetric about f = 0, and thus the signal cannot be demodulated. Mixing to some higher frequency allows the output signal to have a slower and faster frequency corresponding to 0 and 1 bits. 
*  We cannot directly mix to a very high frequency since the TinyTapeout clock is limited to 50 MHz and we need sufficient samples per symbol to properly construct the sinusoid, so the carrier frequency of the output needs to be much lower. Thus, we define our project scope to output at an intermediate frequency which can than be fed to external ICs for front-end RF amplification

So for every phase shift, there is also an extra offset added on to mix the output to the desired IF, which is calculated using some selectable ratio (through `if_select`) between the intermediate frequency and sampling frequency. The selectable ratios are 0.075, 0.1, 0.125, and 0.15. The reason a ratio beyond 0.2 was not chosen is because the waveform becomes so fast that there are very few samples / waveform period (assuming `m=8`, or 8 samples / symbol, which was the initial sample rate we used). For example, with a ratio of 0.22, the waveform looks like:

![f_if_f_s = 0.22](images/f_if_f_s_0.22.png)
This is also why we chose to increase the samples per symbol to 16.

Since angular frequency is the rate of change of phase, we can calculate the phase offset required to get to the intermediate frequency by multiplying the angular frequency with the sampling period ($2\pi$*f_if/f_s), and then translating that to a 16 bit number to be used in the phase accumulator by multiplying by $\frac{2^{16}}{2\pi}$. See the comments in `verilog/rtl/modulator.v` for more details.

### Analog Integration and Testing
Since the DAC takes in a 7 bit thermometer + 5 bit binary code value, some combinational logic was required to do the conversion. This conversion is clocked with a register at the output to ensure all the output bits change at the same time. This in theory should prevent intermediate invalid thermometer codes from reaching the DAC due to combinational logic delay. The actual impact of having this register or not has not been verified since a one cycle delay from the extra registers is relatively inexpensive.

In order to test the DAC on its own, the digital component can also output a ramp waveform if the analog testing mode is selected.

### Latency
The final latency is 4 cycles. 2 cycles from the flip flop synchronizer, 1 cycle from the phase accumulator, and 1 cycle from the output conversion. 

When the IF is changed using `if_select`, this change will require 3 cycles to update due to an extra check for glitches. See the comments in `verilog/rtl/modulator.v` for more details.

### RTL and Gate Level Testing
In order to test the outputs of the modulator, we developed a Python golden model that would simulate the intended behaviour and compare it with the outputs at each step using cocotb. This makes verifying much easier when any changes are made to our design (e.g., changing the IF offset added to each phase change). See `msk_model_py/rtl_golden_model` and `verilog/test/golden_model_test.py`.

Gate level testing is also done against the golden model once the gate level netlist is generated. See `harden_tools/Makefile` for what `make gl-test` does.

### Hardening
To harden the digital RTL with custom pin placements, we edited the repo from [TinyTapeout](https://github.com/TinyTapeout/tt-support-tools) to match our needs. 

See `harden_tools/README.md` for more details.

### Final Specifications:
| **Spec** | |
| --- | --- |
| **Clock/Sampling Frequency** | 50 MHz |
| **Sample rate** | 16 samples per symbol |
| **Modulator Input** | Serial 1 bit binary at a frequency of `f_clk`/16 |
| **Digital Output** (interface w/ DAC) | 7 bit thermometer code and 5 bit binary |
| **Modulator Latency** | 4 clock cycles |
| **Output Waveform Intermediate Frequencies** | 0.075, 0.1, 0.125, and 0.15 times clock speed <br> i.e., 3.75 MHz, 5 MHz, 6.25 MHz, 7.5 MHz |
| **Max Symbol Rate** | 6.25 Mbps at 50 MHz clock freq |

### Pinout:
| **TT Pin** | |
| --- | --- |
| `ui_in[7:0]` | `ui_in[0]` - Data <br> `ui_in[1]` - Enable <br> `ui_in[2]` - Analog Test <br> `ui_in[4:3]` - IF Select <br> Remaining Unused |
| `uo_out[7:0]` | `uo_out[0]` - Output Valid <br> Remaining Unused |

## Analog Design 
### DAC
The DAC is a resistive segmented DAC: the 5 least significant bits use binary encoding (R-2R), and the upper 3 bits use thermometer encoding (2^3 - 1 = 7 bits) where the number of set bits determine the value (e.g., 000011 corresponds to 2, 1111111 corresponds to 7, etc.). When many bits change at once, there is a larger transient spike in the DAC response due to transient currents from individual switching elements adding together. By using thermometer encoding for the more significant bits, this transient can be reduced since only 1 bit changes at once in those bits.

Other DAC architectures, such as full R-2R DAC and current-steering DAC, were considered but not chosen. The R-2R offers poorer transient spikes due to more bits changing at once for certain code transitions. The current-steering DAC is beneficial for high frequency applications, but since we are limited to 50 MHz anyways by the TinyTapeout clock, its added complexity was not worth the high frequency gain.

A comparison was initially done to see the difference between using full R-2R vs. 6-2 encoding (6 bits binary, 2 bits thermometer) vs. 5-3 encoding. Between 6-2 and 5-3, moving that one extra bit to thermometer increases the number of resistors by (2 + 5\*3 + 2*(2^3 - 1)) - (2 + 6\*3 + 2*(2^2 - 1)) = 5 resistors (calculation is from: 2R termination + (# binary bits)\*(2R + 1R) + (2R)*(2^(# therm bits))). Visually, the transient spikes were much higher on the full R-2R implementation, which is expected during a transition where many bits change at once (e.g., 127 -> 128 so 0111111 -> 1000000).

<!-- [to add images? frankly we should have kept record of sims better but instead they are stored in the form of screenshots in our Discord messages and I need to hunt it down or recover that sim file from an old commit and re-run it...] -->

Due to sufficient space available since the GF tiles are larger and analog tiles are 1x2, the 6-3 implementation was chosen.

#### Layout

Matching between resistors is critical, since their relative ratios determine the DAC output. Common centroid layout is used where sub-blocks are placed to have a common centroid point, then chained together to form the complete DAC. Dummy resistors were placed at each edge since edge resistors experience different variations compared to non-edge resistors.

![DAC layout brainstorm](<images/DAC_layout_brainstorm.png>)

Initially, we had attempted to have all resistors match a common centroid point in 2D by mimicking what this [student project](https://www.ee.columbia.edu/~kinget/EE6350_S23/Group07Website/ic_layout.html) from Columbia University did, but the wiring for this proved to be very difficult (you can see our failed attempts in this [draw.io](https://drive.google.com/file/d/14vSyg17Dmp3ZsAq45tOeHMutujoWjiB5/view?usp=sharing) diagram LOL). Since the simulation results of the current layout is satisfactory, it is what we have stuck with.

### DAC Switches
#### The short story

For simplicity, CMOS inverters were used as switches. This was chosen for ease of implementation, since we only need one switch per DAC input (one inverter can connect DAC input to GND or VDD) instead of two switches per DAC input (one to connect DAC input to GND, one to connect to VDD). This makes control circuitry easier since the same control signal drives both MOSFETs' gates. Additionally, since an inverting op-amp is used as the buffer (see below), the two negations cancel out.

#### The long story

How we determined we needed DAC switches and how they were sized is detailed in `xschem/simulation/dac_sim.md`. Lesson is simulate before you believe something to be true :( We had blindly believed Matt Venn's R2R DAC's README that R > 10 kOhm would be sufficiently large compared to the MOSFET Ron, and thus we could directly drive the DAC with digital logic, but this was not true.

#### Sim Results
See `xschem/simulation/results/mc_dac_all.md` for the Monte Carlo simulation results over 200 runs. This includes the resistive DAC and CMOS inverter switches, but not the buffer.

### Buffer
The output resistance of the DAC alone is 5.1 kOhm (independent of code, see `dac_sim.md`). To reduce the impact of a load on the DAC due to this large output resistance and the input resistance of the load, a buffer is added in between.

The core of the buffer is a 2-stage CMOS op-amp with Miller compensation. The gm/id method was used to size the transistors (see `tb_gmid_sweep`).

Since the DAC output swings from 0 to 3.3V but that would result in incorrect operating regions for some transistors in the op-amp, the op-amp is wired in an inverting configuration where the transfer function attenuates (G = ~2/3) so that the op-amp transistors remain in saturation even when the input reaches 0 or 3.3V. See `tb_op_amp_dc_follower.sch` for what the VTC looks like when wired as a voltage follower directly, and `buffer.sch` for more details on the inverting feedback.

The DC voltage transfer characteristic was verified in `tb_buffer_dc.sch` and the AC loop delay was measured in `tb_buffer_ac.sch`. Tian's method was used in the latter to maintain the correct DC bias while cutting the loop for AC to measure how the signal magnitude and phase changes as it travels through the feedback loop.

To provide the bias for the buffer, a voltage divider was chosen for simplicity. A bias of 3.3/2 = 1.65V is required since no negative rail is available on TinyTapeout. To balance simplicity and power dissipation, the resistor value is 50 kOhm. 
The static power (idle) is  4.53 mW. [to add info on power dissipation with full scale sinusoid injected.]

[to talk about analog pin usage]

#### Requirements
The main requirement is that the IF waveform does not get distorted. At the highest frequency of 50 MHz with a f_if/f_s ratio of 0.2, the highest sinusoidal frequency is 0.2*50 + 6.25/4 = 11.5625 MHz. Consequently, the hard requirements are
* Slew rate: Since the buffer output range is 0.55 - 2.75 V (so Vpp = 2.2 V), a full scale 11.5625 MHz requires a slew rate >= 80 V/us
* Phase margin: To ensure stability, margin, a general good target is > 60 deg typical, and > 45 deg at every corner and Monte Carlo run
* No output clipping in VTC: achieved (see above explanation)
* Delay difference between tones: <= 5 deg phase error = 5 deg / (360 * 6.25/2) = 4.44 ns time delay
* Gain difference between tones: The two tones should have roughly the same energy so that at the demodulator side, the Eb/N0 for both 0 and 1 bits are roughly equal. Aiming for <1 dB gain difference

[add info on GBW obtained from crossover frequency, significance of phase margin]

#### Sim Results
See `xschem/simulation/results/mc_buffer_all.md`

Summary:
[to add summary table with requirements and what sim + parax specs are]

#### Layout Considerations

Common centroid layout was used for the input differential pair (M1, M2) and the current mirror pair connected to them (M3, M4) to ensure optimal matching. Dummy fingers were also placed at the edges.
For the remaining transistors, common centroid and dummies were not used. Since the most current flows through the second stage (common source), the VOUT node has a much thicker wire compared to the remaining connections.

## Mixed

Simulation of the analog portion, and the mixed signal simulation, is in the `xschem/schematics/mixed/` directory. Since simulating the digital portion with parasitics sigificantly increases the simulation time, the digital portion is represented just compiled Verilog in `tb_mixed_rtl.sch` and by its no parasitics SPICE extraction (slightly more accurate than directly using RTL logic) in `tb_mixed_layout_parax.sch`. There's no visible difference between the two in the simulation result waveform. The analog portion has parasitics extracted (see `mag/mom_cap/README.md` for notes on the MOM capacitors parasitic extraction).

The stimulus for the digital logic is obtained by converting the VCD waveforms of the tests into PWL. See `xschem/simulation/stimuli/`.

Simulation screenshot from `tb_mixed_rtl.sch` for f_if/f_s = 5 MHz, with the ramp preceding modulated data: (Note `out` is the digital output so it can be overlayed with the analog waveform)

![tb_mixed_rtl sim screenshot](../xschem/simulation/results/tb_mixed_rtl.png)

[to add sim data for other f_if/f_s configs]

See `validation/README.md` for how the mixed simulation results are demodulated using a Python model to verify accuracy.

### Layout Considerations
Wide power planes (with slotting according to GF180mcuD rules) were used to ensure minimal resistance and maximum capacitance between power and ground.
Analog and digital receive separate powers (VAPWR and VDPWR) to reduce digital noise injecting into the analog circuitry. These two are tied together to 3.3V somewhere off-chip (as determined by TinyTapeout).

## References:
[to convert to IEEE format later?]

https://en.wikipedia.org/wiki/Direct_digital_synthesis 

https://www.analog.com/en/resources/analog-dialogue/articles/fsk-psk-modulator-uses-multichannel-dds.html
* Talks about using direct digital synthesizer (DDS) for zero-crossing FSK/PSK modulation which isn't directly relevant to us, but it describes how a DDS works which is essentially our digital design

https://www.seas.ucla.edu/brweb/papers/Journals/BRWinter18DAC.pdf
* This is for current-steering DACs which is different than what is used here, but it was helpful for understanding the benefits of thermometer encoding, and balancing the space-error tradeoff by having LSBs be binary encoded and MSBs be thermometer encoded. 

https://epub.jku.at/download/pdf/12621760.pdf
* Again, this focuses on current-steering DAC, but section 1.2.2 was a helpful overview of different DAC architectures

https://iopscience.iop.org/article/10.1088/1742-6596/2810/1/012018/pdf
* This has an example of a R-2R segmented DAC which was copied in our design

https://ez.analog.com/adiacademy/video-annex/m/videos/3559
* This talks about the concept of loop gain and how to interpret the Bode plot for it to determine stability. This series in general was very helpful :)

https://ez.analog.com/ez-blogs/b/engineerzone-spotlight/posts/dual-injection-done-right-tian-s-loop-gain-method-in-ltspice-part-6-of-7
* Describes use of Tian's method to characterize loop gain and phase margin of amplifier

https://www.rfwireless-world.com/tutorials/gsm-measurements-mobile-stations-ue-3gpp-conformance-tests
* Talks about GSM transmitter specs which is relevant since GSM uses GMSK - in particular, the 5 deg RMS phase error limit is also applied to our buffer specs

https://sengpielaudio.com/calculator-timedelayphase.htm
* Provides formulas for relating phase to time shift and frequency

### Use of AI

#### Buffer
We initially planned for the buffer to be off-chip since we thought we would not have sufficient space on the chip. However, after figuring out layout and mixed simulation for the digital + DAC + switches, we still had a week left and plenty of space on the chip, so a last-minute decision was made to add the buffer. While we did set up the sweeps and test benches ourselves, Claude helped us size the transistors due to the time constraint and ECE 240 gave us the background knowledge to understand the theory.

#### Scripts
AI was used to generate the scripts for the corners + Monte Carlo simulations, and corresponding plots. Additionally, AI was used to generate the MSK demodulation script that validates the mixed signal behaviour can be correctly demodulated.
There was some AI support in generating the Python golden model, in particular with generating the ideal MSK waveform and overlaying different waveforms to compare the effect of changing bit widths, but the specs and design decisions were determined by us.

[where did the corners scripts go how did they disappear after I cleaned up the files lol?? Need to get those back]

AI was not used to write the Verilog RTL :)
