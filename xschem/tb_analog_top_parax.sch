v {xschem version=3.4.4 file_version=1.2
}
G {}
K {}
V {}
S {}
E {}
L 9 1140 -1450 1140 -700 {}
B 2 800 -650 1600 -250 {flags=graph
y1=6.4e-10
y2=2.8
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
hilight_wave=0}
T {Expected output for comparison (no parax)} 1260 -1300 0 0 0.4 0.4 {}
T {SPICE from extracted parasitics} 410 -1320 0 0 0.4 0.4 {}
N 120 -850 120 -830 {
lab=VDD}
N 240 -850 240 -830 {
lab=code}
N 950 -1080 950 -1060 {
lab=PARAX_OUT}
N 110 -1150 140 -1150 {
lab=B[0]}
N 110 -1130 140 -1130 {
lab=B[1]}
N 110 -1110 140 -1110 {
lab=B[2]}
N 110 -1090 140 -1090 {
lab=B[3]}
N 110 -1070 140 -1070 {
lab=B[4]}
N 60 -1050 140 -1050 {
lab=T[0]}
N 60 -1030 140 -1030 {
lab=T[1]}
N 60 -1010 140 -1010 {
lab=T[2]}
N 60 -990 140 -990 {
lab=T[3]}
N 60 -970 140 -970 {
lab=T[4]}
N 60 -950 140 -950 {
lab=T[5]}
N 60 -930 140 -930 {
lab=T[6]}
N 50 -1040 50 -880 {bus=true
lab=T[6:0]}
N 100 -1190 100 -1080 {bus=true
lab=B[4:0]}
C {code_shown.sym} 80 -460 0 0 {name=SIM only_toplevel=false value=".option wnflag=1

.control
  set wr_singlescale
  set wr_vecnames
  dc Vcode 0 255 1

  * convert to equivalent DAC voltage without
  * attenuation from buffer to test DNL and INL
  * with same script
  let veq = 1.65 - 1.5*(v(no_parax_out) - 1.65)
  wrdata tb_analog_top.txt v(veq)

  tran 0.1n 5.2u
  * define again since starting tran so ngspice will
  * wipe out veq defined for the dc run
  let veq = 1.65 - 1.5*(v(no_parax_out) - 1.65)
  write tb_analog_top.raw v(no_parax_out) v(dac_sch_out) v(veq) v(x3.vref)
.endc
"}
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
C {dac_5_3_switch_parax.sym} 290 -1040 0 0 {name=x1}
C {lab_pin.sym} 360 -900 3 0 {name=p1 lab=VDD}
C {gnd.sym} 320 -900 0 1 {name=l2 lab=GND}
C {lab_pin.sym} 440 -1150 0 1 {name=p2 sig_type=std_logic lab=DAC_PARAX_OUT}
C {code.sym} 650 -660 0 0 {name=STIMULUS only_toplevel=false value="* ---- DC linearity stimulus: code -> bits ----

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
C {ipin.sym} 1310 -1050 0 0 {name=x15 lab="B_ideal[4:0]"
spice_ignore=false}
C {ipin.sym} 1310 -1030 0 0 {name=x16 lab="T_ideal[6:0]"
spice_ignore=false}
C {lab_pin.sym} 1610 -1050 0 1 {name=x17 lab="DAC_SCH_OUT"
spice_ignore=false}
C {gnd.sym} 1500 -1000 0 0 {name=x18
spice_ignore=false}
C {buffer_parax.sym} 800 -1050 0 0 {name=x3}
C {lab_pin.sym} 650 -1080 0 0 {name=p3 sig_type=std_logic lab=DAC_PARAX_OUT}
C {lab_pin.sym} 950 -1040 2 0 {name=p4 lab=VDD}
C {gnd.sym} 950 -1020 0 0 {name=l1 lab=GND}
C {vsource.sym} 120 -800 0 0 {name=VDD value=3.3 savecurrent=false}
C {gnd.sym} 120 -770 0 1 {name=l4 lab=GND}
C {lab_pin.sym} 120 -850 0 0 {name=p5 lab=VDD}
C {vsource.sym} 240 -800 0 0 {name=Vcode value="0 dc 0 PWL(0 -0.5 5.12u 255.5)" savecurrent=false}
C {gnd.sym} 240 -770 0 1 {name=l5 lab=GND}
C {lab_pin.sym} 240 -850 0 0 {name=p6 lab=code}
C {lab_pin.sym} 950 -1080 0 1 {name=p7 sig_type=std_logic lab=PARAX_OUT}
C {lab_pin.sym} 100 -1180 0 0 {lab=B[4:0]}
C {bus_tap.sym} 100 -1160 1 0 {name=l3 lab=[0]}
C {bus_tap.sym} 100 -1140 1 0 {name=l6 lab=[1]}
C {bus_tap.sym} 100 -1120 1 0 {name=l7 lab=[2]}
C {bus_tap.sym} 100 -1100 1 0 {name=l8 lab=[3]}
C {bus_tap.sym} 100 -1080 1 0 {name=l9 lab=[4]}
C {lab_pin.sym} 50 -890 0 0 {name=p8 lab=T[6:0]}
C {bus_tap.sym} 50 -1040 0 0 {name=l10 lab=[0]}
C {bus_tap.sym} 50 -1020 0 0 {name=l11 lab=[1]}
C {bus_tap.sym} 50 -1000 0 0 {name=l12 lab=[2]}
C {bus_tap.sym} 50 -980 0 0 {name=l13 lab=[3]}
C {bus_tap.sym} 50 -960 0 0 {name=l14 lab=[4]}
C {bus_tap.sym} 50 -940 0 0 {name=l15 lab=[5]}
C {bus_tap.sym} 50 -920 0 0 {name=l16 lab=[6]}
