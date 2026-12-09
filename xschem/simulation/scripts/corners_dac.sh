#!/usr/bin/env bash
# corners_dac.sh [NETLIST] : DC linearity (DNL/INL) of DAC + switches + buffer at the process corners.
#
# Run from xschem/simulation:
#   JOBS=5 bash scripts/corners_dac.sh tb_analog_top_parax.spice
#   python3 scripts/corners_summary_dac.py --md --csv
#
# 5 MOS corners at 27 C and VDD = 3.3 V by default. Resistors follow the MOS corner for ss/ff, typical
# for sf/fs. Add temperatures or supplies with TEMPS / VDDS, e.g.
#   TEMPS="-40 27 125" VDDS="3.0 3.3 3.6" bash scripts/corners_dac.sh
# Results: $RUNS/corners_dac/<corner>_T<temp>_V<vdd>{,.log}   (RUNS defaults to ../sim_runs)
set -e
HERE=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
source "$HERE/dac_deck.sh"
NET=${1:-tb_analog_top_parax.spice}
JOBS=${JOBS:-4}
TEMPS=${TEMPS:-27}
VDDS=${VDDS:-3.3}
RUNS=${RUNS:-.}
OUT=$RUNS/corners_dac
[ -f "$NET" ] || { echo "netlist $NET not found (run from xschem/simulation)"; exit 1; }
mkdir -p $OUT
rm -f $OUT/*
cp .spiceinit $OUT/ 2>/dev/null || true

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
      dac_deck "$NET" $OUT/$tag.spice $OUT $tag $v $t $mos $res
      throttle $JOBS
      run_deck $OUT/$tag.spice $OUT/$tag.log &
      echo "  started $tag"
    done
  done
done
wait
echo "done: $(ls $OUT/*.log | wc -l) logs in $OUT/"
python3 "$HERE/corners_summary_dac.py" $OUT || true

