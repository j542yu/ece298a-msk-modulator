# Design Document

## Digital Component (MSK Modulator)
### Final System Block Diagram
![block_diagram_revised.png](block_diagram_revised.png)
Changes from proposal:
- Flip flop synchronizer on inputs to protect against metastability
- DAC uses 5 bits binary code and 7 bits thermometer code
- Added a ramp output to test DAC with

### How it Works

### Testing With cocotb

### Final Specifications:
| **Spec** | |
| --- | --- |
| **Symbol rate** | 6.25 Mbps? |
| **Clock/Sampling Frequency** | 50 MHz |
| **Modulator Input** | Serial 1 bit binary |
| **Modulator Output** | 7 bit thermometer code (unary) and 5 bit binary |
| **Sample rate** | 8 samples per symbol |
| **Modulator Latency** | 4 clock cycles |

## Analog Component (DAC)