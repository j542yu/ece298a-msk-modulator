v {xschem version=3.4.4 file_version=1.2
}
G {}
K {}
V {}
S {}
E {}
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
N 120 -850 120 -830 {
lab=VDD}
N 240 -850 240 -830 {
lab=code}
N 950 -1080 950 -1060 {
lab=NO_PARAX_OUT}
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
tclcommand="xschem raw_read $netlist_dir/tb_analog_top.raw tran"
}
C {dac_5_3_switch.sym} 290 -1040 0 0 {name=x1}
C {ipin.sym} 360 -900 3 0 {name=p1 lab=VDD}
C {gnd.sym} 320 -900 0 1 {name=l2 lab=GND}
C {ipin.sym} 140 -1150 0 0 {name=p50 sig_type=std_logic lab=nb0}
C {ipin.sym} 140 -1130 0 0 {name=p51 sig_type=std_logic lab=nb1}
C {ipin.sym} 140 -1110 0 0 {name=p52 sig_type=std_logic lab=nb2}
C {ipin.sym} 140 -1090 0 0 {name=p53 sig_type=std_logic lab=nb3}
C {ipin.sym} 140 -1070 0 0 {name=p54 sig_type=std_logic lab=nb4}
C {ipin.sym} 140 -1050 0 0 {name=p66 sig_type=std_logic lab=nt0}
C {ipin.sym} 140 -1030 0 0 {name=p73 sig_type=std_logic lab=nt1}
C {ipin.sym} 140 -1010 0 0 {name=p77 sig_type=std_logic lab=nt2}
C {ipin.sym} 140 -990 0 0 {name=p78 sig_type=std_logic lab=nt3}
C {ipin.sym} 140 -970 0 0 {name=p79 sig_type=std_logic lab=nt4}
C {ipin.sym} 140 -950 0 0 {name=p80 sig_type=std_logic lab=nt5}
C {ipin.sym} 140 -930 0 0 {name=p81 sig_type=std_logic lab=nt6}
C {lab_pin.sym} 440 -1150 0 1 {name=p2 sig_type=std_logic lab=DAC_NO_PARAX_OUT}
C {code.sym} 650 -660 0 0 {name=STIMULUS only_toplevel=false value="* ---- DC linearity stimulus: code -> bits ----

* parax sources (active low)
BN0 nb0 0 V = v(VDD) - v(VDD)*(floor((v(code)+0.5)/1)  - 2*floor((v(code)+0.5)/2))
BN1 nb1 0 V = v(VDD) - v(VDD)*(floor((v(code)+0.5)/2)  - 2*floor((v(code)+0.5)/4))
BN2 nb2 0 V = v(VDD) - v(VDD)*(floor((v(code)+0.5)/4)  - 2*floor((v(code)+0.5)/8))
BN3 nb3 0 V = v(VDD) - v(VDD)*(floor((v(code)+0.5)/8)  - 2*floor((v(code)+0.5)/16))
BN4 nb4 0 V = v(VDD) - v(VDD)*(floor((v(code)+0.5)/16) - 2*floor((v(code)+0.5)/32))

BTN0 nt0 0 V = v(code) > 31.5  ? 0 : v(VDD)
BTN1 nt1 0 V = v(code) > 63.5  ? 0 : v(VDD)
BTN2 nt2 0 V = v(code) > 95.5  ? 0 : v(VDD)
BTN3 nt3 0 V = v(code) > 127.5 ? 0 : v(VDD)
BTN4 nt4 0 V = v(code) > 159.5 ? 0 : v(VDD)
BTN5 nt5 0 V = v(code) > 191.5 ? 0 : v(VDD)
BTN6 nt6 0 V = v(code) > 223.5 ? 0 : v(VDD)

* ideal sources
B0 B_ideal[0] 0 V = v(VDD)*(floor((v(code)+0.5)/1)  - 2*floor((v(code)+0.5)/2))
B1 B_ideal[1] 0 V = v(VDD)*(floor((v(code)+0.5)/2)  - 2*floor((v(code)+0.5)/4))
B2 B_ideal[2] 0 V = v(VDD)*(floor((v(code)+0.5)/4)  - 2*floor((v(code)+0.5)/8))
B3 B_ideal[3] 0 V = v(VDD)*(floor((v(code)+0.5)/8)  - 2*floor((v(code)+0.5)/16))
B4 B_ideal[4] 0 V = v(VDD)*(floor((v(code)+0.5)/16) - 2*floor((v(code)+0.5)/32))

BT0 T_ideal[0] 0 V = v(code) > 31.5  ? v(VDD) : 0
BT1 T_ideal[1] 0 V = v(code) > 63.5  ? v(VDD) : 0
BT2 T_ideal[2] 0 V = v(code) > 95.5  ? v(VDD) : 0
BT3 T_ideal[3] 0 V = v(code) > 127.5 ? v(VDD) : 0
BT4 T_ideal[4] 0 V = v(code) > 159.5 ? v(VDD) : 0
BT5 T_ideal[5] 0 V = v(code) > 191.5 ? v(VDD) : 0
BT6 T_ideal[6] 0 V = v(code) > 223.5 ? v(VDD) : 0"}
C {dac_5_3.sym} 860 -880 0 0 {name=x2
spice_ignore=false}
C {ipin.sym} 710 -890 0 0 {name=x15 lab="B_ideal[4:0]"
spice_ignore=false}
C {ipin.sym} 710 -870 0 0 {name=x16 lab="T_ideal[6:0]"
spice_ignore=false}
C {lab_pin.sym} 1010 -890 0 1 {name=x17 lab="DAC_SCH_OUT"
spice_ignore=false}
C {gnd.sym} 900 -840 0 0 {name=x18
spice_ignore=false}
C {buffer.sym} 800 -1050 0 0 {name=x3}
C {lab_pin.sym} 650 -1080 0 0 {name=p3 sig_type=std_logic lab=DAC_NO_PARAX_OUT}
C {ipin.sym} 950 -1040 2 0 {name=p4 lab=VDD}
C {gnd.sym} 950 -1020 0 0 {name=l1 lab=GND}
C {vsource.sym} 120 -800 0 0 {name=VDD value=3.3 savecurrent=false}
C {gnd.sym} 120 -770 0 1 {name=l4 lab=GND}
C {lab_pin.sym} 120 -850 0 0 {name=p5 lab=VDD}
C {vsource.sym} 240 -800 0 0 {name=Vcode value="0 dc 0 PWL(0 -0.5 5.12u 255.5)" savecurrent=false}
C {gnd.sym} 240 -770 0 1 {name=l5 lab=GND}
C {lab_pin.sym} 240 -850 0 0 {name=p6 lab=code}
C {lab_pin.sym} 950 -1060 0 1 {name=p7 sig_type=std_logic lab=NO_PARAX_OUT}
