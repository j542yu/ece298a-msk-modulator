v {xschem version=3.4.4 file_version=1.2
}
G {}
K {}
V {}
S {}
E {}
B 2 1620 -710 2420 -310 {flags=graph
y1=1.8535
y2=2.87726
ypos1=0
ypos2=2
divy=5
subdivy=1
unity=1
x1=2.6856e-06
x2=4.88074e-06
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
hilight_wave=0}
N 220 -1430 220 -1290 {bus=true
lab=B_5_3[4:0]}
N 230 -1400 260 -1400 {
lab=B_5_3[0]}
N 230 -1370 260 -1370 {
lab=B_5_3[1]}
N 230 -1340 260 -1340 {
lab=B_5_3[2]}
N 230 -1310 260 -1310 {
lab=B_5_3[3]}
N 230 -1280 260 -1280 {
lab=B_5_3[4]}
N 170 -1240 170 -1040 {bus=true
lab=T_5_3[6:0]}
N 180 -1250 260 -1250 {
lab=T_5_3[0]}
N 180 -1220 260 -1220 {
lab=T_5_3[1]}
N 180 -1190 260 -1190 {
lab=T_5_3[2]}
N 180 -1160 260 -1160 {
lab=T_5_3[3]}
N 180 -1130 260 -1130 {
lab=T_5_3[4]}
N 180 -1100 260 -1100 {
lab=T_5_3[5]}
N 180 -1070 260 -1070 {
lab=T_5_3[6]}
N 1300 -1380 1330 -1380 {
lab=B_5_3[0]}
N 1300 -1260 1330 -1260 {
lab=B_5_3[1]}
N 1300 -1130 1330 -1130 {
lab=B_5_3[2]}
N 1300 -1010 1330 -1010 {
lab=B_5_3[3]}
N 1300 -880 1330 -880 {
lab=B_5_3[4]}
N 1340 -1410 1340 -890 {bus=true
lab=B_5_3[4:0]}
N 1950 -1620 1980 -1620 {
lab=T_5_3[0]}
N 1950 -1500 1980 -1500 {
lab=T_5_3[1]}
N 1950 -1370 1980 -1370 {
lab=T_5_3[2]}
N 1950 -1250 1980 -1250 {
lab=T_5_3[3]}
N 1950 -1120 1980 -1120 {
lab=T_5_3[4]}
N 1950 -990 1980 -990 {
lab=T_5_3[5]}
N 1950 -860 1980 -860 {
lab=T_5_3[6]}
N 1990 -1660 1990 -870 {bus=true
lab=T_5_3[6:0]}
N 1000 -880 1210 -880 {
lab=#net1}
N 1000 -1010 1210 -1010 {
lab=#net2}
N 1000 -1130 1210 -1130 {
lab=#net3}
N 1000 -1260 1210 -1260 {
lab=#net4}
N 1000 -1380 1210 -1380 {
lab=#net5}
N 1770 -860 1860 -860 {
lab=#net6}
N 1770 -990 1860 -990 {
lab=#net7}
N 1770 -1120 1860 -1120 {
lab=#net8}
N 1770 -1250 1860 -1250 {
lab=#net9}
N 1770 -1370 1860 -1370 {
lab=#net10}
N 1770 -1500 1860 -1500 {
lab=#net11}
N 1770 -1620 1860 -1620 {
lab=#net12}
C {title.sym} 160 -50 0 0 {name=l1 author="Judy Yu, Gracia Xia"}
C {code_shown.sym} 80 -460 0 0 {name=SIM only_toplevel=false value=".option wnflag=1

.control
  set wr_singlescale
  set wr_vecnames
  dc Vcode 0 255 1
  wrdata dac_dc_parax_switch.txt v(dac_parax_out)

  tran 0.1n 5.2u
  write tb_dac_tran_parax_switch.raw
.endc
"}
C {dac_5_3_parax.sym} 430 -1250 0 0 {name=x2}
C {lab_pin.sym} 220 -1430 0 0 {lab=B_5_3[4:0]}
C {bus_tap.sym} 220 -1410 1 0 {name=l2 lab=[0]}
C {bus_tap.sym} 220 -1380 1 0 {name=l3 lab=[1]}
C {bus_tap.sym} 220 -1350 1 0 {name=l4 lab=[2]}
C {bus_tap.sym} 220 -1320 1 0 {name=l5 lab=[3]}
C {bus_tap.sym} 220 -1290 1 0 {name=l6 lab=[4]}
C {lab_pin.sym} 170 -1040 0 0 {name=p5 lab=T_5_3[6:0]}
C {bus_tap.sym} 170 -1240 0 0 {name=l7 lab=[0]}
C {bus_tap.sym} 170 -1210 0 0 {name=l8 lab=[1]}
C {bus_tap.sym} 170 -1180 0 0 {name=l9 lab=[2]}
C {bus_tap.sym} 170 -1150 0 0 {name=l10 lab=[3]}
C {bus_tap.sym} 170 -1120 0 0 {name=l11 lab=[4]}
C {bus_tap.sym} 170 -1090 0 0 {name=l12 lab=[5]}
C {bus_tap.sym} 170 -1060 0 0 {name=l13 lab=[6]}
C {lab_pin.sym} 590 -1400 0 1 {name=p4 lab=DAC_PARAX_OUT}
C {gnd.sym} 520 -1030 0 0 {name=l15 lab=GND}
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
C {lab_pin.sym} 1340 -1410 0 1 {lab=B_5_3[4:0]}
C {bus_tap.sym} 1340 -1390 3 1 {name=l18 lab=[0]}
C {bus_tap.sym} 1340 -1270 3 1 {name=l19 lab=[1]}
C {bus_tap.sym} 1340 -1140 3 1 {name=l20 lab=[2]}
C {bus_tap.sym} 1340 -1020 3 1 {name=l21 lab=[3]}
C {bus_tap.sym} 1340 -890 3 1 {name=l22 lab=[4]}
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
C {gnd.sym} 1740 -1560 0 0 {name=l27 lab=GND}
C {lab_pin.sym} 1740 -1580 0 1 {name=p18 sig_type=std_logic lab=vhi}
C {ipin.sym} 1680 -1620 0 0 {name=p19 sig_type=std_logic lab=nt0}
C {gnd.sym} 1740 -1440 0 0 {name=l28 lab=GND}
C {lab_pin.sym} 1740 -1460 0 1 {name=p20 sig_type=std_logic lab=vhi}
C {ipin.sym} 1680 -1500 0 0 {name=p21 sig_type=std_logic lab=nt1}
C {gnd.sym} 1740 -1310 0 0 {name=l29 lab=GND}
C {lab_pin.sym} 1740 -1330 0 1 {name=p22 sig_type=std_logic lab=vhi}
C {ipin.sym} 1680 -1370 0 0 {name=p23 sig_type=std_logic lab=nt2}
C {gnd.sym} 1740 -1190 0 0 {name=l30 lab=GND}
C {lab_pin.sym} 1740 -1210 0 1 {name=p24 sig_type=std_logic lab=vhi}
C {ipin.sym} 1680 -1250 0 0 {name=p25 sig_type=std_logic lab=nt3}
C {gnd.sym} 1740 -1060 0 0 {name=l31 lab=GND}
C {lab_pin.sym} 1740 -1080 0 1 {name=p26 sig_type=std_logic lab=vhi}
C {ipin.sym} 1680 -1120 0 0 {name=p27 sig_type=std_logic lab=nt4}
C {gnd.sym} 1740 -930 0 0 {name=l32 lab=GND}
C {lab_pin.sym} 1740 -950 0 1 {name=p28 sig_type=std_logic lab=vhi}
C {ipin.sym} 1680 -990 0 0 {name=p29 sig_type=std_logic lab=nt5}
C {gnd.sym} 1740 -800 0 0 {name=l33 lab=GND}
C {lab_pin.sym} 1740 -820 0 1 {name=p30 sig_type=std_logic lab=vhi}
C {ipin.sym} 1680 -860 0 0 {name=p31 sig_type=std_logic lab=nt6}
C {bus_tap.sym} 1990 -1630 3 1 {name=l34 lab=[0]}
C {bus_tap.sym} 1990 -1510 3 1 {name=l35 lab=[1]}
C {bus_tap.sym} 1990 -1380 3 1 {name=l36 lab=[2]}
C {bus_tap.sym} 1990 -1260 3 1 {name=l37 lab=[3]}
C {bus_tap.sym} 1990 -1130 3 1 {name=l38 lab=[4]}
C {bus_tap.sym} 1990 -1000 3 1 {name=l39 lab=[5]}
C {bus_tap.sym} 1990 -870 3 1 {name=l40 lab=[6]}
C {lab_pin.sym} 1990 -1660 0 1 {name=p32 lab=T_5_3[6:0]}
C {code.sym} 760 -660 0 0 {name=STIMULUS only_toplevel=false value="* ---- DC linearity stimulus: code -> bits ----

Vcode code 0 dc 0 PWL(0 -0.5 5.12u 255.5)
Vhi   vhi  0 dc 3.3

BN0 nb0 0 V = v(vhi)*(floor((v(code)+0.5)/1)  - 2*floor((v(code)+0.5)/2))
BN1 nb1 0 V = v(vhi)*(floor((v(code)+0.5)/2)  - 2*floor((v(code)+0.5)/4))
BN2 nb2 0 V = v(vhi)*(floor((v(code)+0.5)/4)  - 2*floor((v(code)+0.5)/8))
BN3 nb3 0 V = v(vhi)*(floor((v(code)+0.5)/8)  - 2*floor((v(code)+0.5)/16))
BN4 nb4 0 V = v(vhi)*(floor((v(code)+0.5)/16) - 2*floor((v(code)+0.5)/32))

BTN0 nt0 0 V = v(code) > 31.5  ? v(vhi) : 0
BTN1 nt1 0 V = v(code) > 63.5  ? v(vhi) : 0
BTN2 nt2 0 V = v(code) > 95.5  ? v(vhi) : 0
BTN3 nt3 0 V = v(code) > 127.5 ? v(vhi) : 0
BTN4 nt4 0 V = v(code) > 159.5 ? v(vhi) : 0
BTN5 nt5 0 V = v(code) > 191.5 ? v(vhi) : 0
BTN6 nt6 0 V = v(code) > 223.5 ? v(vhi) : 0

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
C {dff_outstage.sym} 1720 -1620 0 0 {name=x8}
C {dff_outstage.sym} 1720 -1500 0 0 {name=x9}
C {dff_outstage.sym} 1720 -1370 0 0 {name=x10}
C {dff_outstage.sym} 1720 -1250 0 0 {name=x11}
C {dff_outstage.sym} 1720 -1120 0 0 {name=x12}
C {dff_outstage.sym} 1720 -990 0 0 {name=x13}
C {dff_outstage.sym} 1720 -860 0 0 {name=x14}
C {launcher.sym} 2280 -250 0 0 {name=h5
descr="load waves" 
tclcommand="xschem raw_read $netlist_dir/tb_dac_tran_parax_switch.raw tran"
}
C {dac_switch_inv_14_4.sym} 1250 -1380 0 0 {name=x19}
C {gnd.sym} 1270 -1320 0 0 {name=l14 lab=GND}
C {lab_pin.sym} 1270 -1340 0 1 {name=p1 sig_type=std_logic lab=vhi}
C {dac_switch_inv_14_4.sym} 1250 -1260 0 0 {name=x20}
C {gnd.sym} 1270 -1200 0 0 {name=l17 lab=GND}
C {lab_pin.sym} 1270 -1220 0 1 {name=p2 sig_type=std_logic lab=vhi}
C {dac_switch_inv_14_4.sym} 1250 -1130 0 0 {name=x21}
C {gnd.sym} 1270 -1070 0 0 {name=l41 lab=GND}
C {lab_pin.sym} 1270 -1090 0 1 {name=p3 sig_type=std_logic lab=vhi}
C {dac_switch_inv_28_8.sym} 1250 -1010 0 0 {name=x22}
C {gnd.sym} 1270 -950 0 0 {name=l42 lab=GND}
C {lab_pin.sym} 1270 -970 0 1 {name=p7 sig_type=std_logic lab=vhi}
C {dac_switch_inv_56_16.sym} 1250 -880 0 0 {name=x23}
C {gnd.sym} 1270 -820 0 0 {name=l43 lab=GND}
C {lab_pin.sym} 1270 -840 0 1 {name=p9 sig_type=std_logic lab=vhi}
C {dac_switch_inv_56_16.sym} 1900 -1620 0 0 {name=x24}
C {gnd.sym} 1920 -1560 0 0 {name=l44 lab=GND}
C {lab_pin.sym} 1920 -1580 0 1 {name=p33 sig_type=std_logic lab=vhi}
C {dac_switch_inv_56_16.sym} 1900 -1500 0 0 {name=x25}
C {gnd.sym} 1920 -1440 0 0 {name=l45 lab=GND}
C {lab_pin.sym} 1920 -1460 0 1 {name=p34 sig_type=std_logic lab=vhi}
C {dac_switch_inv_56_16.sym} 1900 -1370 0 0 {name=x26}
C {gnd.sym} 1920 -1310 0 0 {name=l46 lab=GND}
C {lab_pin.sym} 1920 -1330 0 1 {name=p35 sig_type=std_logic lab=vhi}
C {dac_switch_inv_56_16.sym} 1900 -1250 0 0 {name=x27}
C {gnd.sym} 1920 -1190 0 0 {name=l47 lab=GND}
C {lab_pin.sym} 1920 -1210 0 1 {name=p36 sig_type=std_logic lab=vhi}
C {dac_switch_inv_56_16.sym} 1900 -1120 0 0 {name=x28}
C {gnd.sym} 1920 -1060 0 0 {name=l48 lab=GND}
C {lab_pin.sym} 1920 -1080 0 1 {name=p37 sig_type=std_logic lab=vhi}
C {dac_switch_inv_56_16.sym} 1900 -990 0 0 {name=x29}
C {gnd.sym} 1920 -930 0 0 {name=l49 lab=GND}
C {lab_pin.sym} 1920 -950 0 1 {name=p38 sig_type=std_logic lab=vhi}
C {dac_switch_inv_56_16.sym} 1900 -860 0 0 {name=x30}
C {gnd.sym} 1920 -800 0 0 {name=l50 lab=GND}
C {lab_pin.sym} 1920 -820 0 1 {name=p39 sig_type=std_logic lab=vhi}
C {dac_5_3.sym} 330 -970 0 0 {name=x1
spice_ignore=false}
C {lab_pin.sym} 180 -980 0 0 {name=x15 lab="B_5_3[4:0]"
spice_ignore=false}
C {lab_pin.sym} 180 -960 0 0 {name=x16 lab="T_5_3[6:0]"
spice_ignore=false}
C {lab_pin.sym} 480 -980 0 1 {name=x17 lab="DAC_SCH_OUT"
spice_ignore=false}
C {gnd.sym} 370 -930 0 0 {name=x18
spice_ignore=false}
