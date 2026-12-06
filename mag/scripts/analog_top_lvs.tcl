netgen -batch lvs \
  "/home/j542yu/Documents/ece298a-msk-modulator/mag/spice/analog_top.lvs.spice analog_top" \
  "/home/j542yu/Documents/ece298a-msk-modulator/xschem/simulation/analog_top_no_cap.spice analog_top_no_cap" \
  "$PDK_ROOT/gf180mcuD/libs.tech/netgen/gf180mcuD_setup.tcl" \
  lvs_reports/analog_top.report
