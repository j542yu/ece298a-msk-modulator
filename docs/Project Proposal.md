# Project Proposal

## Note on accuracy
This, along with the `ECE 298A Proposal Presentation.pdf`, is the original project proposal that was submitted (since this project is completed as part of our ECE298A course). Some sections are no longer relevant (e.g., we removed the receiver section entirely, the timeline changed drastically due to adding in the analog portion).

## Statement of Purpose

We will be creating an MSK modulator with digital to analog conversion, with the ability to change the output frequency to be some fraction of the clock rate.

Modulation and demodulation are the processes of varying properties of periodic waveforms in order to transmit and receive signals in RF. One of these methods is frequency shift keying, where signals are represented by differences in frequency. MSK (Minimum shift keying) is a type of continuous-phase frequency shift keying where the difference in frequency between a 1 and 0 is half the bit rate. MSK is particularly effective in data communications as it can provide relatively efficient spectrum usage, allowing for narrower bandwidth. It also has the property of keeping a constant envelope, enabling power amplifiers to be operated in saturation with high efficiency.

## System Diagram

![block_diagram.png](images/block_diagram.png)

The block diagram also shows attached synchronization marker detection which is copied from what the LongJiang satellite used for frequency and timing estimation in the receiver. Depending on area availability, we may or may not incorporate that in our design.
### Why it works (or rather, should work…)

Via black magic.

Will add more refined explanation, rough explanation in: https://app.notion.com/p/ECE298A-Digital-MSK-Modem-3ddc4d17240b8034a26df282e3ecc70a -->

### References
Receive:

- M. K. Simon and C. C. Wang, "Differential detection of Gaussian MSK in a mobile radio environment," in IEEE Transactions on Vehicular Technology, vol. 33, no. 4, pp. 307-320, Nov. 1984, doi: 10.1109/T-VT.1984.24023.
- M. Wei *et al.*, “Design and flight results of the VHF/UHF communication system of Longjiang lunar microsatellites,” *Nature communications*, vol. 11, no. 1. England, p. 3425, July 09, 2020. doi: 10.1038/s41467-020-17272-8.

Transmit:

- D. Brandon and J. Keip, “Efficient FSK/PSK Modulator Uses Multichannel DDS to Switch at Zero Crossings,” *ADI Analog Dialogue*, Nov. 2010. https://www.analog.com/en/resources/analog-dialogue/articles/fsk-psk-modulator-uses-multichannel-dds.html

## I/O Pin Assignment

| **TT Pins** | **Use** |
| --- | --- |
| ui_in[7:0] | ui_in[0] - Input symbol stream <br> ui_in[1] - Enable <br> Remaining unused|
| uo_out[7:0] | Modulator output |
| uio[7:0] | Unused |
| clk | Clock |
| rst_n | Active-low reset |

## Proposed Specifications
| **Spec** | |
| --- | --- |
| **Symbol rate** | 200 kbps |
| **Clock/Sampling Frequency** | 50 MHz |
| **Modulator Input** | Serial 1 bit binary |
| **Modulator Output** | 8 bit binary |
| **Sample rate** | 8 samples per symbol |
| **Modulator Latency** | 6 clock cycles |
| **Output Waveform Frequency** | 2 MHz |

## Timeline + Division of Work

| **Task** | **Start Date** | **End Date** | **Responsible to** |
| --- | --- | --- | --- |
| Modulator Verilog | Oct 5 | Oct 11 | Gracia |
| DAC Research | Oct 5 | Oct 11 | Judy |
| Modulator Python golden model | Oct 12 | Oct 16 | Gracia |
| DAC Schematic | Oct 12 | Oct 16 | Judy |
| Cocotb Modulator TB | Oct 17 | Oct 23 | Gracia |
| DAC Layout in Magic | Oct 17 | Oct 23 | Judy |
| Debug + Characterize Modulator RTL with TB results | Oct 24 | Nov 22 | Gracia |
| Pass DRC and LVS | Oct 24 | Nov 22 | Judy |
| Parasitic extraction, back annotation, design verification with Open Road | Nov 23 | Nov 26 | Both |
| Refine documentation | Nov 27 | Dec 3 | Both |

![ece298a_course_schedule.png](images/ece298a_course_schedule.png)

Stage 1: Determine feasibility (not necessarily functional but get idea of area usage) - total 1 weeks, buffered to 1.5 weeks

- Synthesize transmit - determine max clock frequency from transmit logic alone

- Create DAC schematic and research structure and layout

Stage 2: Verify functionality - total 2.5 weeks, buffered to 3 weeks

- Python golden model for transmit section - 1 week
- Cocotb test bench to compare Python model output with RTL output - 0.5 week
- Debug RTL to actually meet expected outputs from Python model - 2 weeks
- Layout DAC in magic and pass DRC and LVS - 2 weeks

Stage 3: Parasitic extraction, back annotation, design verification with Open Road

Stage 4: Panic if behind schedule, relax otherwise.
