#!/usr/bin/env bash
# run_corners.sh: process x temperature x supply corners for the DAC
set -e
mkdir -p corners
for c in tt ss ff; do
  case $c in
    tt) mos=typical; res=res_typical ;;
    ss) mos=ss;      res=res_ss ;;
    ff) mos=ff;      res=res_ff ;;
  esac
  for t in -40 27 125; do
    f=corners/tb_${c}_T${t}.spice
    # swap model sections, drop the old .control block and .end
    sed -e "s/sm141064.ngspice typical\s*$/sm141064.ngspice $mos/" \
        -e "s/sm141064.ngspice res_typical\s*$/sm141064.ngspice $res/" \
        -e '/^\.control/,/^\.endc/d' -e '/^\.end\s*$/d' \
        tb_dac_ron_switch.spice > $f
    cat >> $f <<EOF
.temp $t
.control
  set wr_singlescale
  set wr_vecnames
  foreach v 3.0 3.3 3.6
    alter Vhi dc = \$v
    dc Vcode 0 255 1
    wrdata ${c}_T${t}_V\$v v(dac_sch_out) v(dac_parax_out)
  end
.endc
.end
EOF
    (cd corners && ngspice -b $(basename $f) > log_${c}_T${t}.txt 2>&1)
  done
done
echo "done: $(ls corners | grep -c _V) result files in corners/"
