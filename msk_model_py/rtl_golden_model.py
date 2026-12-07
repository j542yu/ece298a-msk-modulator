from dataclasses import replace

from modulate_if import *
from ModulationParams import *

# if_select code -> f_if/f_s. Must match IF_OFFSET in tt_um_modulator.v
# (0x1333, 0x199A, 0x2000, 0x2666 for k + j = 16)
IF_SELECT_RATIOS = {0: 0.075, 1: 0.1, 2: 0.125, 3: 0.15}

class MSKGoldenModel:

    def __init__(self, params):
        self.params = params
        self.phase = 0

        # Input synchronizers
        self.in_meta = 0
        self.in_sync = 0
        self.enable_meta = 0
        self.enable_sync = 0
        self.if_meta = 0
        self.if_sync = 0
        # Glitch-filtered IF select (if_sel in RTL)
        self.if_sel = 0

        # Output register (models T_r/B_r, i.e. the registered cos_out)
        self.out_reg = 0

        self.P = params.k + params.j
        self.phase_mask = (1 << self.P) - 1

        self.lut = cosine_lut(params)

        # Phase increment for each (if_sel, data bit), reusing sample_to_phase
        # with f_if_f_s swapped for the ratio that if_sel selects
        self.increments = {
            code: {
                bit: sample_to_phase(bit, replace(params, f_if_f_s=ratio))
                for bit in (0, 1)
            }
            for code, ratio in IF_SELECT_RATIOS.items()
        }

    def reset(self):
        self.phase = 0x8000

        self.in_meta = 0
        self.in_sync = 0
        self.enable_meta = 0
        self.enable_sync = 0
        self.if_meta = 0
        self.if_sync = 0
        self.if_sel = 0

        # T_r and B_r reset to all zeros in the RTL
        self.out_reg = 0

    def lut_output(self):
        """Combinational LUT output for the current phase (cos_out in RTL)."""
        # Same as phase[k+j-1:j] in Verilog
        address = self.phase >> self.params.j
        address &= (1 << self.params.k) - 1

        return int(self.lut[address])

    def get_output(self):
        """Registered output, i.e. what {T, B} represents at the DAC."""
        return self.out_reg

    def tick(self, enable, sample, if_select, rst_n):
        if not rst_n:
            self.reset()
            return

        # Save old register values (nonblocking assignment behavior)
        old_in_meta = self.in_meta
        old_enable_meta = self.enable_meta
        old_enable_sync = self.enable_sync
        old_if_meta = self.if_meta
        old_if_sync = self.if_sync
        old_if_sel = self.if_sel

        # Output register captures the LUT output of the OLD phase
        # (must be computed before the phase update below)
        new_out_reg = self.lut_output()

        # Update phase using synchronized inputs
        if old_enable_sync:
            # IF comes from the filtered if_sel register, not params.f_if_f_s
            increment = self.increments[old_if_sel][self.in_sync]

            # P-bit phase accumulator wraps around
            self.phase = (self.phase + increment) & self.phase_mask

        # Update input synchronizers
        self.in_meta = int(sample)
        self.in_sync = old_in_meta

        self.enable_meta = int(enable)
        self.enable_sync = old_enable_meta

        self.if_meta = int(if_select)
        self.if_sync = old_if_meta

        # Glitch filter: only accept if_sync once both sync stages agree
        if old_if_meta == old_if_sync:
            self.if_sel = old_if_sync

        # Commit output register
        self.out_reg = new_out_reg