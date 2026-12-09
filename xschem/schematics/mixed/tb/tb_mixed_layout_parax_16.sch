v {xschem version=3.4.4 file_version=1.2
}
G {}
K {}
V {}
S {}
E {}
B 2 60 -530 860 -130 {flags=graph
y1=-0.00027
y2=3.5
ypos1=0
ypos2=2
divy=5
subdivy=1
unity=1
x1=1.09374e-05
x2=1.29519e-05
divx=5
subdivx=1
xlabmag=1.0
ylabmag=1.0
node="in_sync_dig
parax_out
out_dig"
color="3 10 12"
dataset=-1
unitx=1
logx=0
logy=0
hilight_wave=1}
N 550 -710 660 -710 {
lab=GND}
N 550 -730 740 -730 {
lab=#net1}
N 800 -730 840 -730 {
lab=parax_out}
C {launcher.sym} 740 -70 0 0 {name=h5
descr="load waves" 
tclcommand="xschem raw_read $netlist_dir/tb_mixed_layout_parax_m_16.raw tran"
}
C {code_shown.sym} 890 -260 0 0 {name=STIMULI only_toplevel=false value=".option wnflag=1

.control
  tran 10n 85us
  meas tran iavg avg i(VAPWR) from=6u to=7u
  let p_avg = -iavg*3.3
  print p_avg
  write tb_mixed_layout_parax_delay.raw v(parax_out) v(VAPWR) v(rst_n) v(output_valid) v(output_valid_dig) v(analog_test) v(data_in) v(in_sync_dig) v(clk) v(enable) v(out_dig) v(if_sel_dig) v(if_select0) v(if_select1)
.endc"}
C {devices/code.sym} 880 -530 0 0 {name=MODELS only_toplevel=true
format="tcleval( @value )"
value="
.include $::180MCU_MODELS/design.ngspice
.lib $::180MCU_MODELS/sm141064.ngspice typical
.lib $::180MCU_MODELS/sm141064.ngspice cap_mim
.lib $::180MCU_MODELS/sm141064.ngspice res_typical
.lib $::180MCU_MODELS/sm141064.ngspice moscap_typical
.lib $::180MCU_MODELS/sm141064.ngspice mimcap_typical
* .lib $::180MCU_MODELS/sm141064.ngspice res_statistical
"}
C {vsource.sym} 740 -610 0 1 {name=VAPWR value=3.3 savecurrent=false}
C {gnd.sym} 740 -580 0 1 {name=l1 lab=GND}
C {ipin.sym} 250 -730 0 0 {name=p1 lab=data_in}
C {ipin.sym} 250 -650 0 0 {name=p2 lab=enable}
C {ipin.sym} 250 -630 0 0 {name=p3 lab=clk}
C {ipin.sym} 250 -610 0 0 {name=p4 lab=rst_n}
C {lab_pin.sym} 840 -730 0 1 {name=p5 sig_type=std_logic lab=parax_out}
C {top_parax.sym} 400 -670 0 0 {name=x1}
C {ipin.sym} 250 -710 0 0 {name=p6 lab=analog_test}
C {lab_pin.sym} 550 -670 0 1 {name=p7 sig_type=std_logic lab=VAPWR}
C {gnd.sym} 660 -710 0 0 {name=l2 lab=GND}
C {lab_pin.sym} 740 -640 0 1 {name=p8 sig_type=std_logic lab=VAPWR}
C {lab_pin.sym} 550 -690 0 1 {name=p9 sig_type=std_logic lab=output_valid}
C {res.sym} 770 -730 1 0 {name=R1
value=500
footprint=1206
device=resistor
m=1}
C {parax_cap.sym} 710 -720 0 0 {name=C1 gnd=0 value=2.5p m=1}
C {parax_cap.sym} 820 -720 0 0 {name=C2 gnd=0 value=2.5p m=1}
C {ipin.sym} 250 -690 0 0 {name=p10 lab=if_select0}
C {ipin.sym} 250 -670 0 0 {name=p11 lab=if_select1}
C {code.sym} 1020 -530 0 0 {name=SIM only_toplevel=false value=".option wnflag=1

.control
  tran 10n 85us
  meas tran iavg avg i(VAPWR) from=6u to=7u
  let p_avg = -iavg*3.3
  print p_avg
  write tb_mixed_layout_parax.raw v(parax_out) v(VAPWR) v(rst_n) v(output_valid) v(output_valid_dig) v(analog_test) v(data_in) v(in_sync_dig) v(clk) v(enable) v(out_dig) v(if_sel_dig) v(if_select0) v(if_select1)
.endc"

spice_ignore=false}
