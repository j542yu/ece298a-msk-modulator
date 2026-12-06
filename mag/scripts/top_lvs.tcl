netgen -batch lvs \
  "/home/j542yu/Documents/ece298a-msk-modulator/mag/spice/tt_um_ece298a_msk_modulator.lvs.spice tt_um_ece298a_msk_modulator" \
  "/home/j542yu/Documents/ece298a-msk-modulator/xschem/simulation/top_lvs.spice top_lvs" \
  "$PDK_ROOT/gf180mcuD/libs.tech/netgen/gf180mcuD_setup.tcl" \
  lvs_reports/top_lvs.report
