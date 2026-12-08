
from vcdvcd import VCDVCD


def get_signal_transitions(vcd, signal):
    """
    Extract transitions from a VCD signal.

    signal:
        (bus_name, None) -> Entire signal/bus
        (bus_name, bit_index) -> Individual bit
    """
    bus_name, bit_index = signal

    tv = vcd[bus_name].tv
    transitions = []
    previous_value = None

    for timestamp, value in tv:
        value = str(value).lower()

        if any(bit in value for bit in "xz"):
            raise ValueError(
                f"Unknown value {value} in {bus_name} "
                f"at timestamp {timestamp}"
            )

        bus_value = int(value, 2)

        if bit_index is None:
            bit_value = bus_value
        else:
            bit_value = (bus_value >> bit_index) & 1

        if bit_value != previous_value:
            transitions.append((timestamp, bit_value))
            previous_value = bit_value

    return transitions


def get_bus_transitions(vcd, bus_name):
    """Extract transitions of an entire binary bus."""

    tv = vcd[bus_name].tv
    transitions = []
    previous_value = None

    for timestamp, value in tv:
        value = str(value).lower()

        if any(bit in value for bit in "xz"):
            raise ValueError(
                f"Unknown value {value} in {bus_name} "
                f"at timestamp {timestamp}"
            )

        bus_value = int(value, 2)

        if bus_value != previous_value:
            transitions.append((timestamp, bus_value))
            previous_value = bus_value

    return transitions


def decode_thermometer(value, width):
    """
    Convert thermometer code into binary.

    Example, width=7:
        0000000 -> 0
        0000001 -> 1
        0000011 -> 2
        ...
        1111111 -> 7

    Rejects invalid thermometer patterns.
    """

    count = value.bit_count()

    expected = (1 << count) - 1

    if value != expected:
        raise ValueError(
            f"Invalid thermometer code: "
            f"{value:0{width}b}"
        )

    return count


def get_decoded_output_transitions(
    vcd,
    b_name,
    t_name,
):
    """
    Reconstruct the original 8-bit output from B and T.

    B = out[4:0]
    T = thermometer(out[7:5])
    """

    b_tv = vcd[b_name].tv
    t_tv = vcd[t_name].tv

    # Merge transitions from both buses.
    events = {}

    for timestamp, value in b_tv:
        events.setdefault(timestamp, {})["B"] = str(value).lower()

    for timestamp, value in t_tv:
        events.setdefault(timestamp, {})["T"] = str(value).lower()

    previous_b = None
    previous_t = None
    previous_out = None

    transitions = []

    for timestamp in sorted(events):

        event = events[timestamp]

        if "x" in event.get("B", "") or "z" in event.get("B", ""):
            raise ValueError(f"Unknown B value at {timestamp}")

        if "x" in event.get("T", "") or "z" in event.get("T", ""):
            raise ValueError(f"Unknown T value at {timestamp}")

        if "B" in event:
            previous_b = int(event["B"], 2)

        if "T" in event:
            previous_t = int(event["T"], 2)

        # Wait until both buses have initial values.
        if previous_b is None or previous_t is None:
            continue

        t_binary = decode_thermometer(previous_t, 7)

        out = (t_binary << 5) | previous_b

        if out != previous_out:
            transitions.append((timestamp, out))
            previous_out = out

    return transitions

INPUT_DELAY = 2e-9
DUT_INPUTS = {"rst_n", "data_in", "enable", "if_select0", "if_select1", "analog_test"}

def write_pwl(f, spice_name, transitions, tick_seconds, vdd, max_value, delay=0.0):
    """Write transitions as a voltage PWL source."""

    if not transitions:
        raise ValueError(f"No transitions found for {spice_name}")

    f.write(f"* Signal: {spice_name}\n")
    f.write(f"V{spice_name} {spice_name} 0 PWL(\n")

    rise_fall_time = 50e-12

    for i, (timestamp, value) in enumerate(transitions):
        t = float(timestamp) * tick_seconds + (delay if i > 0 else 0.0)

        voltage = vdd * value / max_value

        if i > 0:
            previous_voltage = (
                vdd * transitions[i - 1][1] / max_value
            )

            f.write(
                f"+ {t - rise_fall_time:.12e} "
                f"{previous_voltage:.6f}\n"
            )

        f.write(f"+ {t:.12e} {voltage:.6f}\n")

    f.write(")\n\n")


def vcd_to_spice(
    vcd_file,
    signals,
    buses,
    decoded_outputs,
    output_file,
    vdd=3.3,
):
    vcd = VCDVCD(vcd_file, store_tvs=True)
    tick_seconds = float(vcd.timescale["factor"])

    with open(output_file, "w") as f:

        f.write("* Generated from Cocotb VCD\n\n")

        # Individual 1-bit signals.
        for spice_name, signal in signals.items():

            transitions = get_signal_transitions(vcd, signal)

            write_pwl(f, spice_name, transitions, tick_seconds, vdd, 1,
                      delay=INPUT_DELAY if spice_name in DUT_INPUTS else 0.0)

        # Entire buses.
        for spice_name, (bus_name, width) in buses.items():

            transitions = get_bus_transitions(vcd, bus_name)

            write_pwl(
                f, spice_name, transitions,
                tick_seconds, vdd, (1 << width) - 1
            )

        # Reconstructed outputs.
        for spice_name, (b_name, t_name) in decoded_outputs.items():

            transitions = get_decoded_output_transitions(
                vcd, b_name, t_name
            )

            write_pwl(
                f, spice_name, transitions,
                tick_seconds, vdd, 255
            )


if __name__ == "__main__":
    signals = {
        "clk": ("tb.clk", None),
        "rst_n": ("tb.rst_n", None),
        "data_in": ("tb.data_in", None),
        "enable": ("tb.enable", None),

        # Duplicates of if_select here and in busses
        # so that there's signals for the individual bits
        # to drive the digital logic, and a signal for the
        # analog waveform to easily see the select IF
        "if_select0": ("tb.if_select[1:0]", 0),
        "if_select1": ("tb.if_select[1:0]", 1),

        "analog_test": ("tb.analog_test", None),

        "in_sync_dig": ("tb.user_project.in_sync", None),
        "output_valid_dig": ("tb.output_valid", None),
    }

    buses = {
        "if_sel_dig": ("tb.user_project.if_sel[1:0]", 2),
        # "B": ("tb.B[4:0]", 5),
        # "T": ("tb.T[6:0]", 7),
    }

    decoded_outputs = {
        "out_dig": ("tb.B[4:0]", "tb.T[6:0]"),
    }

    vcd_to_spice(
        vcd_file="../../../verilog/test/tb.vcd",
        signals=signals,
        buses=buses,
        decoded_outputs=decoded_outputs,
        output_file="modulator_stimuli.spice",
        vdd=3.3,
    )
