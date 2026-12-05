v {xschem version=3.4.4 file_version=1.2
}
G {}
K {}
V {}
S {}
E {}
L 9 1140 -1450 1140 -700 {}
B 2 800 -650 1600 -250 {flags=graph
y1=-1.3e-05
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
node="no_parax_out
dac_sch_out
veq"
color="4 10 6"
dataset=-1
unitx=1
logx=0
logy=0
hilight_wave=1}
T {Expected output for comparison (no parax)} 1260 -1300 0 0 0.4 0.4 {}
T {SPICE from layout} 410 -1320 0 0 0.4 0.4 {}
N 210 -850 210 -830 {
lab=VDD}
N 330 -850 330 -830 {
lab=code}
N 200 -1150 230 -1150 {
lab=B[0]}
N 200 -1130 230 -1130 {
lab=B[1]}
N 200 -1110 230 -1110 {
lab=B[2]}
N 200 -1090 230 -1090 {
lab=B[3]}
N 200 -1070 230 -1070 {
lab=B[4]}
N 150 -1050 230 -1050 {
lab=T[0]}
N 150 -1030 230 -1030 {
lab=T[1]}
N 150 -1010 230 -1010 {
lab=T[2]}
N 150 -990 230 -990 {
lab=T[3]}
N 150 -970 230 -970 {
lab=T[4]}
N 150 -950 230 -950 {
lab=T[5]}
N 150 -930 230 -930 {
lab=T[6]}
N 120 -1040 120 -880 {bus=true
lab=T[6:0]}
N 190 -1190 190 -1080 {bus=true
lab=B[4:0]}
N 170 -910 230 -910 {
lab=GND}
N 130 -1050 150 -1050 {
lab=T[0]}
N 130 -1030 150 -1030 {
lab=T[1]}
N 130 -1010 150 -1010 {
lab=T[2]}
N 130 -990 150 -990 {
lab=T[3]}
N 130 -970 150 -970 {
lab=T[4]}
N 130 -950 150 -950 {
lab=T[5]}
N 130 -930 150 -930 {
lab=T[6]}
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
tclcommand="xschem raw_read $netlist_dir/tb_analog_top.raw tran"
}
C {vsource.sym} 210 -800 0 0 {name=VDD value=3.3 savecurrent=false}
C {gnd.sym} 210 -770 0 1 {name=l4 lab=GND}
C {lab_pin.sym} 210 -850 0 0 {name=p5 lab=VDD}
C {vsource.sym} 330 -800 0 0 {name=Vcode value="0 dc 0 PWL(0 -0.5 5.12u 255.5)" savecurrent=false}
C {gnd.sym} 330 -770 0 1 {name=l5 lab=GND}
C {lab_pin.sym} 330 -850 0 0 {name=p6 lab=code}
C {code_shown.sym} 70 -460 0 0 {name=SIM only_toplevel=false value=".option wnflag=1

.control
  set wr_singlescale
  set wr_vecnames
  dc Vcode 0 255 1

  wrdata tb_analog_top.txt v(no_parax_out)

  tran 1n 5.2u
  let veq = 3.3 - (1.5*(1.65 - v(no_parax_out)) + 1.65)
  write tb_analog_top.raw v(no_parax_out) v(dac_sch_out) v(veq)
.endc
"}
C {code.sym} 640 -660 0 0 {name=STIMULUS only_toplevel=false value="* ---- DC linearity stimulus: code -> bits ----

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
C {lab_pin.sym} 190 -1180 0 0 {lab=B[4:0]}
C {bus_tap.sym} 190 -1160 1 0 {name=l3 lab=[0]}
C {bus_tap.sym} 190 -1140 1 0 {name=l6 lab=[1]}
C {bus_tap.sym} 190 -1120 1 0 {name=l7 lab=[2]}
C {bus_tap.sym} 190 -1100 1 0 {name=l8 lab=[3]}
C {bus_tap.sym} 190 -1080 1 0 {name=l9 lab=[4]}
C {lab_pin.sym} 120 -890 0 0 {name=p8 lab=T[6:0]}
C {bus_tap.sym} 120 -1040 0 0 {name=l10 lab=[0]}
C {bus_tap.sym} 120 -1020 0 0 {name=l11 lab=[1]}
C {bus_tap.sym} 120 -1000 0 0 {name=l12 lab=[2]}
C {bus_tap.sym} 120 -980 0 0 {name=l13 lab=[3]}
C {bus_tap.sym} 120 -960 0 0 {name=l14 lab=[4]}
C {bus_tap.sym} 120 -940 0 0 {name=l15 lab=[5]}
C {bus_tap.sym} 120 -920 0 0 {name=l16 lab=[6]}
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
C {analog_top.sym} 380 -1020 0 0 {name=x1}
C {lab_pin.sym} 230 -890 0 0 {name=p1 lab=VDD}
C {gnd.sym} 170 -910 0 1 {name=l1 lab=GND}
C {lab_pin.sym} 530 -1150 0 1 {name=p2 lab=no_parax_out}
