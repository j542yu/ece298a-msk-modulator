v {xschem version=3.4.4 file_version=1.2
}
G {}
K {}
V {}
S {}
E {}
B 2 240 -1410 1040 -1010 {flags=graph
y1=0.54
y2=2.8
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
B 2 1070 -1410 1870 -1010 {flags=graph
y1=-0.68
y2=-0.67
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
N 690 -480 740 -480 {
lab=VOUT}
N 550 -480 590 -480 {
lab=#net1}
N 570 -640 570 -480 {
lab=#net1}
N 250 -640 250 -520 {
lab=#net2}
N 590 -480 630 -480 {
lab=#net1}
N 250 -700 280 -700 {
lab=#net2}
N 570 -700 570 -640 {
lab=#net1}
N 250 -700 250 -640 {
lab=#net2}
N 250 -520 330 -520 {
lab=#net2}
N 150 -520 190 -520 {
lab=#net3}
N 50 -520 90 -520 {
lab=VIN}
N 280 -840 280 -700 {
lab=#net2}
N 340 -840 340 -700 {
lab=#net1}
N 340 -700 570 -700 {
lab=#net1}
N 270 -300 270 -280 {
lab=VDD}
N 180 -300 180 -280 {
lab=VIN}
N 140 -440 300 -440 {
lab=VREF}
N 190 -440 190 -430 {
lab=VREF}
N 170 -380 170 -370 {
lab=GND}
N 250 -460 250 -440 {
lab=VREF}
N 300 -440 330 -440 {
lab=VREF}
N 60 -440 80 -440 {
lab=VDD}
N 50 -440 60 -440 {
lab=VDD}
N 320 -380 320 -360 {
lab=GND}
C {title.sym} 180 -60 0 0 {name=l2 author="Judy Yu, Gracia Xia"}
C {code_shown.sym} 880 -310 0 0 {name=OP only_toplevel=false value=".option wnflag=1

.control
  op
  print v(vout) v(x1.tail) v(x1.n1) v(x1.n2) v(x1.vb)
  show m : id vgs vds vth vdsat gm gds
.endc
"
spice_ignore=false}
C {devices/code_shown.sym} 880 -690 0 0 {name=MODELS only_toplevel=true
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
C {code_shown.sym} 880 -490 0 0 {name=VTC only_toplevel=false value=".option wnflag=1

.control
  dc VIN 0 3.3 0.001
  let deriv_vout = deriv(v(vout))
  write tb_op_amp_dc_inverting.raw v(vin) v(vout) deriv_vout
.endc
"
spice_ignore=false}
C {launcher.sym} 1740 -970 0 0 {name=h5
descr="load waves" 
tclcommand="xschem raw_read $netlist_dir/tb_op_amp_dc_inverting.raw dc"
}
C {op_amp.sym} 420 -480 0 0 {name=x1}
C {gnd.sym} 450 -370 0 0 {name=l1 lab=GND}
C {lab_pin.sym} 740 -480 0 1 {name=p1 sig_type=std_logic lab=VOUT}
C {lab_pin.sym} 50 -520 0 0 {name=p2 lab=VIN}
C {lab_pin.sym} 450 -390 0 1 {name=p5 sig_type=std_logic lab=VDD}
C {parax_cap.sym} 710 -470 0 0 {name=C1 gnd=0 value=5p m=1}
C {res.sym} 660 -480 1 0 {name=R1
value=500
footprint=1206
device=resistor
m=1}
C {symbols/ppolyf_u_1k.sym} 310 -700 3 0 {name=R2
W=2e-6
L=13.4e-6
model=ppolyf_u_1k
spiceprefix=X
m=1}
C {symbols/ppolyf_u_1k.sym} 220 -520 3 0 {name=R3
W=2e-6
L=10e-6
model=ppolyf_u_1k
spiceprefix=X
m=1}
C {res.sym} 120 -520 1 0 {name=ROUT_DAC
value=5100
footprint=1206
device=resistor
m=1}
C {gnd.sym} 220 -500 0 0 {name=l6 lab=GND}
C {gnd.sym} 310 -680 0 0 {name=l7 lab=GND}
C {symbols/cap_mim_2f0fF.sym} 310 -840 3 0 {name=C2
W=27.4e-6
L=27.4e-6
model=cap_mim_2f0fF
spiceprefix=X
m=1}
C {lab_pin.sym} 270 -300 0 1 {name=p3 sig_type=std_logic lab=VDD}
C {vsource.sym} 180 -250 0 0 {name=VIN value=1.65 savecurrent=false}
C {gnd.sym} 180 -220 0 0 {name=l3 lab=GND}
C {lab_pin.sym} 180 -300 0 1 {name=p8 sig_type=std_logic lab=VIN}
C {vsource.sym} 270 -250 0 0 {name=VDD value=3.3 savecurrent=false}
C {gnd.sym} 270 -220 0 0 {name=l4 lab=GND}
C {lab_pin.sym} 250 -460 2 0 {name=p7 sig_type=std_logic lab=VREF}
C {symbols/ppolyf_u_1k.sym} 110 -440 3 0 {name=R4
W=2e-6
L=40e-6
model=ppolyf_u_1k
spiceprefix=X
m=1}
C {symbols/ppolyf_u_1k.sym} 170 -410 2 1 {name=R5
W=2e-6
L=40e-6
model=ppolyf_u_1k
spiceprefix=X
m=1}
C {lab_pin.sym} 50 -440 0 0 {name=p10 lab=VDD}
C {gnd.sym} 170 -370 0 0 {name=l8 lab=GND}
C {gnd.sym} 150 -410 0 1 {name=l9 lab=GND}
C {gnd.sym} 110 -420 0 1 {name=l10 lab=GND}
C {gnd.sym} 320 -360 0 0 {name=l11 lab=GND}
C {symbols/cap_mim_2f0fF.sym} 320 -410 2 0 {name=C3
W=54.8e-6
L=27.4e-6
model=cap_mim_2f0fF
spiceprefix=X
m=1}
