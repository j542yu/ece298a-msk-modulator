#!/usr/bin/env bash
# mc_dac.sh [N] [mode] [NETLIST] : Monte Carlo of the DC linearity of DAC + switches + buffer at tt, 27 C, 3.3 V.
#   mode = mm   : mismatch only  (sw_stat_global=0, sw_stat_mismatch=1)
#          glob : global only    (sw_stat_global=1, sw_stat_mismatch=0)
#          all  : both, most realistic (PDK default)                     [default]
# GF180MCU-D has no mismatch model for ppolyf_u_1k, so mismatch varies only the MOSFETs (switches, buffer).
#
# Run from xschem/simulation:
#   JOBS=8 bash scripts/mc_dac.sh 200 all tb_analog_top_parax.spice
#   python3 scripts/mc_summary_dac.py --mode all --md --csv
# Results: $RUNS/mc_dac_<mode>/mc_<i>{,.log}   (RUNS defaults to ../sim_runs)
set -e
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
source "$HERE/dac_deck.sh"
N=${1:-200}
MODE=${2:-all}
NET=${3:-tb_analog_top_parax.spice}
JOBS=${JOBS:-4}
RUNS=${RUNS:-.}
case $MODE in
  mm)   G=0; M=1 ;;
  glob) G=1; M=0 ;;
  all)  G=1; M=1 ;;
  *) echo "mode must be mm, glob or all"; exit 1 ;;
esac
[ -f "$NET" ] || { echo "netlist $NET not found (run from xschem/simulation)"; exit 1; }
OUT=$RUNS/mc_dac_$MODE
mkdir -p $OUT
rm -f $OUT/*
cp .spiceinit $OUT/ 2>/dev/null || true

DESIGN=$(grep -o '[^ ]*/design\.ngspice' "$NET" | head -1)
[ -f "$DESIGN" ] || { echo "cannot find the design.ngspice include in $NET"; exit 1; }
sed -E -e "s/(sw_stat_global[[:space:]]*=[[:space:]]*)[0-9]+/\1$G/" \
       -e "s/(sw_stat_mismatch[[:space:]]*=[[:space:]]*)[0-9]+/\1$M/" \
       "$DESIGN" > $OUT/design_mc.ngspice
DESIGN_MC=$(realpath $OUT/design_mc.ngspice)
echo "mode $MODE: sw_stat_global=$G sw_stat_mismatch=$M"
grep -qE "^[^*]*sw_stat_(global|mismatch)[[:space:]]*=" $OUT/design_mc.ngspice || \
  echo "WARNING: no sw_stat_* assignment found in design.ngspice; switches not applied"

for i in $(seq 1 $N); do
  tag=mc_$i
  dac_deck "$NET" $OUT/$tag.spice $OUT $tag 3.3 27 statistical res_statistical "$DESIGN_MC"
  sed -i "s/^\.temp 27$/.temp 27\n.option seed=$i/" $OUT/$tag.spice
  throttle $JOBS
  ( run_deck $OUT/$tag.spice $OUT/$tag.log; [ $i -gt 1 ] && rm -f $OUT/$tag.spice ) &
  [ $((i % 20)) -eq 0 ] && echo "  started $i / $N"
done
wait
echo "done: $(ls $OUT | grep -c '^mc_[0-9]*$') result files in $OUT/"
python3 "$HERE/mc_summary_dac.py" $OUT --mode $MODE || true

