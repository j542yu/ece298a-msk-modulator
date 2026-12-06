# Design Document

Our design consists of two parts, the modulator, which is implemented digitally with Verilog, and the digital to analog converter (DAC).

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
In order to test the outputs of the modulator, we developed a python golden model that would simulate the intended behaviour and compare it with the outputs at each step using cocotb.

### Final Specifications:
| **Spec** | |
| --- | --- |
| **Clock/Sampling Frequency** | 50 MHz |
| **Modulator Input** | Serial 1 bit binary |
| **Modulator Output** | 7 bit thermometer code (unary) and 5 bit binary |
| **Sample rate** | 8 samples per symbol |
| **Modulator Latency** | 4 clock cycles |
| **Output Waveform Frequencies** | 0.05, 0.1, 0.15, and 0.2 times clock speed <br> i.e. 2.5 MHz, 5 MHz, 7.5 MHz, 10 MHz |
<!-- | **Symbol rate** | 6.25 Mbps? | -->

## Analog Component (DAC)