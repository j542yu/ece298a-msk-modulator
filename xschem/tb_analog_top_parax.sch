v {xschem version=3.4.4 file_version=1.2
}
G {}
K {}
V {}
S {}
E {}
L 9 1140 -1450 1140 -700 {}
B 2 800 -650 1600 -250 {flags=graph
y1=0
y2=3.4
ypos1=0
ypos2=2
divy=5
subdivy=1
unity=1
x1=0
x2=5.2e-06
divx=5
subdivx=1
xlabmag=1.0
ylabmag=1.0
node="parax_out
dac_sch_out
veq"
color="4 10 6"
dataset=-1
unitx=1
logx=0
logy=0
hilight_wave=2}
T {Expected output for comparison (no parax)} 1260 -1300 0 0 0.4 0.4 {}
T {SPICE from extracted parasitics} 390 -1410 0 0 0.4 0.4 {}
N 240 -850 240 -830 {
lab=code}
N 130 -1290 130 -1150 {bus=true
lab=B[4:0]}
N 140 -1260 170 -1260 {
lab=B[0]}
N 140 -1230 170 -1230 {
lab=B[1]}
N 140 -1200 170 -1200 {
lab=B[2]}
N 140 -1170 170 -1170 {
lab=B[3]}
N 140 -1140 170 -1140 {
lab=B[4]}
N 80 -1100 80 -900 {bus=true
lab=T[6:0]}
N 90 -1110 170 -1110 {
lab=T[0]}
N 90 -1080 170 -1080 {
lab=T[1]}
N 90 -1050 170 -1050 {
lab=T[2]}
N 90 -1020 170 -1020 {
lab=T[3]}
N 90 -990 170 -990 {
lab=T[4]}
N 90 -960 170 -960 {
lab=T[5]}
N 90 -930 170 -930 {
lab=T[6]}
N 120 -850 120 -830 {
lab=VDD}
C {devices/code_shown.sym} 70 -670 0 0 {name=MODELS only_toplevel=true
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
C {launcher.sym} 1440 -190 0 0 {name=h5
descr="load waves" 
tclcommand="xschem raw_read $netlist_dir/tb_analog_top_parax.raw tran"
}
C {vsource.sym} 120 -800 0 0 {name=VDD value=3.3 savecurrent=false}
C {gnd.sym} 120 -770 0 1 {name=l4 lab=GND}
C {vsource.sym} 240 -800 0 0 {name=Vcode value="0 dc 0 PWL(0 -0.5 5.12u 255.5)" savecurrent=false}
C {gnd.sym} 240 -770 0 1 {name=l5 lab=GND}
C {lab_pin.sym} 240 -850 0 0 {name=p6 lab=code}
C {code_shown.sym} 70 -460 0 0 {name=SIM only_toplevel=false value=".option wnflag=1

.control
  set wr_singlescale
  set wr_vecnames
  dc Vcode 0 255 1
  let veq = 3.3 - (1.5*(1.65 - v(parax_out)) + 1.65)
  wrdata tb_analog_top_parax.txt v(veq)

  tran 1n 5.2u
  let veq = 3.3 - (1.5*(1.65 - v(parax_out)) + 1.65)
  write tb_analog_top_parax.raw all
.endc
"}
C {code.sym} 620 -450 0 0 {name=STIMULUS only_toplevel=false value="* ---- DC linearity stimulus: code -> bits ----

B0 B[0] 0 V = v(VDD)*(floor((v(code)+0.5)/1)  - 2*floor((v(code)+0.5)/2))
B1 B[1] 0 V = v(VDD)*(floor((v(code)+0.5)/2)  - 2*floor((v(code)+0.5)/4))
B2 B[2] 0 V = v(VDD)*(floor((v(code)+0.5)/4)  - 2*floor((v(code)+0.5)/8))
B3 B[3] 0 V = v(VDD)*(floor((v(code)+0.5)/8)  - 2*floor((v(code)+0.5)/16))
B4 B[4] 0 V = v(VDD)*(floor((v(code)+0.5)/16) - 2*floor((v(code)+0.5)/32))

BT0 T[0] 0 V = v(code) > 31.5  ? v(VDD) : 0
BT1 T[1] 0 V = v(code) > 63.5  ? v(VDD) : 0
BT2 T[2] 0 V = v(code) > 95.5  ? v(VDD) : 0
BT3 T[3] 0 V = v(code) > 127.5 ? v(VDD) : 0
BT4 T[4] 0 V = v(code) > 159.5 ? v(VDD) : 0
BT5 T[5] 0 V = v(code) > 191.5 ? v(VDD) : 0
BT6 T[6] 0 V = v(code) > 223.5 ? v(VDD) : 0"}
C {dac_5_3.sym} 1460 -1040 0 0 {name=x2
spice_ignore=false}
C {ipin.sym} 1310 -1050 0 0 {name=x15 lab="B[4:0]"
spice_ignore=false}
C {ipin.sym} 1310 -1030 0 0 {name=x16 lab="T[6:0]"
spice_ignore=false}
C {lab_pin.sym} 1610 -1050 0 1 {name=x17 lab="DAC_SCH_OUT"
spice_ignore=false}
C {gnd.sym} 1500 -1000 0 0 {name=x18
spice_ignore=false}
C {analog_top_parax.sym} 340 -1110 0 0 {name=x1}
C {gnd.sym} 430 -890 0 0 {name=l1 lab=GND}
C {lab_pin.sym} 400 -890 0 0 {name=p1 lab=VDD}
C {lab_pin.sym} 130 -1290 0 0 {lab=B[4:0]}
C {bus_tap.sym} 130 -1270 1 0 {name=l2 lab=[0]}
C {bus_tap.sym} 130 -1240 1 0 {name=l3 lab=[1]}
C {bus_tap.sym} 130 -1210 1 0 {name=l6 lab=[2]}
C {bus_tap.sym} 130 -1180 1 0 {name=l7 lab=[3]}
C {bus_tap.sym} 130 -1150 1 0 {name=l8 lab=[4]}
C {lab_pin.sym} 80 -900 0 0 {name=p5 lab=T[6:0]}
C {bus_tap.sym} 80 -1100 0 0 {name=l9 lab=[0]}
C {bus_tap.sym} 80 -1070 0 0 {name=l10 lab=[1]}
C {bus_tap.sym} 80 -1040 0 0 {name=l11 lab=[2]}
C {bus_tap.sym} 80 -1010 0 0 {name=l12 lab=[3]}
C {bus_tap.sym} 80 -980 0 0 {name=l13 lab=[4]}
C {bus_tap.sym} 80 -950 0 0 {name=l14 lab=[5]}
C {bus_tap.sym} 80 -920 0 0 {name=l15 lab=[6]}
C {lab_pin.sym} 120 -850 0 0 {name=p2 lab=VDD}
C {lab_pin.sym} 500 -1260 0 1 {name=p3 lab=parax_out}
