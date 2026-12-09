#!/usr/bin/env bash
# buffer_deck.sh: shared by corners_buffer.sh and monte_carlo_buffer.sh (source it, don't run it).
#
# buffer_deck NET DECK OUTDIR TAG VDD TEMP MOSLIB RESLIB [DESIGN]
#   Copies the xschem netlist NET (tb_buffer_ac_parax.spice or tb_buffer_ac.spice) to DECK with
#   VDD, VIN and the model sections replaced, drops its .control block and appends one standard
#   measurement block. Each run writes, in OUTDIR:
#     TAG.log      ngspice log with every r_* measurement as "name = value"
#     TAG_T        loop gain (Tian)              : frequency tdb tph
#     TAG_G        closed-loop gain, vout/vin    : frequency gdb gph gd
#     TAG_vtc      DC transfer, VIN 0..VDD       : v-sweep v(vout)
#     TAG_step     large-signal step at VOUT     : time v(vout)
#
# Testbench node and source names this relies on (as in tb_buffer_ac_parax.sch):
#   VDD VDD GND <v>    supply           VIN VIN GND <v>   input source, before ROUT_DAC
#   Vp b a / Ip GND b  Tian probe       a = op-amp output, VOUT = pad node after the 500 ohm
# MOM caps are plain metal, so no capacitor model section is swapped.

# Channel plans: f_s, samples per bit m, and the f_IF/f_s ratios selectable by if_select.
# Tones sit at f_IF +/- R_b/4 with R_b = f_s/m. Keep in step with PLANS in buffer_results.py.
BUF_FS=${BUF_FS:-50e6}
BUF_M=${BUF_M:-16}
BUF_RATIOS=${BUF_RATIOS:-"0.075 0.1 0.125 0.15"}

# plan_meas: ngspice lines measuring loop gain (TDB) or closed-loop gain / delay (G) at every tone
plan_meas() {
  local kind=$1 r key lo hi
  for r in $BUF_RATIOS; do
    key=p$(awk "BEGIN{printf \"%03d\", $r*1000}")
    lo=$(awk "BEGIN{printf \"%.6e\", $r*$BUF_FS - $BUF_FS/$BUF_M/4}")
    hi=$(awk "BEGIN{printf \"%.6e\", $r*$BUF_FS + $BUF_FS/$BUF_M/4}")
    if [ "$kind" = T ]; then
      echo "  meas ac r_t_${key} find tdb at=$hi"
    else
      echo "  meas ac r_g_${key}_lo  find gdb at=$lo"
      echo "  meas ac r_g_${key}_hi  find gdb at=$hi"
      echo "  meas ac r_gd_${key}_lo find gd  at=$lo"
      echo "  meas ac r_gd_${key}_hi find gd  at=$hi"
      echo "  let r_flat_${key}_db = abs(r_g_${key}_lo - r_g_${key}_hi)"
      echo "  let r_dgd_${key}_ns  = abs(r_gd_${key}_lo - r_gd_${key}_hi)*1e9"
      echo "  print r_flat_${key}_db r_dgd_${key}_ns"
    fi
  done
}

buffer_deck() {
  local NET=$1 DECK=$2 OUT=$3 TAG=$4 V=$5 T=$6 MOS=$7 RES=$8 DESIGN=${9:-}
  local half vlo vhi
  half=$(awk "BEGIN{print $V/2}")
  vlo=$(awk "BEGIN{printf \"%.4f\", 0.06*$V}")      # 0.2 V at 3.3 V
  vhi=$(awk "BEGIN{printf \"%.4f\", 0.94*$V}")      # 3.1 V at 3.3 V
  local design_sed=()
  [ -n "$DESIGN" ] && design_sed=(-e "s#[^ ]*/design\.ngspice#$DESIGN#")
  sed "${design_sed[@]}" \
      -e "s/sm141064.ngspice typical\s*$/sm141064.ngspice $MOS/" \
      -e "s/sm141064.ngspice res_typical\s*$/sm141064.ngspice $RES/" \
      -e "s/^VDD VDD GND .*/VDD VDD GND $V/" \
      -e "s/^VIN VIN GND .*/VIN VIN GND DC $half AC 0 PULSE($half $half 20n 1n 1n 200n 400n)/" \
      -e '/^\.control/,/^\.endc/d' -e '/^\.end\s*$/d' \
      "$NET" > "$DECK"
  grep -q "^VIN VIN GND DC" "$DECK" || echo "WARNING: no 'VIN VIN GND ...' line found in $NET" >&2
  grep -q "^VDD VDD GND $V" "$DECK" || echo "WARNING: no 'VDD VDD GND ...' line found in $NET" >&2
  cat >> "$DECK" <<EOT
.temp $T
.control
  set wr_singlescale
  set wr_vecnames
  set numdgt=7

  * 1. operating point: output offset and static power
  op
  let r_vout_dc   = v(vout)
  let r_offset_mv = (v(vout) - $half)*1000
  let r_pstat_mw  = -i(VDD)*$V*1000
  print r_vout_dc r_offset_mv r_pstat_mw

  * 2. DC transfer over the full input range: output range / clipping
  dc VIN 0 $V 0.005
  wrdata $OUT/${TAG}_vtc v(vout)

  * 3. loop gain, Tian / Middlebrook (plots ac1, ac2)
  ac dec 50 1k 2G
  let tv = -v(a)/v(b)
  alter @Vp[acmag] = 0
  alter @Ip[acmag] = 1
  ac dec 50 1k 2G
  let ti  = i(Vp)/(1 - i(Vp))
  let T   = (ac1.tv*ti - 1)/(ac1.tv + ti + 2)
  let tdb = real(db(T))
  let tph = real(180/pi*cph(T))
  meas ac r_fu    when tdb=0
  meas ac r_phu   find tph at=r_fu
$(plan_meas T)
  let r_pm = 180 + r_phu
  print r_pm
  wrdata $OUT/${TAG}_T tdb tph

  * 4. closed-loop gain vout/vin with the probe off (plot ac3)
  alter @Ip[acmag] = 0
  alter @VIN[acmag] = 1
  ac dec 50 1k 2G
  let g   = -v(vout)/v(vin)
  let gdb = real(db(g))
  let gph = real(180/pi*cph(g))
  let gd  = real(-deriv(cph(g))/(2*pi))
  meas ac r_gdc     find gdb at=100e3
  let t3 = r_gdc - 3
  meas ac r_f3db    when gdb=\$&t3 fall=1
$(plan_meas G)
  wrdata $OUT/${TAG}_G gdb gph gd

  * 5. large-signal step ($vlo <-> $vhi V in, 1 ns edges) into the pad load: slew rate
  * VIN's PULSE sits at VDD/2 for op/dc/ac; switch it to the full-scale step only now
  alter @VIN[pulse] = [ $vlo $vhi 20n 1n 1n 200n 400n ]
  tran 0.05n 420n
  let dvdt = deriv(v(vout))/1e6
  meas tran r_sr_fall min dvdt from=15n to=215n
  meas tran r_sr_rise max dvdt from=215n to=420n
  wrdata $OUT/${TAG}_step v(vout)
.endc
.end
EOT
}

# run_deck DECK LOG: one ngspice batch run; never aborts the caller
run_deck() { ngspice -b "$1" > "$2" 2>&1 || echo "  run failed: see $2"; }

# throttle JOBS: wait until fewer than JOBS background runs are active
throttle() { while [ "$(jobs -rp | wc -l)" -ge "$1" ]; do wait -n 2>/dev/null || sleep 0.2; done; }

