import argparse
import re
from pathlib import Path

import yaml


# ============================================================
# General configuration
# ============================================================

DEF_UNITS = 2000  # DEF database units per micron

DESIGN_NAME = "tt_um_modulator"

SCRIPT_DIR = Path(__file__).resolve().parent
TILE_SIZES_FILE = SCRIPT_DIR.parent / "tile_sizes.yaml"

TILE_NAME = "custom"

TT_DIR = SCRIPT_DIR.parent.parent.parent.parent
OUTPUT_FILE =  "tt_block_custom_pgvdd.def"

PIN_LAYER = "Metal4"

# Default pin dimensions in microns:
# (width along edge, depth perpendicular to edge)
DEFAULT_PIN_SIZE = {
    "top":    (0.3, 1.0),
    "bottom": (0.3, 1.0),
    "left":   (1.0, 0.3),
    "right":  (1.0, 0.3),
}

# The left/right defaults above are overridden below:
# For vertical edges, the pin is 1.0 um wide and 0.3 um tall.


# ============================================================
# Pin configuration
# ============================================================

# Pin names support bus notation:
#   "B[4:0]" expands to B[4], B[3], ..., B[0]
#
# Each pin has a direction:
#   INPUT, OUTPUT, INOUT
#
# Pins are placed in the order specified here.

PINS = {
    "top": [
        {"name": "clk",     "direction": "INPUT"},
        {"name": "rst_n",   "direction": "INPUT"},
        {"name": "data_in", "direction": "INPUT"},
        {"name": "enable",  "direction": "INPUT"},
        {"name": "analog_test", "direction": "INPUT"},
        {"name": "if_select[0:1]", "direction": "INPUT"},


        # Five empty pin slots
        *[{"name": None} for _ in range(5)],

        {"name": "output_valid", "direction": "OUTPUT"},
    ],

    "bottom": [
        {"name": "B[1:0]", "direction": "OUTPUT"},
    ],

    "left": [
        {"name": "T[6:0]", "direction": "OUTPUT"},
        {"name": "B[4:2]", "direction": "OUTPUT"},
    ],

    "right": [],
}


# Per-side placement configuration.
#
# alignment:
#   top/bottom: left or right
#   left/right: bottom or top
#
# spacing: distance between pin centers, in microns.
#
# clearance: distance between the die boundary and the
#            nearest edge of the first pin, in microns.

SIDE_CONFIG = {
    "top": {
        "alignment": "right",
        "spacing": 7.35,
        "clearance": 14,
        "size": (0.3, 1.0),
        "pin_layer": "Metal4"
    },

    "bottom": {
        "alignment": "left",
        "spacing": 15.3,
        "clearance": 14,
        "size": (0.3, 1.0),
        "pin_layer": "Metal2"
    },

    "left": {
        "alignment": "top",
        "spacing": 15.3,
        "clearance": 8,
        "size": (1.0, 0.3),
        "pin_layer": "Metal2"
    },

    "right": {
        "alignment": "top",
        "spacing": 15.3,
        "clearance": 8,
        "size": (1.0, 0.3),
        "pin_layer": "Metal4"
    },
}


# ============================================================
# DEF formatting helpers
# ============================================================

def to_def_units(value_um):
    """Convert microns to integer DEF database units."""
    return round(value_um * DEF_UNITS)


def fmt(value):
    """Format a number for DEF output."""
    return str(int(value))


# ============================================================
# Tile size extraction
# ============================================================

def read_tile_size(filename, tile_name):
    """
    Read tile dimensions from tile_sizes.yaml.

    Expected format:
        custom: "0 0 160 100"

    Returns:
        width_um, height_um
    """

    with open(filename, "r") as f:
        tile_sizes = yaml.safe_load(f)

    if tile_name not in tile_sizes:
        raise ValueError(
            f"Tile '{tile_name}' not found in {filename}. "
            f"Available tiles: {list(tile_sizes.keys())}"
        )

    coordinates = tile_sizes[tile_name]

    if isinstance(coordinates, str):
        coordinates = coordinates.split()

    if len(coordinates) != 4:
        raise ValueError(
            f"Invalid tile dimensions for '{tile_name}': {coordinates}"
        )

    x1, y1, x2, y2 = map(float, coordinates)

    width_um = x2 - x1
    height_um = y2 - y1

    if width_um <= 0 or height_um <= 0:
        raise ValueError("Die dimensions must be positive.")

    return width_um, height_um


# ============================================================
# Bus expansion
# ============================================================

def expand_pin_name(name):
    """
    Expand bus notation into individual pin names.

    Examples:
        B[4:0] -> B[4], B[3], B[2], B[1], B[0]
        T[0:3] -> T[0], T[1], T[2], T[3]

    Non-bus names are returned unchanged.
    """

    match = re.fullmatch(r"(.*?)\[(-?\d+):(-?\d+)\]", name)

    if not match:
        return [name]

    base = match.group(1)
    start = int(match.group(2))
    end = int(match.group(3))

    step = 1 if end >= start else -1

    return [
        f"{base}[{i}]"
        for i in range(start, end + step, step)
    ]

def expand_pins():
    """
    Expand all buses and return pins grouped by side.

    Empty slots (name=None) occupy placement space but
    do not generate physical pins or nets.
    """

    expanded = {}

    for side, pins in PINS.items():
        expanded[side] = []

        for pin in pins:

            spacing = pin.get(
                "spacing",
                SIDE_CONFIG[side]["spacing"]
            )

            # Preserve empty slots for placement.
            if pin.get("name") is None:
                expanded[side].append(
                    (None, None, spacing, None)
                )
                continue

            names = expand_pin_name(pin["name"])

            pin_layer = pin.get(
                "pin_layer",
                SIDE_CONFIG[side]["pin_layer"]
            )

            for name in names:
                expanded[side].append(
                    (name, pin["direction"].upper(), spacing, pin_layer)
                )

    return expanded


# ============================================================
# Pin placement
# ============================================================

def calculate_pin_positions(
    side,
    pins,
    width_um,
    height_um,
):
    """
    Calculate the placement coordinates of all pins on a side.

    Coordinates represent pin geometry centers.

    Each pin has its own spacing value, measured from
    the previous pin's center.

    Returns:
        List of (x, y) coordinates in microns.
    """

    if not pins:
        return []

    config = SIDE_CONFIG[side]

    alignment = config["alignment"].lower()
    clearance = config["clearance"]

    pin_width, pin_depth = config["size"]

    pin_count = len(pins)

    # Calculate distance from the die edge to the first pin center.
    if side in ("top", "bottom"):
        start = clearance + pin_width / 2
        usable_length = width_um
    else:
        start = clearance + pin_depth / 2
        usable_length = height_um

    # Calculate cumulative pin positions.
    coordinates = [start]

    for i in range(1, pin_count):
        coordinates.append(
            coordinates[-1] + pins[i - 1][2]
        )

    # Reverse placement direction for right/top alignment.
    if alignment in ("right", "top"):
        coordinates = [
            usable_length - start - coordinate + start
            for coordinate in coordinates
        ]

    elif alignment not in ("left", "bottom"):
        raise ValueError(
            f"Invalid alignment '{alignment}' for {side}"
        )

    if side in ("top", "bottom"):
        y = pin_depth / 2 if side == "bottom" else height_um - pin_depth / 2
        positions = [(x, y) for x in coordinates]
    else:
        x = pin_width / 2 if side == "left" else width_um - pin_width / 2
        positions = [(x, y) for y in coordinates]

    # Check that all pins fit inside the die boundary.
    for x, y in positions:
        if side in ("top", "bottom"):
            if x - pin_width / 2 < 0 or x + pin_width / 2 > width_um:
                raise ValueError(f"Pins do not fit on {side}")
        else:
            if y - pin_depth / 2 < 0 or y + pin_depth / 2 > height_um:
                raise ValueError(f"Pins do not fit on {side}")

    return positions


# ============================================================
# DEF section generation
# ============================================================


def generate_pin_section(expanded_pins, width_um, height_um):

    all_pins = []

    for side in ("top", "bottom", "left", "right"):

        pins = expanded_pins[side]

        if not pins:
            continue

        positions = calculate_pin_positions(
            side,
            pins,
            width_um,
            height_um,
        )

        pin_width, pin_depth = SIDE_CONFIG[side]["size"]

        # Convert pin geometry dimensions to DEF units.
        half_width = to_def_units(pin_width / 2)
        half_depth = to_def_units(pin_depth / 2)

        for (name, direction, _, pin_layer), (x, y) in zip(pins, positions):

            # Skip empty slots. They still influenced placement.
            if name is None:
                continue

            x_def = to_def_units(x)
            y_def = to_def_units(y)

            entry = (
                f"    - {name} + NET {name} "
                f"+ DIRECTION {direction} + USE SIGNAL\n"
                f"      + PORT\n"
                f"        + LAYER {pin_layer} "
                f"( -{half_width} -{half_depth} ) "
                f"( {half_width} {half_depth} )\n"
                f"        + PLACED ( {x_def} {y_def} ) N ;"
            )

            all_pins.append(entry)

    output = [f"PINS {len(all_pins)} ;"]
    output.extend(all_pins)
    output.append("END PINS")

    return "\n".join(output)


def generate_specialnets_section():

    return """SPECIALNETS 2 ;
    - VDD + USE POWER ;
    - VSS + USE GROUND ;
END SPECIALNETS"""


def generate_nets_section(expanded_pins):

    # Preserve side order and pin declaration order.
    all_names = []

    for side in ("top", "bottom", "left", "right"):
        for name, _, _, _ in expanded_pins[side]:
            if name is not None:
                all_names.append(name)

    lines = [f"NETS {len(all_names)} ;"]

    for name in all_names:
        lines.append(
            f"    - {name} ( PIN {name} ) + USE SIGNAL ;"
        )

    lines.append("END NETS")

    return "\n".join(lines)


# ============================================================
# Main DEF generator
# ============================================================

def generate_def(design_name, output_file):

    width_um, height_um = read_tile_size(
        TILE_SIZES_FILE,
        TILE_NAME,
    )

    width_def = to_def_units(width_um)
    height_def = to_def_units(height_um)

    expanded_pins = expand_pins()

    pins_section = generate_pin_section(
        expanded_pins,
        width_um,
        height_um,
    )

    specialnets_section = generate_specialnets_section()

    nets_section = generate_nets_section(expanded_pins)

    def_content = f"""VERSION 5.8 ;
DIVIDERCHAR "/" ;
BUSBITCHARS "[]" ;
DESIGN {design_name} ;
UNITS DISTANCE MICRONS {DEF_UNITS} ;
DIEAREA ( 0 0 ) ( {width_def} {height_def} ) ;
COMPONENTS 0 ;
END COMPONENTS
{pins_section}
{specialnets_section}
{nets_section}
END DESIGN
"""

    Path(output_file).write_text(def_content)

    print(f"Generated DEF: {output_file}")
    print(f"Design name:   {design_name}")
    print(f"Die size:      {width_um} x {height_um} um")
    print(f"DEF size:      {width_def} x {height_def}")
    print(f"Pin count:     {sum(len(v) for v in expanded_pins.values())}")


# ============================================================
# Command-line interface
# ============================================================

def main():

    parser = argparse.ArgumentParser(
        description="Generate a custom DEF file."
    )

    parser.add_argument(
        "--design_name",
        default=DESIGN_NAME,
        help="Name of top level verilog",
    )
    parser.add_argument(
        "--output",
        default=OUTPUT_FILE,
        help="Output DEF filename",
    )

    args = parser.parse_args()

    generate_def(
        args.design_name,
        args.output,
    )


if __name__ == "__main__":
    main()
