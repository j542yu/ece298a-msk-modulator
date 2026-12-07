# SPDX-FileCopyrightText: © 2026 Gracia Xia, Judy Yu
# SPDX-License-Identifier: Apache-2.0

# Python golden model
import sys
from pathlib import Path

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, Timer

sys.path.append(str(Path(__file__).resolve().parent.parent.parent / "msk_model_py"))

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
    model.tick(enable, sample, if_select, rst_n)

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
        f"IF select: {if_select}\n"
        f"Phase: {model.phase:#06x}\n"
        f"Expected cosine: {expected_cos:#04x}\n"
        f"Expected output: {expected:#05x}\n"
        f"Actual output: {actual:#05x}"
    )

async def start_and_reset(dut, model, params, if_select):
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
    await step(dut, model, 0, 0, if_select, rst_n=1)

"""
@cocotb.test(skip=False)
async def generate_spice_stimuli:
    # Cycle through the different IF options with a short duration
    # for each to be more suitable for SPICE simulation since those
    # take a long time (see `xschem/simulation/stimuli/vcd_to_pwl.py`
    # for how the VCD is converted to PWL to use in SPICE)
    params = ModulationParams(
        n=8,
        k=8,
        j=8,
        m=8,

        f_s=50_000_000,

        seed=20061128,
    )

    dut._log.info(
        f"Starting Golden Model Test for: \n"
        f"    if_select == {if_select} "
        f"(f_if/f_s == {IF_SELECT_RATIOS[if_select]}, "
        f"f_if == {IF_SELECT_RATIOS[if_select] * params.f_s / 1e6} MHz)\n"
        f"    Sampling freq (f_s) == {params.f_s/1e6} MHz\n"
        f"    LUT output width == {params.n} bits\n"
        f"    LUT input (address) width == {params.k} bits\n"
        f"    Accumulator width == {params.k} + {params.j} bits\n"
        f"    Samples / symbol == {params.m}\n"
        f"    Seed for pseudorandom input bit stream: {params.seed}\n"
    )

    model = MSKGoldenModel(params)
    await start_and_reset(dut, model, params, if_select)
"""


# @cocotb.test(skip=True)
@cocotb.parametrize(if_select=[3, 2, 1, 0])
async def msk_golden_model_test(dut, if_select):
    # f_if_f_s comes from parameterizing the cocotb test
    params = ModulationParams(
        n=8,
        k=8,
        j=8,
        m=8,

        f_s=50_000_000,
        num_bits = 10,

        seed=20061128,
    )

    dut._log.info(
        f"Starting Golden Model Test for: \n"
        f"    if_select == {if_select} "
        f"(f_if/f_s == {IF_SELECT_RATIOS[if_select]}, "
        f"f_if == {IF_SELECT_RATIOS[if_select] * params.f_s / 1e6} MHz)\n"
        f"    Sampling freq (f_s) == {params.f_s/1e6} MHz\n"
        f"    LUT output width == {params.n} bits\n"
        f"    LUT input (address) width == {params.k} bits\n"
        f"    Accumulator width == {params.k} + {params.j} bits\n"
        f"    Samples / symbol == {params.m}\n"
        f"    Seed for pseudorandom input bit stream: {params.seed}\n"
    )

    model = MSKGoldenModel(params)
    await start_and_reset(dut, model, params, if_select)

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

    dut._log.info("Disabling modulator to verify phase holds")
    for _ in range(5):
        await step(dut, model, 0, 0, if_select, rst_n=1)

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

# ---------------------------------------------------------------------------
# if_select changed while the modulator is running
# ---------------------------------------------------------------------------
@cocotb.test()
async def if_select_midrun_change_test(dut):
    params = ModulationParams(
        n=8,
        k=8,
        j=8,
        m=8,

        f_s=50_000_000,

        num_bits=24,
        seed=20061128,
    )

    # (codes driven on the pins, one per cycle, then the final code)
    # Each list ends on the code that is held for the following symbols.
    changes = [
        [1],            # 0 -> 1, clean
        [2],            # 1 -> 2, both bits flip on the same edge
        [3],            # 2 -> 3
        [0],            # 3 -> 0
        [1, 3],         # 0 -> 3, bit 0 arrives one cycle before bit 1
        [1, 0],         # 3 -> 0, bit 1 falls one cycle before bit 0
        [2, 3],         # 0 -> 3, bit 1 arrives one cycle before bit 0
        [2, 0],         # 3 -> 0, bit 0 falls one cycle before bit 1
        [1],            # 0 -> 1
        [3, 2],         # 1 -> 2 via 3
        [0, 1],         # 2 -> 1 via 0
        [2, 1],         # one-cycle glitch to 2 that returns to 1
    ]

    if_select = 0
    model = MSKGoldenModel(params)
    await start_and_reset(dut, model, params, if_select)

    for i, codes in enumerate(changes):
        symbols = generate_symbols(params.num_bits, params.seed + i)
        # Change partway through a symbol, at a different sample each time
        change_at = (2 * params.m) + (i % params.m)
        pending = list(codes)
        dut._log.info(f"if_select {if_select} -> {' -> '.join(map(str, codes))}")

        n = 0
        for symbol in symbols:
            for _ in range(params.m):
                if n >= change_at and pending:
                    if_select = pending.pop(0)
                await step(
                    dut,
                    model,
                    enable=1,
                    sample=int(symbol),
                    if_select=if_select
                )
                n += 1

