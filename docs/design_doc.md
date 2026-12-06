# Design Document

Our design consists of two parts, the modulator, which is implemented digitally with Verilog, and the digital to analog converter (DAC) with buffer.

## Digital Component (MSK Modulator)
### Final System Block Diagram
![block_diagram_revised.png](block_diagram_revised.png)
Changes from proposal:
- Two stage flip flop synchronizer has been added to inputs to protect against metastability
- Output format has changed to 7 bit thermometer and 5 bit binary
- The option to output a ramp waveform was included for testing the DAC

### How it Works
The modulator itself is essentially a numerically controlled oscillator, creating a waveform based on the input bits.

In minimum shift keying, each input bit causes a phase shift of $\pm\frac{\pi}{2}$, depending on if it is a $0$ or $1$. Since our system takes 8 samples per second, each sample causes a phase shift of $\pm\frac{\pi}{16}$. 

#### *Cosine Lookup Table*
A cosine lookup table was implemented to translate the phases into a sinusoidal waveform.
To convert phases to a value, we divided $2\pi$ by $2^{8}$, allowing for any 8 bit binary number to point to an angle between $0$ and $2\pi$.
During the phase accumulation phase, this is extended to 16 bits, with the extra 8 bits reducing the effect of  cumulative rounding errors.

For the lookup table output, we took the cosines of the input value and translated it to binary by adding $1$ and dividing by $2$ to make the output range $[0, 1]$. We then multiplied this value by $255$ so that we could encode it as an 8 bit binary number.

#### *Intermediate Frequency Offset*
We require the output to be at an intermediate frequency that can be used by other ICs. So at every phase shift, there is also an extra offset added on to transfer the output to the desired frequency, which is calculated using the ratio between the intermediate frequency and sampling frequency.

Since angular frequency can be considered as the rate of change of phase, we can calculate the phase offset required to get to the intermediate frequency by multiplying the angular frequency with the sampling period ($2\pi\frac{f_{intermediate}}{f_{sample}}$), and then translating that to a 16 bit number to be used in the phase accumulator by multiplying by $\frac{2^{16}}{2\pi}$.

The design also includes the ability to select the intermediate frequency as a fraction of the sampling frequency, to give it a bit more flexibility.

#### *Analog Integration and Testing*
Since the DAC takes in a 7 bit thermometer + 5 bit binary code value, some combinational logic was required to do the conversion. This conversion is clocked to ensure all the output bits change at the same time to avoid issues with the DAC output.

In order to test the DAC on its own, the digital component can also output a ramp waveform if the analog testing mode is selected.

#### *Latency*
The final latency is 4 cycles. 2 cycles from the flip flop synchronizer, 1 cycle from the phase accumulator, and 1 cycle from the output conversion.

### Testing and Simulation
In order to test the outputs of the modulator, we developed a Python golden model that would simulate the intended behaviour and compare it with the outputs at each step using cocotb.

### Hardening
To harden the digital RTL with custom pin placements, we edited the repo from [TinyTapeout](https://github.com/TinyTapeout/tt-support-tools) to match our needs. 

See `harden_tools/README.md` for more details.

### Final Specifications:
| **Spec** | |
| --- | --- |
| **Clock/Sampling Frequency** | 50 MHz |
| **Modulator Input** | Serial 1 bit binary |
| **Modulator Output** | 7 bit thermometer code (unary) and 5 bit binary |
| **Sample rate** | 8 samples per symbol |
| **Modulator Latency** | 4 clock cycles |
| **Output Waveform Intermediate Frequencies** | 0.05, 0.1, 0.15, and 0.2 times clock speed <br> i.e. 2.5 MHz, 5 MHz, 7.5 MHz, 10 MHz |
<!-- | **Symbol rate** | 6.25 Mbps? | -->

## Analog Component (DAC)
### DAC
The DAC is segmented: the 5 least significant bits use binary encoding (R-2R), and the upper 3 bits use thermometer encoding (2^3 - 1 = 7 bits) where the number of set bits determine the value (e.g., 000011 corresponds to 2, 1111111 corresponds to 7, etc.). The benefit of thermometer encoding 

A comparison was initially done to see the difference between using full R-2R vs. 6-2 encoding (6 bits binary, 2 bits thermometer) vs. 5-3 encoding. Note that between 6-2 and 5-3, moving that one extra bit to thermometer increases the number of resistors by (2 + 5\*3 + 2*(2^3 - 1)) - (2 + 6\*3 + 2*(2^2 - 1)) = 5 resistors (calculation is from: 2R termination + (# binary bits)\*(2R + 1R) + (2R)*(2^(# therm bits))). Visually, the transient spikes were much higher on the full R-2R implementation, which is expected during a transition where many bits change at once (e.g., 127 -> 128 so 0111111 -> 1000000).

[to add images! frankly we should have kept record of sims better but instead they are stored in the form of screenshots in our Discord messages and I need to hunt it down or recover that sim file from an old commit and re-run it...]

Due to sufficient space available since the GF tiles are larger and analog tiles are 1x2, the 6-3 implementation was chosen.

#### Layout

### DAC switches
The short story:

For simplicity, CMOS inverters were used as switches. The benefits are
* Easier to implement, since I only need one switch per DAC input (one inverter can connect DAC input to GND or VDD) instead of two switches per DAC input (one to connect DAC input to GND, one to connect to VDD)
* No need to worry about charge injection. If only one MOSFET was used as a switch where the drain and source connect the digital block output and DAC input, there is excess charge stored in the gate-to-drain parasitic capacitance that gets released when the switch is off and results in a voltage spike. We would then need to worry about techniques such as dummy tubes, using CMOS to offset the charge, etc. However, with a CMOS inverter, since the digital output is now driving the gate and the DAC input is connected to the drain, there will always be a conducting path between DAC input to VGND or VDD that allows the charge to exit.

The long story:

How we determined we needed DAC switches and how they were sized is detailed in `xschem/simulation/dac_sim.md` (lesson is sim before you believe something to be true :()

[to add images of DAC INL and DNL, MC sim, layout]

#### Requirements
#### Sim Results

### Buffer
The output resistance of the DAC alone is 5.1 kOhm (independent of code, see `dac_sim.md`). To reduce the impact of the load on the DAC due to this large output resistance and the input resistance of the load, a buffer is added in between.

The core of the buffer is a 2-stage CMOS op-amp with Miller compensation. The gm/id method was used to size the resistors (see `tb_gmid_sweep`).

Since the DAC output swings from 0 to 3.3V but that would result in incorrect operating regions for some transistors in the op-amp, the op-amp is wired in an inverting configuration where the transfer function attenuates so that the op-amp output doesn't go wonky near 0 and 3.3V. See `tb_op_amp_dc_follower.sch` for what that wonkiness looks like, and `buffer.sch` for more details on the inverting feedback.

The DC voltage transfer characteristic was verified in `tb_buffer_dc.sch` and the AC loop delay was measured in `tb_buffer_ac.sch`. Tian's method was used in the latter to maintain the correct DC bias while cutting the loop for AC to measure how the signal magnitude and phase changes as it travels through the feedback loop.

#### Requirements


#### Sim Results
[to add images of Bode plots, MC sim, layout]

#### Layout Considerations

#### Use of AI
Note that we initially planned for the buffer to be off-chip since we thought we would not have sufficient space on the chip. However, after figuring out layout and mixed simulation for the digital + DAC + switches, we still had a week left and plenty of space on the chip, so a last-minute decision was made to add the buffer. While we did set up the sweeps and test benches, Claude helped us size the transistors due to the time constraint and ECE 240 gave us the background knowledge to understand the theory.

### Sources:
https://www.seas.ucla.edu/brweb/papers/Journals/BRWinter18DAC.pdf
* This is for current-steering DACs which is different than what is used here, but it was helpful for understanding the benefits of thermometer encoding, and balancing the space-error tradeoff by having LSBs be binary encoded and MSBs be thermometer encoded. 
https://iopscience.iop.org/article/10.1088/1742-6596/2810/1/012018/pdf
* This has an example of a R-2R segmented DAC which was copied in our design
* Also talks about charge injection, but they used CMOS switch instead of inverter
https://miscircuitos.com/charge-injection-cancellation/
* Talks about charge injection

## Mixed

Simulation of the analog portion, and the mixed signal simulation, is in the `xschem/schematics/mixed/` directory. Since simulating the digital portion with parasitics sigificantly increases the simulation time, the digital portion is represented just compiled Verilog in `tb_mixed_rtl.sch` and by its no parasitics SPICE extraction (slightly more accurate than directly using RTL logic) in `tb_mixed_layout_parax.sch`. The analog portion has parasitics extracted (see `mag/mom_cap/README.md` for notes on the MOM capacitors parasitic extraction).

See `validation/README.md` for how the mixed simulation results are demodulated using a Python model to verify accuracy.