#!/usr/bin/env bash
# corners_buffer.sh [NETLIST] : process x temperature x supply corners of the buffer, checking the
# buffer requirements (stability, output range, slew, in-band flatness and delay) at every corner.
#
# Run from xschem/simulation after netlisting the AC testbench:
#   bash scripts/corners_buffer.sh tb_buffer_ac_parax.spice        # post-layout (default)
#   JOBS=8 bash scripts/corners_buffer.sh tb_buffer_ac.spice       # schematic, 8 runs in parallel
# then summarise:
#   python3 scripts/corners_summary_buffer.py --md --csv
#
# 5 MOS corners at 27 C and VDD = 3.3 V by default (5 runs). Resistors follow the MOS corner for ss/ff,
# typical for the skewed sf/fs corners. To add temperatures or supplies, set TEMPS / VDDS, e.g.
#   TEMPS="-40 27 125" VDDS="3.0 3.3 3.6" bash scripts/corners_buffer.sh
# VIN's DC level and the step levels scale with VDD, as the on-chip Vref divider does.
# Results: corners_buffer/<corner>_T<temp>_V<vdd>{.log,_T,_G,_vtc,_step}
set -e
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
source "$HERE/buffer_deck.sh"
NET=${1:-tb_buffer_ac_parax.spice}
JOBS=${JOBS:-4}
TEMPS=${TEMPS:-27}
VDDS=${VDDS:-3.3}
OUT=corners_buffer
[ -f "$NET" ] || { echo "netlist $NET not found (run from xschem/simulation)"; exit 1; }
mkdir -p $OUT
rm -f $OUT/*
cp .spiceinit $OUT/ 2>/dev/null || true

n=0
for c in tt ss ff sf fs; do
  case $c in
    tt) mos=typical; res=res_typical ;;
    ss) mos=ss;      res=res_ss ;;
    ff) mos=ff;      res=res_ff ;;
    sf) mos=sf;      res=res_typical ;;
    fs) mos=fs;      res=res_typical ;;
  esac
  for t in $TEMPS; do
    for v in $VDDS; do
      tag=${c}_T${t}_V${v}
      buffer_deck "$NET" $OUT/$tag.spice $OUT $tag $v $t $mos $res
      throttle $JOBS
      run_deck $OUT/$tag.spice $OUT/$tag.log &
      n=$((n + 1)); echo "  started $tag ($n)"
    done
  done
done
wait
echo "done: $(ls $OUT/*.log | wc -l) logs in $OUT/"
python3 "$HERE/corners_summary_buffer.py" $OUT || true

