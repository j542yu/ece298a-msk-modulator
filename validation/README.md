Note: This alongside the script for `msk_demod.py` is mostly written by Claude, as much of how to calculate
these specs is beyond our current knowledge and there was insufficient time before the project deadline
to master it ourselves. This is used as a sanity check since otherwise our way of "verifying" was to visually
see if the analog waveform matches the `out_dig` waveform when simulations were run. Very interesting to read though
and will certainly try to gain a deeper understanding once finals are over!

# msk_demod.py: demodulate the MSK modulator's transient output and check TX specs

Needs Python 3 with numpy and matplotlib, and the RTL golden model:
`rtl_golden_model.py` (with `ModulationParams.py`, `modulate_if.py`, ...) in
`../msk_model_py` relative to `msk_demod.py`, or wherever `--model-dir` points.

## 1. Dump the sim

Save the analog output together with the digital stimulus, for example:

```
write tb_mixed_layout_parax.raw v(parax_out) v(VAPWR) v(rst_n) v(output_valid) v(output_valid_dig) v(analog_test) v(data_in) v(in_sync_dig) v(clk) v(enable) v(out_dig) v(if_sel_dig) v(if_select0) v(if_select1)
```

The script needs `clk`, `rst_n`, `enable` and `data_in`. `if_select0`/`if_select1` give the
IF (both missing means if_select = 0), and `analog_test` lets it follow the ramp. If
`out_dig` is there, it is used as a check (see below). Everything else is ignored, apart from the
analog column(s) to decode. A binary .raw, an ASCII .raw or a wrdata .txt all work. If a .raw
holds several plots, the last transient is used (`--raw-plot` picks another).

## 2. Run

```
python3 msk_demod.py tb_mixed_layout_parax_delay.raw --plot
python3 msk_demod.py tb_mixed_layout_parax_delay.raw --cols parax_out --plot --json-out metrics.json
```

* By default every column that isn't a digital stimulus signal and isn't constant is decoded,
  which here is just `v(parax_out)` (`v(VAPWR)` is constant). `--cols` picks columns by name
  (`parax_out` or `v(parax_out)`) or by index.
* The gain and offset of each column are fitted, so any output range works.
* Plots go to `demod_plots/` (`--outdir`). `--json-out` writes every metric per IF segment.

## 3. How timing works

1. Every `clk` rising edge in the file is found (threshold at half the clk high level). Just
   before each edge (a quarter period earlier), `rst_n`, `enable`, `data_in`, `if_select1:0`
   and `analog_test` are read and fed to the golden model. That gives the expected DAC
   code for every cycle and the `if_sel` in force for every phase step. The model includes
   the input synchronizers, the if_select glitch filter and the output register. The
   script adds the RTL's `analog_test` path, which the golden model leaves out: the phase
   holds and the output shows the ramp. It also clears the output during the cycle in
   which the asynchronous `rst_n` falls.
2. Bits are m-clock groups counted from each rising edge of `enable`. This is how the
   cocotb tests drive `data_in`. A warning is printed if `data_in` changes inside a group.
3. The bits are split into segments, one per IF setting. A new segment starts when
   `if_sel` changes, or after a reset or a ramp. A bit whose phase steps used two IF
   settings (if_select changed during the bit) is skipped. So is a last bit cut short by
   the next test's reset. As a result, any number of cocotb tests back to back work with
   no settings: all four parametrized `msk_golden_model_test` runs, the mid-run if_select
   test, a ramp, and any number of bits.
4. **out_dig check.** `out_dig` (the VCD's T/B code as a PWL) is read in the middle of every
   cycle and compared with the golden model's code. The script prints
   `golden model vs out_dig: N of N cycles match (identical)`, or the first mismatch. This
   confirms the golden model, the stimulus decoding and the bit timing before anything
   analog is looked at.
5. **output_valid gating.** `v(output_valid)` (the circuit's pin; `output_valid_dig` if it
   isn't saved) is read every cycle. A bit is decoded only if output_valid is high for every
   one of its phase steps. The delay search and the gain/offset fit also only use cycles where
   output_valid is high, so a power-up, a reset or a disabled stretch can't skew them. Low
   stretches are greyed out in the overview plot.
6. The analog delay (clk edge to output) is found by cross-correlating the column with the
   expected waveform, searching from −20 ns to +500 ns (`--delay-min`, `--delay-max`,
   or force it with `--delay`). It is printed. The clock period comes from `clk` itself,
   so a 1 ns slip at a cocotb test boundary doesn't matter.
7. The gain and offset of the column are fitted against the codes (`v = gain·y + offset`, y in ±1)
   and printed with R². A poor fit (R² < 0.8) gives a warning, because it means the alignment
   failed. The plots show the normalized waveform on the left axis and volts on the right axis.
8. Each bit's decision points are the centres of its first output sample and of the sample
   m later.

Without a `clk` column (an oscilloscope .csv, see below) the script falls back to
the classic timeline: the cocotb `msk_golden_model_test` stimulus for one IF, with
`--if-select`, `--seeds`, `--num-bits`, `--reset-cycles`, `--idle-cycles` and `--gap-cycles`.
The search for t0 is the same as before (`--t0`, `--t0-guess`/`--search`, `--anchor valid`).

### Parameters

| flag | default | meaning |
|---|---|---|
| `--model-dir` | `../msk_model_py` | folder with `rtl_golden_model.py` |
| `--m` | auto | samples/symbol. Default: the m for which the golden model reproduces `out_dig` (16, 8, 32, 4, ... are tried), else `ModulationParams()`'s default, else 8 |
| `--n --k --j` | from `ModulationParams()` | DAC bits, LUT address bits, extra accumulator bits (8 if the golden model has no default) |
| `--fs` | 50e6 | nominal clock. In sim mode the clk period is used, with a warning if it differs |
| `--delay`, `--delay-min`, `--delay-max` | search −20 to 500 ns | analog delay (sim mode) |
| `--if-select`, `--seeds`, `--num-bits`, ... | 1, cocotb defaults | classic mode only |

## Reading the results

**First, check that the run is valid.** These lines must look right before any other number
means anything:

* `golden model vs out_dig: N of N cycles match (identical)`. Anything else means the
  expected waveform is wrong (wrong m, the wrong golden model, or a different RTL).
* `fit ... R^2` should be above about 0.95. If it's low, the delay alignment failed.
* Bits per segment: 16 or more per IF at the very least, and about 64 for stable
  numbers. Below about 10, the specs are mostly noise.

**Baseline.** Add `--cols parax_out out_dig`. `out_dig` is the ideal DAC, so its rows show
what the digital design and the measurement method give by themselves. The difference
between the two rows is what the DAC, the buffer and the parasitics add.

**Why three demodulators.** They stand for three kinds of real receiver, and each one reacts
to a different impairment. If all three decode correctly, the signal works for any
reasonable receiver. If only one fails, its type points to the cause.

| decoder | what it does | sensitive to |
|---|---|---|
| phase difference | tracks how much the carrier phase turns over each bit (+90° = 1, −90° = 0). This is a discriminator / differential receiver | phase-trajectory errors and delay differences between the tones. It has a built-in limit at low IF (f_if below about 0.75·f_s/m), where it fails even on a perfect signal |
| noncoherent | compares the energy at f0 and at f1 over each bit (FSK-style) | tone gain imbalance, and anything that leaks energy into the wrong tone |
| MLSE (Viterbi) | compares the sampled waveform against every waveform the modulator could produce and picks the most likely bit sequence | amplitude and shape errors. It is the best case, the optimum receiver |

**Pass/fail guide** (sim, per IF):

| quantity | good | look closer if |
|---|---|---|
| errors, noncoherent and MLSE | 0 | any |
| errors, phase diff | 0 (at low IF, compare with out_dig) | more than out_dig shows |
| MLSE / noncoherent error-free offset window | wider than about ±25 % of a bit (±m/4 clocks) | narrower than ±m/8 |
| phase step min (ideal 90°), noncoherent metric min | similar to out_dig, above about 30° / 0.1 | near 0 |
| EVM at sample centres | no fixed limit: it includes the buffer's delay and filtering, so 10 to 15 % can be normal | well above out_dig plus filtering |
| EVM after linear EQ / SNDR | under 3 % / above 30 dB | over 5 % (nonlinearity or settling) |
| tone gain imbalance dG | under 0.5 dB | over 1 dB |
| group-delay difference dGD | well under 1/20 of a bit (16 ns at m = 16) | a sizeable fraction of a bit |
| phase error rms / peak | under 5° / 20° (the GSM limits) | above that |
| magnitude error | a few % | over 10 % |
| h | 0.49 to 0.51 | outside ±2 % |
| frequency error | about 0 (tens of Hz is estimator noise; short segments read higher) | kHz on a long segment |
| OBW, out-of-band power, harmonics | within 1 to 2 dB of the ideal-DAC value | much worse than ideal |
| DAC image at f_s − f_if | lower than the ideal ZOH (the buffer filters it) | not lower |

**Plots**

* `*_overview.png`: the whole record, normalized (left axis) and in volts (right axis),
  over the golden codes. Decoded segments are shaded by IF, and stretches where
  output_valid is low are grey. Check that the blue trace follows the dashed steps
  everywhere.
* `*_overlay.png`: zoom on the first bits of one segment. Top: the measured waveform over
  the expected steps, with grey lines at the bit boundaries. Bottom: the transmitted bits
  (line) and the decoded bits (markers). The markers should sit on the line.
* `*_decisions.png`: histograms of the decision variables. There should be two clusters (tx 0
  and tx 1) well apart and far from the threshold at 0. The right panel is the alignment
  cross-correlation, which should have a single clear peak.
* `*_offset_sweep.png`: moves the sampling point earlier or later by up to half a bit. Top:
  worst-case phase margin. Bottom: BER for each decoder. The flat zero-error region is the
  timing margin, and wider is better.
* `*_tx.png`: left, the spectrum of the output against the ideal DAC (dashed lines at
  f0 and f1). Middle, the response of the analog chain across the band: gain (blue) and group
  delay (orange). A flat gain and a flat delay are ideal. Right, the phase error against the
  ideal over time.

## Bench testing with an oscilloscope

Export the capture as **CSV** and pass it like a sim file:

```
python3 msk_demod.py scope.csv --cols CH1 --valid-col CH2 --plot
```

The script recognizes Keysight, Tektronix (both the new and the old CSV layouts),
Rigol and Siglent CSVs, and plain `time,value` files. Columns are named `CH1`, `CH2`, ...,
or whatever the file's header says, and the script prints the names it found.
`--valid-col` is optional: give it the channel that probes `enable` or a start marker,
and the script reports the trigger-to-cycle-0 offset.

### What the script handles automatically

* **Board clock vs scope timebase.** A crystal that is off by 100 ppm drifts about
  1.6 clocks over the full 2000-bit sequence. The script measures that drift and rescales
  the time axis, then prints the error in ppm and the effective f_s. Without the
  correction the bits still decoded on a 120 ppm test, but EVM read 42 % instead of 2 %.
  `--clock-fit off|on|auto` controls it; with `auto` it rescales only above 2 ppm.
* **Any trigger time or capture window.** The script finds where the capture sits in the
  sequence by cross-correlation. A capture that starts mid-sequence, or only holds part of
  it, works. A test capture of 15 µs (91 bits) decoded with 0 errors.
* **Any probe gain or offset.** Gain and offset are fitted, so a 10× probe and the scope's
  offset setting don't matter.

### What has to match

The MCU that drives `data_in` and `enable` must send the same
sequence as the cocotb test: the same seeds and `numpy.default_rng(seed).integers(0, 2, N)`
bits, m clocks per bit, then the reset, idle and gap cycles. If any of these differ, set
them with the flags (`--seeds`, `--num-bits`, `--reset-cycles`, `--idle-cycles`,
`--gap-cycles`). Anything before the sequence, such as the ramp, is ignored. Set
`--fs` and `--if-select` to match the board's nominal clock and the chip's IF setting.

### Scope settings

| Setting | Value | Why |
|---|---|---|
| Coupling | DC, 1 MΩ, 10× passive probe with a short ground spring (or an active probe) | |
| Bandwidth | 100 MHz or more | The signal sits below f_s/2 = 25 MHz, but the DAC steps reach higher |
| Sample rate | **500 MS/s to 1 GS/s**. 250 MS/s is fine. 100 MS/s still decoded, with noisier timing | 10 to 20 points per clock |
| Record length | full sequence: **≥ 200 kpts at 500 MS/s** (about 330 µs plus margin, e.g. 40 µs/div). Partial captures also work | Check that "auto" memory didn't drop the sample rate |
| Vertical | parax_out swings about 0.55 to 2.75 V. Use about 0.3 V/div with a 1.65 V offset so the trace fills most of the screen without clipping | 8-bit ADC. In the test, 1 V/div still worked, at 2 dB lower SNR |
| Acquisition | Sample/Normal or High-Res. **Not** Peak Detect. Averaging only if the trigger is locked to the pattern start | Peak Detect distorts the waveform |
| Trigger | Single shot, edge on CH2 probing `enable` (or `rst_n`, or a GPIO the driver toggles at start), with the trigger point near the left of the screen | Captures the whole sequence after the start |
| Export | CSV with the **full record (memory), not the screen/display data**. Include CH2 if used | Display exports only hold about 1000 points |
