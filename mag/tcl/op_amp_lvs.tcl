netgen -batch lvs \
  "/home/j542yu/Documents/ece298a-msk-modem/mag/spice/op_amp_no_cap.lvs.spice op_amp_no_cap" \
  "/home/j542yu/Documents/ece298a-msk-modem/xschem/simulation/op_amp_no_cap.spice op_amp_no_cap" \
  "$PDK_ROOT/gf180mcuD/libs.tech/netgen/gf180mcuD_setup.tcl" \
  lvs_reports/op_amp.report
