v {xschem version=3.4.4 file_version=1.2
}
G {}
K {}
V {}
S {}
E {}
B 2 90 -1010 890 -610 {flags=graph
y1=0.2
y2=3.1
ypos1=0
ypos2=2
divy=5
subdivy=1
unity=1
x1=0
x2=4e-07
divx=5
subdivx=1
xlabmag=1.0
ylabmag=1.0
node="vout
vin"
color="4 7"
dataset=-1
unitx=1
logx=0
logy=0
}
T {DAC has output resistance of 5.1 kOhm
See tb_dac_rout.sch} 90 -480 0 0 0.3 0.3 {}
T {sr_fall = -1.269298e+02 at= 2.805000e-08
sr_rise = 9.326267e+01 at= 2.284500e-07} 90 -600 0 0 0.4 0.4 {}
N 680 -310 730 -310 {
lab=VOUT}
N 90 -330 130 -330 {
lab=VIN}
N 490 -330 490 -310 {
lab=#net1}
N 490 -310 620 -310 {
lab=#net1}
N 70 -240 70 -220 {
lab=VDD}
N 150 -240 150 -220 {
lab=VIN}
C {lab_pin.sym} 730 -310 0 1 {name=p1 sig_type=std_logic lab=VOUT}
C {lab_pin.sym} 90 -330 0 0 {name=p2 lab=VIN}
C {parax_cap.sym} 700 -300 0 0 {name=C1 gnd=0 value=2.5p m=1}
C {res.sym} 650 -310 1 0 {name=R1
value=500
footprint=1206
device=resistor
m=1}
C {res.sym} 160 -330 1 0 {name=ROUT_DAC
value=5100
footprint=1206
device=resistor
m=1}
C {buffer_parax.sym} 340 -300 0 0 {name=x1}
C {lab_pin.sym} 490 -290 0 1 {name=p4 sig_type=std_logic lab=VDD}
C {gnd.sym} 490 -270 0 0 {name=l1 lab=GND}
C {parax_cap.sym} 590 -300 0 0 {name=C2 gnd=0 value=2.5p m=1}
C {title.sym} 190 -50 0 0 {name=l2 author="Judy Yu, Gracia Xia"}
C {devices/code_shown.sym} 830 -470 0 0 {name=MODELS only_toplevel=true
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
C {code_shown.sym} 830 -270 0 0 {name=SLEW_RATE only_toplevel=false value=".option wnflag=1

.control
  tran 0.1n 400n
  let dvdt = deriv(v(vout)) / 1e6           $ V/us
  meas tran sr_fall min dvdt from=15n to=200n
  meas tran sr_rise max dvdt from=200n to=400n
  meas tran t_fall trig v(vout) val=2.5 fall=1 targ v(vout) val=0.8 fall=1
  write tb_slew_rate_parax.raw v(vout) v(vin)
.endc
"
spice_ignore=false}
C {lab_pin.sym} 70 -240 0 1 {name=p3 sig_type=std_logic lab=VDD}
C {vsource.sym} 70 -190 0 0 {name=VDD value=3.3 savecurrent=false}
C {gnd.sym} 70 -160 0 0 {name=l4 lab=GND}
C {vsource.sym} 150 -190 0 0 {name=VIN value="0 PULSE(0.2 3.1 20n 1n 1n 200n 400n)" savecurrent=false}
C {gnd.sym} 150 -160 0 0 {name=l3 lab=GND}
C {lab_pin.sym} 150 -240 0 1 {name=p8 sig_type=std_logic lab=VIN}
C {launcher.sym} 750 -560 0 0 {name=h5
descr="load waves" 
tclcommand="xschem raw_read $netlist_dir/tb_slew_rate_parax.raw tran"
}
