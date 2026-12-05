
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles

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

@cocotb.test()
async def dac_ramp_test(dut):
    dut._log.info("Ramp Test")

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
    
    dut._log.info("Starting Ramp Test")

    dut.analog_test.value = 1
    expected = 0
    await ClockCycles(dut.clk, 4)
    for i in range(256):
        dut._log.info(decode_5_3(dut))
        assert decode_5_3(dut) == expected
        await ClockCycles(dut.clk, 1)
        expected = expected + 1
