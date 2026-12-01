netgen -batch lvs \
  "/home/j542yu/Documents/ece298a-msk-modem/mag/spice/dac_5_3.lvs.spice dac_5_3_no_parax" \
  "/home/j542yu/Documents/ece298a-msk-modem/xschem/simulation/dac_5_3.spice dac_5_3" \
  "$PDK_ROOT/gf180mcuD/libs.tech/netgen/gf180mcuD_setup.tcl" \
  lvs_reports/dac_5_3.lvs.report
