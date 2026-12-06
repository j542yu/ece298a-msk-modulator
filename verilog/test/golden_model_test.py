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

# if_select code -> IF frequency for f_s = 50 MHz (f_if/f_s = 0.05, 0.1, 0.15, 0.2)
F_S = 50_000_000
IF_FREQS = {
    0: 2_500_000,
    1: 5_000_000,
    2: 7_500_000,
    3: 10_000_000,
}

IF_OFFSET = {0: 0x0CCD, 1: 0x199A, 2: 0x2666, 3: 0x3333}

DATA_STEP = 0x0800  # pi / (2*m)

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
        f"IF select: {if_select}\n"
        f"Phase: {model.phase:#06x}\n"
        f"Expected cosine: {expected_cos:#04x}\n"
        f"Expected output: {expected:#05x}\n"
        f"Actual output: {actual:#05x}"
    )

@cocotb.test()
@cocotb.parametrize(if_select=[0, 1, 2, 3])
async def msk_golden_model_test(dut, if_select):
    params = ModulationParams(
        n=8,
        k=8,
        j=8,
        m=8,
        f_s=F_S,
        f_if=IF_FREQS[if_select],
        seed=20061128,
    )

    dut._log.info(f"Starting Golden Model Test for: \n"
                  f"    if_select == {if_select}\n"
                  f"    IF (f_if) == {params.f_if/1e6} MHz\n"
                  f"    Sampling freq (f_s) == {params.f_s/1e6} MHz\n"
                  f"    LUT output width == {params.n} bits\n"
                  f"    LUT input (address) width == {params.k} bits\n"
                  f"    Accumulator width == {params.k} + {params.j} bits\n"
                  f"    Samples / symbol == {params.m}\n"
                  f"    f_if/f_s == {params.f_if/params.f_s}\n"
                  f"    Seed for pseudorandom input bit stream: {params.seed}\n"
                  )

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
    # # if_select needs 3 edges (2 sync flops + glitch filter) to 
    # reach if_sel, so hold off enable to make sure the selected IF in place
    for _ in range(4):
        await step(dut, model, 0, 0, if_select, rst_n=1)

    assert int(dut.if_sel.value) == if_select, (
        f"if_sel is {int(dut.if_sel.value)} after reset, expected {if_select}"
    )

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
# if_select changed while running
#
# The golden model has a fixed IF, so this test checks the phase accumulator
# step directly: with data_in held, each cycle phase must advance by
# IF_OFFSET[if_sel] + 0x800. When if_select changes, the step must go straight
# from the old IF to the new one, never through a third code, even when the
# pins pass through an intermediate code for a cycle (bits arriving skewed).
# ---------------------------------------------------------------------------
async def phase_step(dut):
    before = int(dut.phase.value)
    await RisingEdge(dut.clk)
    await Timer(1, unit="ns")
    return (int(dut.phase.value) - before) & 0xFFFF
def expected_step(if_select, data=1):
    return (IF_OFFSET[if_select] + (DATA_STEP if data else -DATA_STEP)) & 0xFFFF
@cocotb.test()
async def if_select_midrun_change_test(dut):
    clock = Clock(dut.clk, 1/(F_S/1e9), unit="ns")
    cocotb.start_soon(clock.start())
    dut.enable.value = 0
    dut.data_in.value = 1
    dut.analog_test.value = 0
    dut.if_select.value = 0
    dut.rst_n.value = 0
    for _ in range(2):
        await RisingEdge(dut.clk)
    dut.rst_n.value = 1
    dut.enable.value = 1
    # Let enable and if_select settle, then confirm the starting IF
    for _ in range(6):
        await RisingEdge(dut.clk)
    await Timer(1, unit="ns")
    assert await phase_step(dut) == expected_step(0)
    # (old, intermediate code seen on pins for 1 cycle, new)
    # None = clean change with no intermediate code
    # Each transition starts from where the previous one ended.
    transitions = [
        (0, None, 1),
        (1, None, 2),   # both bits flip on the same edge
        (2, None, 3),
        (3, None, 0),
        (0, 1, 3),      # bit 0 arrives one cycle before bit 1
        (3, 1, 0),      # bit 1 falls one cycle before bit 0
        (0, 2, 3),      # bit 1 arrives one cycle before bit 0
        (3, 2, 0),      # bit 0 falls one cycle before bit 1
        (0, None, 1),
        (1, 3, 2),      # 01 -> 11 -> 10
        (2, 0, 1),      # 10 -> 00 -> 01
    ]
    for (_, _, a), (b, _, _) in zip(transitions, transitions[1:]):
        assert a == b, "transition list must chain"
    max_latency = 6  # cycles from first pin change to new phase step
    for old, mid, new in transitions:
        dut._log.info(f"if_select {old} -> {'' if mid is None else f'{mid} -> '}{new}")
        old_step, new_step = expected_step(old), expected_step(new)
        if mid is not None:
            dut.if_select.value = mid
            seen = [await phase_step(dut)]
        else:
            seen = []
        dut.if_select.value = new
        while len(seen) < max_latency + 4:
            seen.append(await phase_step(dut))
        for i, s in enumerate(seen):
            assert s in (old_step, new_step), (
                f"Cycle {i} after if_select {old}->{new}: phase step {s:#06x}, "
                f"expected {old_step:#06x} (old) or {new_step:#06x} (new). "
                f"The accumulator used a wrong IF."
            )
        first_new = seen.index(new_step) if new_step in seen else None
        assert first_new is not None and first_new < max_latency, (
            f"New IF did not take effect within {max_latency} cycles: {[hex(s) for s in seen]}"
        )
        assert all(s == new_step for s in seen[first_new:]), (
            f"Phase step went back to the old IF: {[hex(s) for s in seen]}"
        )

    # A one-cycle glitch on the pins that returns to the original code must be ignored
    dut._log.info("One-cycle glitch on if_select must not change the IF")
    current = transitions[-1][2]
    dut.if_select.value = current ^ 0b11
    seen = [await phase_step(dut)]
    dut.if_select.value = current
    for _ in range(max_latency):
        seen.append(await phase_step(dut))
    assert all(s == expected_step(current) for s in seen), (
        f"Glitch on if_select changed the phase step: {[hex(s) for s in seen]}"
    )
