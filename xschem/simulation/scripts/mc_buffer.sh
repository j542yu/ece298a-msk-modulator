#!/usr/bin/env bash
# mc_buffer.sh [N] [mode]: Monte Carlo of the op-amp loop gain and output offset at TT, 27 C, 3.3 V.
#   mode = mm   : mismatch only     (sw_stat_global=0, sw_stat_mismatch=1)  [default]
#          glob : global only       (sw_stat_global=1, sw_stat_mismatch=0)
#          all  : both, most realistic (PDK default)
# Run from xschem/simulation (after netlisting tb_buffer_ac.sch) so .spiceinit and relative paths resolve.
# mc_skew stays at the PDK default; it scales all random parameters.
#
# Usage for 200 runs:
# bash mc_buffer.sh 200 mm     # mismatch only (default): offset is the main result
# bash mc_buffer.sh 200 all    # both on (PDK default)
# bash mc_buffer.sh 200 glob   # global only
# Per-run loop gain curves: mc_buffer_<mode>/mc_<i> (freq, Tdb, Tph)
# Summary table: mc_buffer_<mode>/summary.txt, with mean / sigma / min / max printed at the end

set -e
N=${1:-200}
MODE=${2:-mm}
NET=tb_buffer_ac.spice
case $MODE in
  mm)   G=0; M=1 ;;
  glob) G=1; M=0 ;;
  all)  G=1; M=1 ;;
  *) echo "mode must be mm, glob or all"; exit 1 ;;
esac
OUT=../sim_runs/mc_buffer_$MODE
mkdir -p $OUT
rm -f $OUT/mc_* $OUT/log_* $OUT/summary.txt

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

SUM=$OUT/summary.txt
echo "run vout_V offset_mV fu_MHz T5M_dB PM_deg" > $SUM
for i in $(seq 1 $N); do
  f=$OUT/tb_mc_$i.spice
  sed -e "s#[^ ]*/design\.ngspice#$DESIGN_MC#" \
      -e "s/sm141064.ngspice typical\s*$/sm141064.ngspice statistical/" \
      -e "s/sm141064.ngspice res_typical\s*$/sm141064.ngspice res_statistical/" \
      -e "s/sm141064.ngspice mimcap_typical\s*$/sm141064.ngspice mimcap_statistical/" \
      -e '/^\.control/,/^\.endc/d' -e '/^\.end\s*$/d' \
      $NET > $f
  cat >> $f <<EOT
.option seed=$i
.control
  set wr_singlescale
  set wr_vecnames
  op
  print v(a)
  ac dec 50 1k 2G
  let tv = -v(a)/v(b)
  alter @Vp[acmag] = 0
  alter @Ip[acmag] = 1
  ac dec 50 1k 2G
  let ti = i(Vp)/(1 - i(Vp))
  let T   = (ac1.tv*ti - 1)/(ac1.tv + ti + 2)
  let tdb = real(db(T))
  let tph = real(180/pi*cph(T))
  meas ac fu  when tdb=0
  meas ac phu find tph at=fu
  meas ac t5m find tdb at=5e6
  let pm = 180 + phu
  print pm
  wrdata $OUT/mc_$i tdb tph
.endc
.end
EOT
  log=$OUT/log_$i.txt
  ngspice -b $f > $log 2>&1 || echo "run $i failed, see $log"
  va=$(awk '/^v\(a\) /{print $3; exit}' $log)
  off=$(awk -v v="$va" 'BEGIN{if(v!="") printf "%.2f", (v-1.65)*1000}')
  fu=$(awk '/^fu /{printf "%.1f", $3/1e6}' $log)
  t5=$(awk '/^t5m /{printf "%.1f", $3}' $log)
  pm=$(awk '/^pm /{printf "%.1f", $3}' $log)
  echo "$i ${va:-FAIL} ${off:-FAIL} ${fu:-FAIL} ${t5:-FAIL} ${pm:-FAIL}" >> $SUM
  [ "$i" -gt 1 ] && rm -f $f      # keep run 1's netlist for checking
  [ $((i % 20)) -eq 0 ] && echo "  $i / $N"
done
echo "done: $(ls $OUT | grep -c '^mc_[0-9]*$') result files in $OUT/"
awk 'NR>1 && $3!="FAIL"{n++; for(c=3;c<=6;c++){s[c]+=$c; q[c]+=$c*$c; if(n==1||$c<mn[c])mn[c]=$c; if(n==1||$c>mx[c])mx[c]=$c}}
END{if(n==0){print "no successful runs"; exit}
split("x x offset_mV fu_MHz T5M_dB PM_deg",h," ");
for(c=3;c<=6;c++){m=s[c]/n; sd=sqrt(q[c]/n-m*m); printf "%-10s mean %8.2f  sigma %7.2f  min %8.2f  max %8.2f\n",h[c],m,sd,mn[c],mx[c]}
printf "(%d successful runs)\n", n}' $SUM

