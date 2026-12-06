v {xschem version=3.4.4 file_version=1.2
}
G {}
K {}
V {}
S {}
E {}
L 9 1160 -1320 1160 -570 {}
B 2 820 -520 1620 -120 {flags=graph
y1=-0.0367258
y2=0.676303
ypos1=0
ypos2=2
divy=5
subdivy=1
unity=1
x1=-1.75095e-07
x2=9.15428e-07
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
hilight_wave=2}
T {Expected output for comparison (no parax)} 1280 -1170 0 0 0.4 0.4 {}
T {SPICE from layout} 430 -1190 0 0 0.4 0.4 {}
N 230 -720 230 -700 {
lab=VDD}
N 350 -720 350 -700 {
lab=code}
N 220 -1020 250 -1020 {
lab=B[0]}
N 220 -1000 250 -1000 {
lab=B[1]}
N 220 -980 250 -980 {
lab=B[2]}
N 220 -960 250 -960 {
lab=B[3]}
N 220 -940 250 -940 {
lab=B[4]}
N 170 -920 250 -920 {
lab=T[0]}
N 170 -900 250 -900 {
lab=T[1]}
N 170 -880 250 -880 {
lab=T[2]}
N 170 -860 250 -860 {
lab=T[3]}
N 170 -840 250 -840 {
lab=T[4]}
N 170 -820 250 -820 {
lab=T[5]}
N 170 -800 250 -800 {
lab=T[6]}
N 140 -910 140 -750 {bus=true
lab=T[6:0]}
N 210 -1060 210 -950 {bus=true
lab=B[4:0]}
N 190 -780 250 -780 {
lab=GND}
N 150 -920 170 -920 {
lab=T[0]}
N 150 -900 170 -900 {
lab=T[1]}
N 150 -880 170 -880 {
lab=T[2]}
N 150 -860 170 -860 {
lab=T[3]}
N 150 -840 170 -840 {
lab=T[4]}
N 150 -820 170 -820 {
lab=T[5]}
N 150 -800 170 -800 {
lab=T[6]}
C {devices/code_shown.sym} 90 -540 0 0 {name=MODELS only_toplevel=true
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
C {launcher.sym} 1460 -60 0 0 {name=h5
descr="load waves" 
tclcommand="xschem raw_read $netlist_dir/tb_analog_top.raw tran"
}
C {vsource.sym} 230 -670 0 0 {name=VDD value=3.3 savecurrent=false}
C {gnd.sym} 230 -640 0 1 {name=l4 lab=GND}
C {lab_pin.sym} 230 -720 0 0 {name=p5 lab=VDD}
C {vsource.sym} 350 -670 0 0 {name=Vcode value="0 dc 0 PWL(0 -0.5 5.12u 255.5)" savecurrent=false}
C {gnd.sym} 350 -640 0 1 {name=l5 lab=GND}
C {lab_pin.sym} 350 -720 0 0 {name=p6 lab=code}
C {code_shown.sym} 90 -330 0 0 {name=SIM only_toplevel=false value=".option wnflag=1

.control
  set wr_singlescale
  set wr_vecnames
  tran 1n 5.2u
  let veq = 3.3 - (1.5*(1.65 - v(no_parax_out)) + 1.65)
<<<<<<< HEAD:xschem/tb_analog_top.sch
  wrdata tb_analog_top.txt v(veq) v(no_parax_out)
=======
  wrdata tb_analog_top.txt v(no_parax_out)
>>>>>>> op_amp:xschem/schematics/analog_top/tb/tb_analog_top.sch
  write tb_analog_top.raw v(no_parax_out) v(dac_sch_out) v(veq)
.endc
"}
C {code.sym} 660 -530 0 0 {name=STIMULUS only_toplevel=false value="* ---- DC linearity stimulus: code -> bits ----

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
<<<<<<< HEAD:xschem/tb_analog_top.sch
C {lab_pin.sym} 210 -1050 0 0 {lab=B[4:0]}
C {bus_tap.sym} 210 -1030 1 0 {name=l3 lab=[0]}
C {bus_tap.sym} 210 -1010 1 0 {name=l6 lab=[1]}
C {bus_tap.sym} 210 -990 1 0 {name=l7 lab=[2]}
C {bus_tap.sym} 210 -970 1 0 {name=l8 lab=[3]}
C {bus_tap.sym} 210 -950 1 0 {name=l9 lab=[4]}
C {lab_pin.sym} 140 -760 0 0 {name=p8 lab=T[6:0]}
C {bus_tap.sym} 140 -910 0 0 {name=l10 lab=[0]}
C {bus_tap.sym} 140 -890 0 0 {name=l11 lab=[1]}
C {bus_tap.sym} 140 -870 0 0 {name=l12 lab=[2]}
C {bus_tap.sym} 140 -850 0 0 {name=l13 lab=[3]}
C {bus_tap.sym} 140 -830 0 0 {name=l14 lab=[4]}
C {bus_tap.sym} 140 -810 0 0 {name=l15 lab=[5]}
C {bus_tap.sym} 140 -790 0 0 {name=l16 lab=[6]}
C {dac_5_3.sym} 1480 -910 0 0 {name=x2
=======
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
C {dac.sym} 1460 -1040 0 0 {name=x2
>>>>>>> op_amp:xschem/schematics/analog_top/tb/tb_analog_top.sch
spice_ignore=false}
C {ipin.sym} 1330 -920 0 0 {name=x15 lab="B[4:0]"
spice_ignore=false}
C {ipin.sym} 1330 -900 0 0 {name=x16 lab="T[6:0]"
spice_ignore=false}
C {lab_pin.sym} 1630 -920 0 1 {name=x17 lab="DAC_SCH_OUT"
spice_ignore=false}
C {gnd.sym} 1520 -870 0 0 {name=x18
spice_ignore=false}
C {analog_top.sym} 400 -890 0 0 {name=x1}
C {lab_pin.sym} 250 -760 0 0 {name=p1 lab=VDD}
C {gnd.sym} 190 -780 0 1 {name=l1 lab=GND}
C {lab_pin.sym} 550 -1020 0 1 {name=p2 lab=no_parax_out}
