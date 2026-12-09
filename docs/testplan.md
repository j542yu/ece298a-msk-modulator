# Test Plan
## Equipment Needed
* Oscilloscope + 10x probe
  * The highest frequency waveform is 8.28 MHz (IF = 7.5 MHz), so the oscilloscope and probe bandwidth should be somewhere above 100 MHz for a comfortable bandwidth margin and ability to capture waveform transitions accurately
* TinyTapeout [demo board](https://github.com/TinyTapeout/tt-demo-pcb)
* USB cable for connecting demo board to computer

## Test
1. Connect the board to computer. From the schematic PDF, it looks like this should be sufficient to provide the 3.3V supply for the board from an LDO. Probe J8.14 to verify that 3.3V is supplied.
2. Use TinyTapeout's [MicroPython firmware](https://github.com/TinyTapeout/tt-micropython-firmware) to select this project (drive `ena`) and drive the digital inputs. An easy way is to re-use the cocotb tests that were used for the RTL + gate-level tests, and also used for the analog stimulus in SPICE, since the output can be directly compared with the SPICE output. 
    * Start with a 10 MHz MHz clock, and increase if the output waveform matches expected, or decrease otherwise. The design was simulated with a 50 MHz clock, but due to timing violates on the ss corner, 50 MHz may not be feasible in real life.
3. View the signals!
    * Using the analog headers (check the datasheet to see which pin maps to `ua[0]` of our project), probe `ua[0]` to view the output waveform with an oscilloscope with a 10x probe. Optionally, supply 1.65 V to the VREF pin using `ua[1]` (see `design_doc.md` under the Buffer section).
    * Using J13.1, probe `uo_out[0]` to also see the `output_valid` signal on the oscilloscope.
    * Would likely also be helpful to probe the input signals to ensure they are being transmitted with correct timing. If there is insufficient time to satisfy setup time from the oscilloscope waveforms, may need to change the cocotb test to have the inputs change on the falling clock edge instead for more time.
4. Optionally, export the oscilloscope data in CSV format. This can then be fed to the scripts in `validation/`, just as the analog SPICE simulation outputs were, to verify that the correct data can be demodulated.