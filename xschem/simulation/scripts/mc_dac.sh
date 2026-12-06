#!/usr/bin/env bash
# mc_dac.sh [N] [mode]: Monte Carlo of the DAC DC sweep at TT, 27 C, 3.3 V.
#   mode = mm   : mismatch only     (sw_stat_global=0, sw_stat_mismatch=1)  [default]
#          glob : global only       (sw_stat_global=1, sw_stat_mismatch=0)
#          all  : both, most realistic (PDK default)
# Run from xschem/simulation so .spiceinit and relative paths resolve.
# mc_skew stays at the PDK default; it scales all random parameters.
# 
# Usage for 200 runs:
# bash mc_dac.sh 200 mm     # mismatch only (default): sw_stat_global=0, sw_stat_mismatch=1
# bash mc_dac.sh 200 all    # both on (PDK default)
# bash mc_dac.sh 200 glob   # global only
# python3 mc_dac_summary.py 'mc_dac_all/mc_*' --plot --md mc_dac_all.md

set -e
N=${1:-200}
MODE=${2:-mm}
NET=tb_analog_top.spice
case $MODE in
  mm)   G=0; M=1 ;;
  glob) G=1; M=0 ;;
  all)  G=1; M=1 ;;
  *) echo "mode must be mm, glob or all"; exit 1 ;;
esac
OUT=../sim_runs/mc_dac_$MODE
mkdir -p $OUT
rm -f $OUT/mc_* $OUT/log_*

# Local copy of design.ngspice with the two statistical switches set.
DESIGN=$(grep -o '[^ ]*/design\.ngspice' $NET | head -1)
[ -f "$DESIGN" ] || { echo "cannot find design.ngspice include in $NET"; exit 1; }
sed -E -e "s/(sw_stat_global[[:space:]]*=[[:space:]]*)[0-9]+/\1$G/" \
       -e "s/(sw_stat_mismatch[[:space:]]*=[[:space:]]*)[0-9]+/\1$M/" \
       "$DESIGN" > $OUT/design_mc.ngspice
DESIGN_MC=$(realpath $OUT/design_mc.ngspice)
echo "mode $MODE: sw_stat_global=$G sw_stat_mismatch=$M"
grep -nE "^[^*]*sw_stat_(global|mismatch)[[:space:]]*=" $OUT/design_mc.ngspice || \
  echo "WARNING: no sw_stat_* assignment found in design.ngspice; switches not applied"

for i in $(seq 1 $N); do
  f=$OUT/tb_mc_$i.spice
  sed -e "s#[^ ]*/design\.ngspice#$DESIGN_MC#" \
      -e "s/sm141064.ngspice typical\s*$/sm141064.ngspice statistical/" \
      -e "s/sm141064.ngspice res_typical\s*$/sm141064.ngspice res_statistical/" \
      -e '/^\.control/,/^\.endc/d' -e '/^\.end\s*$/d' \
      $NET > $f
  cat >> $f <<EOT
.option seed=$i
.control
  set wr_singlescale
  set wr_vecnames
  dc Vcode 0 255 1
  let veq = 1.65 - 1.5*(v(no_parax_out) - 1.65)
  wrdata $OUT/mc_$i v(veq)
.endc
.end
EOT
  ngspice -b $f > $OUT/log_$i.txt 2>&1 || echo "run $i failed, see $OUT/log_$i.txt"
  [ "$i" -gt 1 ] && rm -f $f      # keep run 1's netlist for checking
  [ $((i % 20)) -eq 0 ] && echo "  $i / $N"
done
echo "done: $(ls $OUT | grep -c '^mc_[0-9]*$') result files in $OUT/"

