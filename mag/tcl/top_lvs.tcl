netgen -batch lvs \
  "/home/j542yu/Documents/ece298a-msk-modem/mag/spice/tt_um_ece298a_msk_modulator.lvs.spice tt_um_ece298a_msk_modulator" \
  "/home/j542yu/Documents/ece298a-msk-modem/xschem/simulation/tt_um_ece298a_msk_modulator_separated_switch.spice tt_um_ece298a_msk_modulator_separated_switch" \
  "$PDK_ROOT/gf180mcuD/libs.tech/netgen/gf180mcuD_setup.tcl" \
  lvs_reports/top_lvs.report
