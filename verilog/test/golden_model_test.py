# SPDX-FileCopyrightText: © 2026 Gracia Xia, Judy Yu
# SPDX-License-Identifier: Apache-2.0

# Python golden model
import sys
from pathlib import Path

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer, ClockCycles

sys.path.append(str(Path(__file__).resolve().parent.parent.parent / "python_experiments"))

from rtl_golden_model import *

def get_dut_output(dut):
    return (int(dut.T.value) << 5) | int(dut.B.value)

def encode_5_3(cos_code):
    cos_out_7_5 = cos_code >> 5

    T = (
        ((cos_out_7_5 >= 7) << 6) |
        ((cos_out_7_5 >= 6) << 5) |
        ((cos_out_7_5 >= 5) << 4) |
        ((cos_out_7_5 >= 4) << 3) |
        ((cos_out_7_5 >= 3) << 2) |
        ((cos_out_7_5 >= 2) << 1) |
        (cos_out_7_5 >= 1)
    )

    B = cos_code & 0b11111

    return (T << 5) | B

async def step(dut, model, enable, sample, if_select, rst_n=1):
    # Drive inputs before the rising edge
    dut.enable.value = int(enable)
    dut.data_in.value = int(sample)
    dut.rst_n.value = rst_n
    dut.analog_test.value = 0
    dut.if_select.value = if_select

    await RisingEdge(dut.clk)

    # Advance the reference model using the same inputs
    model.tick(enable, sample, rst_n)

    # Get expected output
    expected_cos = model.get_output()
    assert 0 <= expected_cos <= 0xFF
    expected = encode_5_3(expected_cos)

    # Allow combinational logic to settle
    await Timer(1, unit="ns")

    # Get actual output
    actual = get_dut_output(dut)

    assert actual == (expected) & 0b111111111111, (
        f"Mismatch!\n"
        f"Reset: {rst_n}\n"
        f"Input: {sample}\n"
        f"Enable: {enable}\n"
        f"Phase: {model.phase:#06x}\n"
        f"Expected cosine: {expected_cos:#04x}\n"
        f"Expected output: {expected:#05x}\n"
        f"Actual output: {actual:#05x}"
    )

@cocotb.test()
async def msk_golden_model_test(dut):
    params = ModulationParams(
        n=8,
        k=8,
        j=8,
        m=8,

        # For IF/sample_freq = 0.1
        f_s=50_000_000,
        f_if=5_000_000,

        seed=20061128,
    )

    dut._log.info(f"Starting Golden Model Test for: \n"
                  f"    IF (f_if) == {params.f_if/1e6} MHz\n"
                  f"    Sampling freq (f_s) == {params.f_s/1e6} MHz\n"
                  f"    LUT output width == {params.n} bits\n"
                  f"    LUT input (address) width == {params.k} bits\n"
                  f"    Accumulator width == {params.k} + {params.j} bits\n"
                  f"    Samples / symbol == {params.m}\n"
                  f"    f_if/f_s == {params.f_if/params.f_s}\n"
                  f"    Seed for pseudorandom input bit stream: {params.seed}\n"
                  )
    
    ratio = params.f_if/params.f_s
    if_select = 0
    if (ratio == 0.2):
        if_select = 3
    elif (ratio == 0.15):
        if_select = 2
    elif (ratio == 0.1):
        if_select = 1

    model = MSKGoldenModel(params)

    dut._log.info(f"Setting clock period to 1/f_s == {1/(params.f_s/1e9)} ns")
    # Set the clock period to correspond with f_s
    clock = Clock(dut.clk, 1/(params.f_s/1e9), unit="ns")
    cocotb.start_soon(clock.start())

    dut._log.info("Resetting Golden Model")
    model.reset()

    dut._log.info("Resetting DUT")
    # Wait 2 samples (arbitrary value)
    for _ in range(2):
        await step(dut, model, 0, 0, if_select, rst_n=0)

    # Release reset, but keep modulator disabled
    await step(dut, model, 0, 0, if_select, rst_n=0)

    dut._log.info("Generating Test Data for DUT and Golden Model")
    # Generate test data
    symbols = generate_symbols(
        params.num_bits,
        params.seed
    )

    dut._log.info("Comparing DUT to Golden Model for each symbol")
    # Transmit each symbol for m clock cycles
    for symbol in symbols:
        # m samples per symbol so need m steps
        for _ in range(params.m):
            await step(
                dut,
                model,
                enable=1,
                sample=int(symbol),
                if_select=if_select
            )

    dut._log.info("Disabling modulator to verify phase resets")
    for _ in range(5):
        await step(dut, model, 0, 0, if_select, rst_n=0)

    dut._log.info("Re-enabling modulator with new input")
    params.seed=20261123
    symbols = generate_symbols(
        params.num_bits,
        params.seed
    )
    for symbol in symbols:
        # m samples per symbol so need m steps
        for _ in range(params.m):
            await step(
                dut,
                model,
                enable=1,
                sample=int(symbol),
                if_select=if_select
            )

def decode_5_3(dut):
    T = int(dut.T.value)
    B = int(dut.B.value)
    out = B
    if (T == 0b1111111):
        out += 7 << 5
    elif (T == 0b111111):
        out += 6 << 5
    elif (T == 0b11111):
        out += 5 << 5
    elif (T == 0b1111):
        out += 4 << 5
    elif (T == 0b111):
        out += 3 << 5
    elif (T == 0b11):
        out += 2 << 5
    elif (T == 0b1):
        out += 1 << 5
    return out

@cocotb.test(skip = False)
async def dac_ramp_test(dut):
    dut._log.info("Start")

    # Set the clock period to 20 ns (50 MHz)
    clock = Clock(dut.clk, 20, unit="ns")
    cocotb.start_soon(clock.start())

    # Reset
    dut._log.info("Reset")
    dut.enable.value = 1
    dut.data_in.value = 0
    dut.analog_test.value = 0
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 10)
    dut.rst_n.value = 1

    dut._log.info("Ramp")
    
    dut.analog_test.value = 1
    await ClockCycles(dut.clk, 4)
    for i in range(257):
        # dut._log.info(decode_5_3(dut))
        assert decode_5_3(dut) == i%256
        await ClockCycles(dut.clk, 1)
