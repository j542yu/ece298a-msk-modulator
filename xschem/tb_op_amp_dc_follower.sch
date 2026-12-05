v {xschem version=3.4.4 file_version=1.2
}
G {}
K {}
V {}
S {}
E {}
B 2 60 -1230 860 -830 {flags=graph
y1=0.079
y2=3.3
ypos1=0
ypos2=2
divy=5
subdivy=1
unity=1
x1=0
x2=3.3
divx=5
subdivx=1
xlabmag=1.0
ylabmag=1.0
node=vout
color=4
dataset=-1
unitx=1
logx=0
logy=0
sweep=vin
hilight_wave=-1}
B 2 890 -1230 1690 -830 {flags=graph
y1=-3.6e-07
y2=74
ypos1=0
ypos2=2
divy=5
subdivy=1
unity=1
x1=0
x2=3.3
divx=5
subdivx=1
xlabmag=1.0
ylabmag=1.0
node=deriv_vout
color=4
dataset=-1
unitx=1
logx=0
logy=0
sweep=vin
hilight_wave=-1}
T {See buffer.sch for why op amp is not
directly wired as voltage follower
(This aims to demonstrate that)} 180 -720 0 0 0.3 0.3 {}
N 180 -240 180 -220 {
lab=VDD}
N 90 -240 90 -220 {
lab=VIN}
N 500 -470 550 -470 {
lab=VOUT}
N 360 -470 400 -470 {
lab=a}
N 380 -630 380 -470 {
lab=a}
N 60 -630 60 -510 {
lab=a}
N 380 -470 380 -450 {
lab=a}
N 400 -470 440 -470 {
lab=a}
N 60 -510 140 -510 {
lab=a}
N 60 -630 380 -630 {
lab=a}
C {op_amp.sym} 230 -470 0 0 {name=x1}
C {gnd.sym} 260 -360 0 0 {name=l1 lab=GND}
C {lab_pin.sym} 550 -470 0 1 {name=p1 sig_type=std_logic lab=VOUT}
C {title.sym} 180 -60 0 0 {name=l2 author="Judy Yu, Gracia Xia"}
C {lab_pin.sym} 180 -240 0 1 {name=p3 sig_type=std_logic lab=VDD}
C {lab_pin.sym} 260 -380 0 1 {name=p5 sig_type=std_logic lab=VDD}
C {code_shown.sym} 710 -250 0 0 {name=OP only_toplevel=false value=".option wnflag=1

.control
  op
  print v(vout) v(x1.tail) v(x1.n1) v(x1.n2) v(x1.vb)
  show m : id vgs vds vth vdsat gm gds
.endc
"
spice_ignore=false}
C {vsource.sym} 90 -190 0 0 {name=VIN value=1.65 savecurrent=false}
C {gnd.sym} 90 -160 0 0 {name=l3 lab=GND}
C {lab_pin.sym} 90 -240 0 1 {name=p8 sig_type=std_logic lab=VIN}
C {parax_cap.sym} 510 -460 0 0 {name=C1 gnd=0 value=5p m=1}
C {devices/code_shown.sym} 710 -620 0 0 {name=MODELS only_toplevel=true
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
C {res.sym} 470 -470 1 0 {name=R1
value=500
footprint=1206
device=resistor
m=1}
C {lab_pin.sym} 380 -450 0 0 {name=p6 lab=a}
C {code_shown.sym} 710 -420 0 0 {name=VTC only_toplevel=false value=".option wnflag=1

.control
  dc VIN 0 3.3 0.001
  let deriv_vout = deriv(v(vout))
  write tb_op_amp_dc_follower.raw v(vin) v(vout) deriv_vout
.endc
"
spice_ignore=false}
C {vsource.sym} 180 -190 0 0 {name=VDD value=3.3 savecurrent=false}
C {gnd.sym} 180 -160 0 0 {name=l4 lab=GND}
C {lab_pin.sym} 140 -430 0 0 {name=p9 sig_type=std_logic lab=VIN}
C {launcher.sym} 1560 -790 0 0 {name=h5
descr="load waves" 
tclcommand="xschem raw_read $netlist_dir/tb_op_amp_dc_follower.raw dc"
}
