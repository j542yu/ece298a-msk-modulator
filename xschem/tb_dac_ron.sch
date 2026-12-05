v {xschem version=3.4.4 file_version=1.2
}
G {}
K {}
V {}
S {}
E {}
B 2 1610 -1080 2410 -680 {flags=graph
y1=-0.18963
y2=0.603126
ypos1=0
ypos2=2
divy=5
subdivy=1
unity=1
x1=-6.18623e-08
x2=2.36076e-07
divx=5
subdivx=1
xlabmag=1.0
ylabmag=1.0
node="dac_parax_out
dac_sch_out"
color="4 10"
dataset=-1
unitx=1
logx=0
logy=0
hilight_wave=1}
N 220 -1430 220 -1290 {bus=true
lab=B_parax[4:0]}
N 230 -1400 260 -1400 {
lab=B_parax[0]}
N 230 -1370 260 -1370 {
lab=B_parax[1]}
N 230 -1340 260 -1340 {
lab=B_parax[2]}
N 230 -1310 260 -1310 {
lab=B_parax[3]}
N 230 -1280 260 -1280 {
lab=B_parax[4]}
N 170 -1240 170 -1040 {bus=true
lab=T_parax[6:0]}
N 180 -1250 260 -1250 {
lab=T_parax[0]}
N 180 -1220 260 -1220 {
lab=T_parax[1]}
N 180 -1190 260 -1190 {
lab=T_parax[2]}
N 180 -1160 260 -1160 {
lab=T_parax[3]}
N 180 -1130 260 -1130 {
lab=T_parax[4]}
N 180 -1100 260 -1100 {
lab=T_parax[5]}
N 180 -1070 260 -1070 {
lab=T_parax[6]}
N 1000 -1380 1030 -1380 {
lab=B_parax[0]}
N 1000 -1260 1030 -1260 {
lab=B_parax[1]}
N 1000 -1130 1030 -1130 {
lab=B_parax[2]}
N 1000 -1010 1030 -1010 {
lab=B_parax[3]}
N 1000 -880 1030 -880 {
lab=B_parax[4]}
N 1040 -1410 1040 -890 {bus=true
lab=B_parax[4:0]}
N 1290 -1630 1320 -1630 {
lab=T_parax[0]}
N 1290 -1510 1320 -1510 {
lab=T_parax[1]}
N 1290 -1380 1320 -1380 {
lab=T_parax[2]}
N 1290 -1260 1320 -1260 {
lab=T_parax[3]}
N 1290 -1130 1320 -1130 {
lab=T_parax[4]}
N 1290 -1000 1320 -1000 {
lab=T_parax[5]}
N 1290 -870 1320 -870 {
lab=T_parax[6]}
N 1330 -1670 1330 -880 {bus=true
lab=T_parax[6:0]}
C {title.sym} 160 -50 0 0 {name=l1 author="Judy Yu, Gracia Xia"}
C {code_shown.sym} 80 -460 0 0 {name=SIM only_toplevel=false value=".option wnflag=1

.control
  set wr_singlescale
  set wr_vecnames
  dc Vcode 0 255 1
  wrdata dac_dc_parax.txt v(dac_parax_out)

  tran 0.1n 5.2u
  write tb_dac_tran_parax.raw
.endc
"}
C {dac_5_3_parax.sym} 430 -1250 0 0 {name=x2}
C {lab_pin.sym} 220 -1430 0 0 {lab=B_parax[4:0]}
C {bus_tap.sym} 220 -1410 1 0 {name=l2 lab=[0]}
C {bus_tap.sym} 220 -1380 1 0 {name=l3 lab=[1]}
C {bus_tap.sym} 220 -1350 1 0 {name=l4 lab=[2]}
C {bus_tap.sym} 220 -1320 1 0 {name=l5 lab=[3]}
C {bus_tap.sym} 220 -1290 1 0 {name=l6 lab=[4]}
C {lab_pin.sym} 170 -1040 0 0 {name=p5 lab=T_parax[6:0]}
C {bus_tap.sym} 170 -1240 0 0 {name=l7 lab=[0]}
C {bus_tap.sym} 170 -1210 0 0 {name=l8 lab=[1]}
C {bus_tap.sym} 170 -1180 0 0 {name=l9 lab=[2]}
C {bus_tap.sym} 170 -1150 0 0 {name=l10 lab=[3]}
C {bus_tap.sym} 170 -1120 0 0 {name=l11 lab=[4]}
C {bus_tap.sym} 170 -1090 0 0 {name=l12 lab=[5]}
C {bus_tap.sym} 170 -1060 0 0 {name=l13 lab=[6]}
C {lab_pin.sym} 590 -1400 0 1 {name=p4 lab=DAC_PARAX_OUT}
C {gnd.sym} 520 -1030 0 0 {name=l15 lab=GND}
C {dac_5_3.sym} 330 -970 0 0 {name=x1
spice_ignore=false}
C {ipin.sym} 180 -980 0 0 {name=x15 lab="B_ideal[4:0]"
spice_ignore=false}
C {ipin.sym} 180 -960 0 0 {name=x16 lab="T_ideal[6:0]"
spice_ignore=false}
C {lab_pin.sym} 480 -980 0 1 {name=x17 lab="DAC_SCH_OUT"
spice_ignore=false}
C {gnd.sym} 370 -930 0 0 {name=x18
spice_ignore=false}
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
C {gnd.sym} 970 -1320 0 0 {name=l16 lab=GND}
C {lab_pin.sym} 970 -1340 0 1 {name=p6 sig_type=std_logic lab=vhi}
C {ipin.sym} 910 -1380 0 0 {name=p8 sig_type=std_logic lab=nb0}
C {lab_pin.sym} 1040 -1410 0 1 {lab=B_parax[4:0]}
C {bus_tap.sym} 1040 -1390 3 1 {name=l18 lab=[0]}
C {bus_tap.sym} 1040 -1270 3 1 {name=l19 lab=[1]}
C {bus_tap.sym} 1040 -1140 3 1 {name=l20 lab=[2]}
C {bus_tap.sym} 1040 -1020 3 1 {name=l21 lab=[3]}
C {bus_tap.sym} 1040 -890 3 1 {name=l22 lab=[4]}
C {gnd.sym} 970 -1200 0 0 {name=l23 lab=GND}
C {lab_pin.sym} 970 -1220 0 1 {name=p10 sig_type=std_logic lab=vhi}
C {ipin.sym} 910 -1260 0 0 {name=p11 sig_type=std_logic lab=nb1}
C {gnd.sym} 970 -1070 0 0 {name=l24 lab=GND}
C {lab_pin.sym} 970 -1090 0 1 {name=p12 sig_type=std_logic lab=vhi}
C {ipin.sym} 910 -1130 0 0 {name=p13 sig_type=std_logic lab=nb2}
C {gnd.sym} 970 -950 0 0 {name=l25 lab=GND}
C {lab_pin.sym} 970 -970 0 1 {name=p14 sig_type=std_logic lab=vhi}
C {ipin.sym} 910 -1010 0 0 {name=p15 sig_type=std_logic lab=nb3}
C {gnd.sym} 970 -820 0 0 {name=l26 lab=GND}
C {lab_pin.sym} 970 -840 0 1 {name=p16 sig_type=std_logic lab=vhi}
C {ipin.sym} 910 -880 0 0 {name=p17 sig_type=std_logic lab=nb4}
C {gnd.sym} 1260 -1570 0 0 {name=l27 lab=GND}
C {lab_pin.sym} 1260 -1590 0 1 {name=p18 sig_type=std_logic lab=vhi}
C {ipin.sym} 1200 -1630 0 0 {name=p19 sig_type=std_logic lab=nt0}
C {gnd.sym} 1260 -1450 0 0 {name=l28 lab=GND}
C {lab_pin.sym} 1260 -1470 0 1 {name=p20 sig_type=std_logic lab=vhi}
C {ipin.sym} 1200 -1510 0 0 {name=p21 sig_type=std_logic lab=nt1}
C {gnd.sym} 1260 -1320 0 0 {name=l29 lab=GND}
C {lab_pin.sym} 1260 -1340 0 1 {name=p22 sig_type=std_logic lab=vhi}
C {ipin.sym} 1200 -1380 0 0 {name=p23 sig_type=std_logic lab=nt2}
C {gnd.sym} 1260 -1200 0 0 {name=l30 lab=GND}
C {lab_pin.sym} 1260 -1220 0 1 {name=p24 sig_type=std_logic lab=vhi}
C {ipin.sym} 1200 -1260 0 0 {name=p25 sig_type=std_logic lab=nt3}
C {gnd.sym} 1260 -1070 0 0 {name=l31 lab=GND}
C {lab_pin.sym} 1260 -1090 0 1 {name=p26 sig_type=std_logic lab=vhi}
C {ipin.sym} 1200 -1130 0 0 {name=p27 sig_type=std_logic lab=nt4}
C {gnd.sym} 1260 -940 0 0 {name=l32 lab=GND}
C {lab_pin.sym} 1260 -960 0 1 {name=p28 sig_type=std_logic lab=vhi}
C {ipin.sym} 1200 -1000 0 0 {name=p29 sig_type=std_logic lab=nt5}
C {gnd.sym} 1260 -810 0 0 {name=l33 lab=GND}
C {lab_pin.sym} 1260 -830 0 1 {name=p30 sig_type=std_logic lab=vhi}
C {ipin.sym} 1200 -870 0 0 {name=p31 sig_type=std_logic lab=nt6}
C {bus_tap.sym} 1330 -1640 3 1 {name=l34 lab=[0]}
C {bus_tap.sym} 1330 -1520 3 1 {name=l35 lab=[1]}
C {bus_tap.sym} 1330 -1390 3 1 {name=l36 lab=[2]}
C {bus_tap.sym} 1330 -1270 3 1 {name=l37 lab=[3]}
C {bus_tap.sym} 1330 -1140 3 1 {name=l38 lab=[4]}
C {bus_tap.sym} 1330 -1010 3 1 {name=l39 lab=[5]}
C {bus_tap.sym} 1330 -880 3 1 {name=l40 lab=[6]}
C {lab_pin.sym} 1330 -1670 0 1 {name=p32 lab=T_parax[6:0]}
C {code.sym} 760 -660 0 0 {name=STIMULUS only_toplevel=false value="* ---- DC linearity stimulus: code -> bits ----

Vcode code 0 dc 0 PWL(0 -0.5 5.12u 255.5)
Vhi   vhi  0 dc 3.3

* parax sources (active low)
BN0 nb0 0 V = v(vhi) - v(vhi)*(floor((v(code)+0.5)/1)  - 2*floor((v(code)+0.5)/2))
BN1 nb1 0 V = v(vhi) - v(vhi)*(floor((v(code)+0.5)/2)  - 2*floor((v(code)+0.5)/4))
BN2 nb2 0 V = v(vhi) - v(vhi)*(floor((v(code)+0.5)/4)  - 2*floor((v(code)+0.5)/8))
BN3 nb3 0 V = v(vhi) - v(vhi)*(floor((v(code)+0.5)/8)  - 2*floor((v(code)+0.5)/16))
BN4 nb4 0 V = v(vhi) - v(vhi)*(floor((v(code)+0.5)/16) - 2*floor((v(code)+0.5)/32))

BTN0 nt0 0 V = v(code) > 31.5  ? 0 : v(vhi)
BTN1 nt1 0 V = v(code) > 63.5  ? 0 : v(vhi)
BTN2 nt2 0 V = v(code) > 95.5  ? 0 : v(vhi)
BTN3 nt3 0 V = v(code) > 127.5 ? 0 : v(vhi)
BTN4 nt4 0 V = v(code) > 159.5 ? 0 : v(vhi)
BTN5 nt5 0 V = v(code) > 191.5 ? 0 : v(vhi)
BTN6 nt6 0 V = v(code) > 223.5 ? 0 : v(vhi)

* ideal sources
B0 B_ideal[0] 0 V = v(vhi)*(floor((v(code)+0.5)/1)  - 2*floor((v(code)+0.5)/2))
B1 B_ideal[1] 0 V = v(vhi)*(floor((v(code)+0.5)/2)  - 2*floor((v(code)+0.5)/4))
B2 B_ideal[2] 0 V = v(vhi)*(floor((v(code)+0.5)/4)  - 2*floor((v(code)+0.5)/8))
B3 B_ideal[3] 0 V = v(vhi)*(floor((v(code)+0.5)/8)  - 2*floor((v(code)+0.5)/16))
B4 B_ideal[4] 0 V = v(vhi)*(floor((v(code)+0.5)/16) - 2*floor((v(code)+0.5)/32))

BT0 T_ideal[0] 0 V = v(code) > 31.5  ? v(vhi) : 0
BT1 T_ideal[1] 0 V = v(code) > 63.5  ? v(vhi) : 0
BT2 T_ideal[2] 0 V = v(code) > 95.5  ? v(vhi) : 0
BT3 T_ideal[3] 0 V = v(code) > 127.5 ? v(vhi) : 0
BT4 T_ideal[4] 0 V = v(code) > 159.5 ? v(vhi) : 0
BT5 T_ideal[5] 0 V = v(code) > 191.5 ? v(vhi) : 0
BT6 T_ideal[6] 0 V = v(code) > 223.5 ? v(vhi) : 0"}
C {dff_outstage.sym} 950 -1380 0 0 {name=x3}
C {dff_outstage.sym} 950 -1260 0 0 {name=x4}
C {dff_outstage.sym} 950 -1130 0 0 {name=x5}
C {dff_outstage.sym} 950 -1010 0 0 {name=x6}
C {dff_outstage.sym} 950 -880 0 0 {name=x7}
C {dff_outstage.sym} 1240 -1630 0 0 {name=x8}
C {dff_outstage.sym} 1240 -1510 0 0 {name=x9}
C {dff_outstage.sym} 1240 -1380 0 0 {name=x10}
C {dff_outstage.sym} 1240 -1260 0 0 {name=x11}
C {dff_outstage.sym} 1240 -1130 0 0 {name=x12}
C {dff_outstage.sym} 1240 -1000 0 0 {name=x13}
C {dff_outstage.sym} 1240 -870 0 0 {name=x14}
C {launcher.sym} 2290 -620 0 0 {name=h5
descr="load waves" 
tclcommand="xschem raw_read $netlist_dir/tb_dac_tran_parax.raw tran"
}
