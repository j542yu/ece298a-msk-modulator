# Design Document

Our design is essentially a direct digital synthesizer (DDS), specifically to perform minimum shift keying modulation. For more information, see this [Wikipedia](https://en.wikipedia.org/wiki/Direct_digital_synthesis) page.

It consists of two parts: the modulator (NCO), which is implemented digitally with Verilog, and the digital to analog converter (DAC) with a buffer. 

## Digital Component (MSK Modulator)
### Digital System Block Diagram
![block_diagram_revised.png](block_diagram_revised.png)
Changes from proposal:
- Two stage flip flop synchronizer has been added to inputs to protect against metastability
- Output format has changed to 7 bit thermometer and 5 bit binary to interface with the DAC
- The option to output a ramp waveform was included for testing the DAC

### How it Works
The modulator itself is essentially a numerically controlled oscillator, where:

1. Bit stream decides whether we increment or decrement pi/2 in phase
    1. This is the FTW or frequency tuning word. In MSK, each input bit causes a phase shift of $\pm\frac{\pi}{2}$, depending on if it is a $0$ or $1$. Since our system takes 8 samples per second, each sample causes a phase shift of $\pm\frac{\pi}{16}$. 
2. Use an accumulator to add the change in phase to the current phase
    1. This will overflow but it’s actually harmless since phase will wrap around every 2pi anyways
3. Feed this phase into a look-up table (LUT) to determine the appropriate I, Q value for the sinusoid
    1. In our design we omit the DAC
    2. To reduce the LUT area, we can truncate the output from the accumulator since the bit width of the LUT address directly affects its size

See `msk_model_py/ModulationParams.py` for more details on how the mapping to integer codes was done, and bit widths of the signal between each sub-block.

[talk about how Python model was used to decide the bit widths]
[to add screenshot (with visible legend LOL, not sure how that disappeared) of graph comparing various bit width choices]

#### *Intermediate Frequency*
The output is mixed to some intermediate frequency (IF) instead of baseband. The two reasons for this are:

* Baseband would require outputting I/Q data in order to properly demodulate the signal, which requires 2x the hardware for the DAC. If only the I-part is outputted, the two frequencies resulting from 0 and 1 would appear identical because they would be symmetric about f = 0, and thus the signal cannot be demodulated. Mixing to some higher frequencies allows output signal to have a faster and slower frequency corresponding to 1 and 0 bits. 
*  We cannot directly mix to a very high frequency since the TinyTapeout clock is limited to 50 MHz and we need sufficient samples per symbol to properly construct the sinusoid, so the carrier frequency of the output needs to be much lower. Thus, we define our project scope to output at an intermediate frequency which can than be fed to external ICs for front-end RF amplification

So for every phase shift, there is also an extra offset added on to mix the output to the desired IF, which is calculated using some selectable ratio (through `if_select`) between the intermediate frequency and sampling frequency. Thus, by adjusting the clock frequency, the desired output IF can be achieved.

Since angular frequency is the rate of change of phase, we can calculate the phase offset required to get to the intermediate frequency by multiplying the angular frequency with the sampling period ($2\pi\frac{f_{if}}{f_{s}}$), and then translating that to a 16 bit number to be used in the phase accumulator by multiplying by $\frac{2^{16}}{2\pi}$. See the comments in `verilog/rtl/modulator.v` for more details.

#### *Analog Integration and Testing*
Since the DAC takes in a 7 bit thermometer + 5 bit binary code value, some combinational logic was required to do the conversion. This conversion is clocked with a register at the output to ensure all the output bits change at the same time.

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
| **Modulator Output** | 7 bit thermometer code and 5 bit binary |
| **Sample rate** | 8 samples per symbol |
| **Modulator Latency** | 4 clock cycles |
| **Output Waveform Intermediate Frequencies** | 0.05, 0.1, 0.15, and 0.2 times clock speed <br> i.e., 2.5 MHz, 5 MHz, 7.5 MHz, 10 MHz |
| **Max Symbol Rate** | 6.25 Mbps at 50 MHz clock freq |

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

## Mixed

Simulation of the analog portion, and the mixed signal simulation, is in the `xschem/schematics/mixed/` directory. Since simulating the digital portion with parasitics sigificantly increases the simulation time, the digital portion is represented just compiled Verilog in `tb_mixed_rtl.sch` and by its no parasitics SPICE extraction (slightly more accurate than directly using RTL logic) in `tb_mixed_layout_parax.sch`. The analog portion has parasitics extracted (see `mag/mom_cap/README.md` for notes on the MOM capacitors parasitic extraction).

See `validation/README.md` for how the mixed simulation results are demodulated using a Python model to verify accuracy.

## References:
[to convert to IEEE format later?]
https://en.wikipedia.org/wiki/Direct_digital_synthesis 
https://www.analog.com/en/resources/analog-dialogue/articles/fsk-psk-modulator-uses-multichannel-dds.html
* Talks about using direct digital synthesizer (DDS) for zero-crossing FSK/PSK modulation which isn't directly relevant to us, but it describes how a DDS works which is essentially our digital design
https://www.seas.ucla.edu/brweb/papers/Journals/BRWinter18DAC.pdf
* This is for current-steering DACs which is different than what is used here, but it was helpful for understanding the benefits of thermometer encoding, and balancing the space-error tradeoff by having LSBs be binary encoded and MSBs be thermometer encoded. 
https://iopscience.iop.org/article/10.1088/1742-6596/2810/1/012018/pdf
* This has an example of a R-2R segmented DAC which was copied in our design
* Also talks about charge injection, but they used CMOS switch instead of inverter
https://miscircuitos.com/charge-injection-cancellation/
* Talks about charge injection
https://ez.analog.com/ez-blogs/b/engineerzone-spotlight/posts/dual-injection-done-right-tian-s-loop-gain-method-in-ltspice-part-6-of-7
* Describes use of Tian's method to characterize loop gain and phase margin of amplifier

### Use of AI

#### Buffer
Note that we initially planned for the buffer to be off-chip since we thought we would not have sufficient space on the chip. However, after figuring out layout and mixed simulation for the digital + DAC + switches, we still had a week left and plenty of space on the chip, so a last-minute decision was made to add the buffer. While we did set up the sweeps and test benches, Claude helped us size the transistors due to the time constraint and ECE 240 gave us the background knowledge to understand the theory.

#### Scripts
AI was used to help generate the
