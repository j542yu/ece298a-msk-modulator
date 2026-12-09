from ModulationParams import ModulationParams
from graphing import plot_msk_if_sweep
from modulate_if import rad_to_address

import math

params = ModulationParams()

configurations = [
#     # {"n": 8, "k": 8, "j": 0},
#     # {"n": 8, "k": 8, "j": 4},
#     # {"n": 8, "k": 6, "j": 8},
#     # {"n": 8, "k": 8, "j": 8, "m": 8, "f_if_f_s": 0.2},
#     # {"n": 8, "k": 8, "j": 8, "m": 16, "f_if_f_s": 0.1},
#     # {"n": 8, "k": 8, "j": 8, "m": 20, "f_if_f_s": 0.03},
#     {"n": 8, "k": 8, "j": 8, "m": 20, "f_if_f_s": 0.05},
#     # {"n": 8, "k": 8, "j": 8, "m": 20, "f_if_f_s": 0.06},
#     # {"n": 8, "k": 8, "j": 8, "m": 20, "f_if_f_s": 0.07},
#     # {"n": 8, "k": 8, "j": 8, "m": 20, "f_if_f_s": 0.05},
#     # {"n": 8, "k": 8, "j": 8, "m": 20, "f_if_f_s": 0.06},
#     {"n": 8, "k": 8, "j": 8, "m": 8, "f_if_f_s": 0.05},
#     # {"n": 8, "k": 8, "j": 8, "m": 8, "f_if_f_s": 0.07},
#     # {"n": 8, "k": 8, "j": 8, "m": 8, "f_if_f_s": 0.05},
#     # {"n": 8, "k": 8, "j": 8, "m": 8, "f_if_f_s": 0.06},
    {"n": 8, "k": 8, "j": 0, "m": 16, "f_if_f_s": 0.1},
    {"n": 8, "k": 8, "j": 4, "m": 16, "f_if_f_s": 0.1},
    {"n": 8, "k": 4, "j": 8, "m": 16, "f_if_f_s": 0.1},
    {"n": 8, "k": 8, "j": 8, "m": 16, "f_if_f_s": 0.1},
]

plot_msk_if_sweep(
    base_params=params,
    configurations=configurations,
    num_symbols_to_plot=20,
)

# To determine phase addition from IF:
params = ModulationParams(
    n=8,
    k=8,
    j=8,
    m=16,

    f_s=50_000_000,
    f_if_f_s=0.15,
)

if_increment_rad = (
    2 * math.pi * params.f_if_f_s
)

msk_increment_rad = math.pi / (2 * params.m)

print(f"For f_if/f_s == {params.f_if_f_s} and m == {params.m}, \nIF_OFFSET == {hex(rad_to_address(if_increment_rad, params))}")
print(f"msk_increment = {hex(rad_to_address(msk_increment_rad, params))}")