netgen -batch lvs \
  "/home/j542yu/Documents/ece298a-msk-modem/mag/spice/tt_um_ece298a_msk_modulator.lvs.spice tt_um_ece298a_msk_modulator_no_parax" \
  "/home/j542yu/Documents/ece298a-msk-modem/xschem/simulation/tt_um_ece298a_msk_modulator_no_parax_separated.spice tt_um_ece298a_msk_modulator_no_parax_separated" \
  "$PDK_ROOT/gf180mcuD/libs.tech/netgen/gf180mcuD_setup.tcl" \
  top_lvs.report
