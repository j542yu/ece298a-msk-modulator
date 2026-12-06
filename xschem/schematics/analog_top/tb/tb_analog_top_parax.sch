v {xschem version=3.4.4 file_version=1.2
}
G {}
K {}
V {}
S {}
E {}
L 9 1050 -1330 1050 -580 {}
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
T {Expected output for comparison (no parax)} 1170 -1180 0 0 0.4 0.4 {}
T {SPICE from layout} 430 -1190 0 0 0.4 0.4 {}
N 230 -720 230 -700 {
lab=VDD}
N 350 -720 350 -700 {
lab=code}
N 330 -1150 330 -1010 {bus=true
lab=B[4:0]}
N 340 -1120 370 -1120 {
lab=B[0]}
N 340 -1090 370 -1090 {
lab=B[1]}
N 340 -1060 370 -1060 {
lab=B[2]}
N 340 -1030 370 -1030 {
lab=B[3]}
N 340 -1000 370 -1000 {
lab=B[4]}
N 280 -960 280 -760 {bus=true
lab=T[6:0]}
N 290 -970 370 -970 {
lab=T[0]}
N 290 -940 370 -940 {
lab=T[1]}
N 290 -910 370 -910 {
lab=T[2]}
N 290 -880 370 -880 {
lab=T[3]}
N 290 -850 370 -850 {
lab=T[4]}
N 290 -820 370 -820 {
lab=T[5]}
N 290 -790 370 -790 {
lab=T[6]}
N 780 -1120 820 -1120 {
lab=parax_out}
N 690 -1120 720 -1120 {
lab=#net1}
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
  let veq = 3.3 - (1.5*(1.65 - v(parax_out)) + 1.65)
<<<<<<< HEAD:xschem/tb_analog_top_parax.sch
  wrdata tb_analog_top.txt v(veq) v(parax_out)
  write tb_analog_top.raw v(parax_out) v(dac_sch_out) v(veq)
=======
  wrdata tb_analog_top_parax.txt v(veq)
  write tb_analog_top_parax.raw all
>>>>>>> op_amp:xschem/schematics/analog_top/tb/tb_analog_top_parax.sch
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
<<<<<<< HEAD:xschem/tb_analog_top_parax.sch
C {dac_5_3.sym} 1370 -920 0 0 {name=x2
=======
C {dac.sym} 1460 -1040 0 0 {name=x2
>>>>>>> op_amp:xschem/schematics/analog_top/tb/tb_analog_top_parax.sch
spice_ignore=false}
C {ipin.sym} 1220 -930 0 0 {name=x15 lab="B[4:0]"
spice_ignore=false}
C {ipin.sym} 1220 -910 0 0 {name=x16 lab="T[6:0]"
spice_ignore=false}
C {lab_pin.sym} 1520 -930 0 1 {name=x17 lab="DAC_SCH_OUT"
spice_ignore=false}
C {gnd.sym} 1410 -880 0 0 {name=x18
spice_ignore=false}
C {analog_top_parax.sym} 530 -970 0 0 {name=x1}
C {lab_pin.sym} 590 -750 0 0 {name=p3 lab=VDD}
C {gnd.sym} 620 -750 0 0 {name=l2 lab=GND}
C {lab_pin.sym} 330 -1150 0 0 {lab=B[4:0]}
C {bus_tap.sym} 330 -1130 1 0 {name=l1 lab=[0]}
C {bus_tap.sym} 330 -1100 1 0 {name=l3 lab=[1]}
C {bus_tap.sym} 330 -1070 1 0 {name=l6 lab=[2]}
C {bus_tap.sym} 330 -1040 1 0 {name=l7 lab=[3]}
C {bus_tap.sym} 330 -1010 1 0 {name=l8 lab=[4]}
C {lab_pin.sym} 280 -760 0 0 {name=p1 lab=T[6:0]}
C {bus_tap.sym} 280 -960 0 0 {name=l9 lab=[0]}
C {bus_tap.sym} 280 -930 0 0 {name=l10 lab=[1]}
C {bus_tap.sym} 280 -900 0 0 {name=l11 lab=[2]}
C {bus_tap.sym} 280 -870 0 0 {name=l12 lab=[3]}
C {bus_tap.sym} 280 -840 0 0 {name=l13 lab=[4]}
C {bus_tap.sym} 280 -810 0 0 {name=l14 lab=[5]}
C {bus_tap.sym} 280 -780 0 0 {name=l15 lab=[6]}
C {lab_pin.sym} 820 -1120 0 1 {name=p4 sig_type=std_logic lab=parax_out}
C {res.sym} 750 -1120 1 0 {name=R1
value=500
footprint=1206
device=resistor
m=1}
C {parax_cap.sym} 690 -1110 0 0 {name=C1 gnd=0 value=2.5p m=1}
C {parax_cap.sym} 800 -1110 0 0 {name=C2 gnd=0 value=2.5p m=1}
