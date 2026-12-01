v {xschem version=3.4.4 file_version=1.2
}
G {}
K {}
V {}
S {}
E {}
B 2 800 -650 1600 -250 {flags=graph
y1=1.444
y2=2.46776
ypos1=0
ypos2=2
divy=5
subdivy=1
unity=1
x1=1.99375e-06
x2=3.54315e-06
divx=5
subdivx=1
xlabmag=1.0
ylabmag=1.0
node="dac_parax_out
dac_ideal_out"
color="4 10"
dataset=-1
unitx=1
logx=0
logy=0
hilight_wave=0}
N 120 -850 120 -830 {
lab=Vhi}
N 230 -850 230 -830 {
lab=code}
C {title.sym} 160 -50 0 0 {name=l1 author="Judy Yu, Gracia Xia"}
C {code_shown.sym} 80 -460 0 0 {name=SIM only_toplevel=false value=".option wnflag=1

.control
  set wr_singlescale
  set wr_vecnames
  dc Vcode 0 255 1
  wrdata tb_dac_5_3_switch_parax.txt v(dac_parax_out)

  tran 0.1n 5.2u
  write tb_dac_5_3_switch_parax.raw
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
tclcommand="xschem raw_read $netlist_dir/tb_dac_5_3_switch_parax.raw tran"
}
C {dac_5_3_switch_parax.sym} 290 -1010 0 0 {name=x1}
C {gnd.sym} 320 -870 0 1 {name=l2 lab=GND}
C {ipin.sym} 140 -1120 0 0 {name=p50 sig_type=std_logic lab=nb0}
C {ipin.sym} 140 -1100 0 0 {name=p51 sig_type=std_logic lab=nb1}
C {ipin.sym} 140 -1080 0 0 {name=p52 sig_type=std_logic lab=nb2}
C {ipin.sym} 140 -1060 0 0 {name=p53 sig_type=std_logic lab=nb3}
C {ipin.sym} 140 -1040 0 0 {name=p54 sig_type=std_logic lab=nb4}
C {ipin.sym} 140 -1020 0 0 {name=p66 sig_type=std_logic lab=nt0}
C {ipin.sym} 140 -1000 0 0 {name=p73 sig_type=std_logic lab=nt1}
C {ipin.sym} 140 -980 0 0 {name=p77 sig_type=std_logic lab=nt2}
C {ipin.sym} 140 -960 0 0 {name=p78 sig_type=std_logic lab=nt3}
C {ipin.sym} 140 -940 0 0 {name=p79 sig_type=std_logic lab=nt4}
C {ipin.sym} 140 -920 0 0 {name=p80 sig_type=std_logic lab=nt5}
C {ipin.sym} 140 -900 0 0 {name=p81 sig_type=std_logic lab=nt6}
C {lab_pin.sym} 440 -1120 0 1 {name=p2 sig_type=std_logic lab=DAC_PARAX_OUT}
C {code.sym} 650 -660 0 0 {name=STIMULUS only_toplevel=false value="* ---- DC linearity stimulus: code -> bits ----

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
C {dac_5_3.sym} 720 -800 0 0 {name=x2
spice_ignore=false}
C {ipin.sym} 570 -810 0 0 {name=x15 lab="B_ideal[4:0]"
spice_ignore=false}
C {ipin.sym} 570 -790 0 0 {name=x16 lab="T_ideal[6:0]"
spice_ignore=false}
C {lab_pin.sym} 870 -810 0 1 {name=x17 lab="DAC_IDEAL_OUT"
spice_ignore=false}
C {gnd.sym} 760 -760 0 0 {name=x18
spice_ignore=false}
C {lab_pin.sym} 360 -870 3 0 {name=p1 lab=Vhi}
C {vsource.sym} 120 -800 0 0 {name=Vhi value=3.3 savecurrent=false}
C {gnd.sym} 120 -770 0 1 {name=l4 lab=GND}
C {lab_pin.sym} 120 -850 0 0 {name=p3 lab=Vhi}
C {vsource.sym} 230 -800 0 0 {name=Vcode value="dc 0 PWL(0 -0.5 5.12u 255.5)" savecurrent=false}
C {gnd.sym} 230 -770 0 1 {name=l5 lab=GND}
C {lab_pin.sym} 230 -850 0 0 {name=p4 lab=code}
