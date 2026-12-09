#!/usr/bin/env bash
# dac_deck.sh: shared by corners_dac.sh and mc_dac.sh (source it, don't run it).
#
# dac_deck NET DECK OUTDIR TAG VDD TEMP MOSLIB RESLIB [DESIGN]
#   Copies tb_analog_top_parax.spice to DECK with VDD and the model sections replaced, drops its
#   .control block and appends a transient staircase over all 256 codes: Vcode ramps from -0.5 to 255.5
#   and the B-sources (floor) hold each code for DAC_DWELL. A DC sweep is not used: it does not converge
#   to the right operating point on the parax netlist. The B-sources turn v(code) into the B/T bits at
#   v(VDD) levels, so the logic levels follow VDD.
#   Writes OUTDIR/TAG (wrdata: time, v(parax_out)) and OUTDIR/TAG.log. dnl_inl.load() samples each code
#   at 90 % of its dwell; it reads the same DAC_DWELL environment variable (default 20 ns).
# The output is measured at parax_out (far side of the 500 ohm pad model). The switches' inverters and
# the inverting buffer are both inside the netlist, so no remapping is applied here; dnl_inl.py works
# out the direction itself.
DAC_OUT_NODE=${DAC_OUT_NODE:-parax_out}
DAC_DWELL=${DAC_DWELL:-20e-9}      # time per code (20 ns: PWL to 5.12 us, tran to 5.2 us, as in the tb)

dac_deck() {
  local NET=$1 DECK=$2 OUT=$3 TAG=$4 V=$5 T=$6 MOS=$7 RES=$8 DESIGN=${9:-}
  local stop tstop
  stop=$(awk "BEGIN{printf \"%.6e\", 256*$DAC_DWELL}")
  tstop=$(awk "BEGIN{printf \"%.6e\", 260*$DAC_DWELL}")
  local design_sed=()
  [ -n "$DESIGN" ] && design_sed=(-e "s#[^ ]*/design\.ngspice#$DESIGN#")
  sed "${design_sed[@]}" \
      -e "s/sm141064.ngspice typical\s*$/sm141064.ngspice $MOS/" \
      -e "s/sm141064.ngspice res_typical\s*$/sm141064.ngspice $RES/" \
      -e "s/^VDD VDD GND .*/VDD VDD GND $V/" \
      -e "s/^Vcode .*/Vcode code GND dc 0 PWL(0 -0.5 $stop 255.5)/" \
      -e '/^\.control/,/^\.endc/d' -e '/^\.end\s*$/d' \
      "$NET" > "$DECK"
  grep -q "^VDD VDD GND $V" "$DECK" || echo "WARNING: no 'VDD VDD GND ...' line found in $NET" >&2
  grep -q "^Vcode " "$DECK" || echo "WARNING: no 'Vcode' source found in $NET" >&2
  cat >> "$DECK" <<EOT
.temp $T
.control
  set wr_singlescale
  set wr_vecnames
  tran 1n $tstop
  wrdata $OUT/$TAG v($DAC_OUT_NODE)
.endc
.end
EOT
}

run_deck() { ngspice -b "$1" > "$2" 2>&1 || echo "  run failed: see $2"; }
throttle() { while [ "$(jobs -rp | wc -l)" -ge "$1" ]; do wait -n 2>/dev/null || sleep 0.2; done; }

