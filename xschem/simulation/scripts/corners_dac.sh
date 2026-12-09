#!/usr/bin/env bash
# corners_dac.sh: process x temperature x supply corners for the DAC
set -e
mkdir -p corners_dac/
cp .spiceinit corners_dac/ 2>/dev/null || true
for c in tt ss ff; do
  case $c in
    tt) mos=typical; res=res_typical ;;
    ss) mos=ss;      res=res_ss ;;
    ff) mos=ff;      res=res_ff ;;
  esac
  for t in -40 27 125; do
    f=corners_dac/tb_${c}_T${t}.spice
    # swap model sections, drop the old .control block and .end
    sed -e "s/sm141064.ngspice typical\s*$/sm141064.ngspice $mos/" \
        -e "s/sm141064.ngspice res_typical\s*$/sm141064.ngspice $res/" \
        -e '/^\.control/,/^\.endc/d' -e '/^\.end\s*$/d' \
        /home/j542yu/Documents/ece298a-msk-modem/xschem/simulation/tb_analog_top.spice > $f
    cat >> $f <<EOF
.temp $t
.control
  set wr_singlescale
  set wr_vecnames
  foreach v 3.0 3.3 3.6
    alter Vhi dc = \$v
    dc Vcode 0 255 1
    wrdata corners_dac/${c}_T${t}_V\$v v(veq)
  end
.endc
.end
EOF
    (ngspice -b $f > ${f%.spice}.log 2>&1)
  done
done
echo "done: $(ls corners_dac | grep -c _V) result files in corners_dac/"
