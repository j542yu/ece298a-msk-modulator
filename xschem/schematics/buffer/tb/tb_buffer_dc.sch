v {xschem version=3.4.4 file_version=1.2
}
G {}
K {}
V {}
S {}
E {}
B 2 30 -1160 830 -760 {flags=graph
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
hilight_wave=1}
B 2 860 -1160 1660 -760 {flags=graph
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
T {v(vout) = 1.650089e+00
v(x1.x1.tail) = 2.537052e+00
v(x1.x1.n1) = 8.440109e-01
v(x1.x1.n2) = 8.434696e-01
v(x1.x1.vb) = 2.361283e+00

p_avg = 4.531510e-03} 460 -350 0 0 0.4 0.4 {}
T {DAC has output resistance of 5.1 kOhm
See tb_dac_rout.sch} 100 -660 0 0 0.3 0.3 {}
N 690 -490 740 -490 {
lab=VOUT}
N 100 -510 140 -510 {
lab=VIN}
N 270 -300 270 -280 {
lab=VDD}
N 180 -300 180 -280 {
lab=VIN}
N 500 -510 500 -490 {
lab=#net1}
N 500 -490 630 -490 {
lab=#net1}
C {title.sym} 180 -60 0 0 {name=l2 author="Judy Yu, Gracia Xia"}
C {code_shown.sym} 880 -310 0 0 {name=OP only_toplevel=false value=".option wnflag=1

.control
  op
  show m : id vgs vds vth vdsat gm gds
  print v(vout) v(x1.x1.tail) v(x1.x1.n1) v(x1.x1.n2) v(x1.x1.vb)
  print -i(VDD)*3.3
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
  write tb_buffer_dc_parax.raw all
.endc
"
spice_ignore=false}
C {launcher.sym} 1530 -720 0 0 {name=h5
descr="load waves" 
tclcommand="xschem raw_read $netlist_dir/tb_buffer_dc_parax.raw dc"
}
C {lab_pin.sym} 740 -490 0 1 {name=p1 sig_type=std_logic lab=VOUT}
C {lab_pin.sym} 100 -510 0 0 {name=p2 lab=VIN}
C {parax_cap.sym} 710 -480 0 0 {name=C1 gnd=0 value=2.5p m=1}
C {res.sym} 660 -490 1 0 {name=R1
value=500
footprint=1206
device=resistor
m=1}
C {res.sym} 170 -510 1 0 {name=ROUT_DAC
value=5100
footprint=1206
device=resistor
m=1}
C {lab_pin.sym} 270 -300 0 1 {name=p3 sig_type=std_logic lab=VDD}
C {vsource.sym} 180 -250 0 0 {name=VIN value=1.65 savecurrent=false}
C {gnd.sym} 180 -220 0 0 {name=l3 lab=GND}
C {lab_pin.sym} 180 -300 0 1 {name=p8 sig_type=std_logic lab=VIN}
C {vsource.sym} 270 -250 0 0 {name=VDD value=3.3 savecurrent=false}
C {gnd.sym} 270 -220 0 0 {name=l4 lab=GND}
C {buffer.sym} 350 -470 0 0 {name=x1}
C {lab_pin.sym} 500 -450 0 1 {name=p4 sig_type=std_logic lab=VDD}
C {gnd.sym} 500 -430 0 0 {name=l1 lab=GND}
C {parax_cap.sym} 600 -480 0 0 {name=C2 gnd=0 value=2.5p m=1}
