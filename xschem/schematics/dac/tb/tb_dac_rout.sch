v {xschem version=3.4.4 file_version=1.2
}
G {}
K {}
V {}
S {}
E {}
T {From this, can see that the output resistance is independent of code
(only tens of mOhm of difference) and is approx 5.1 kOhm} 420 -360 0 0 0.3 0.3 {}
N 370 -590 430 -590 {
lab=DAC_PARAX_OUT}
N 190 -270 190 -250 {
lab=Vhi}
N 90 -270 90 -250 {
lab=code}
C {title.sym} 160 -50 0 0 {name=l1 author="Stefan Schippers"}
C {dac_5_3_switch_parax.sym} 220 -480 0 0 {name=x1}
C {devices/code_shown.sym} 600 -820 0 0 {name=MODELS only_toplevel=true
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
C {code.sym} 330 -840 0 0 {name=STIMULUS only_toplevel=false value="* ---- DC linearity stimulus: code -> bits ----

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
BTN6 nt6 0 V = v(code) > 223.5 ? 0 : v(vhi)"}
C {ipin.sym} 70 -590 0 0 {name=p50 sig_type=std_logic lab=nb0}
C {ipin.sym} 70 -570 0 0 {name=p51 sig_type=std_logic lab=nb1}
C {ipin.sym} 70 -550 0 0 {name=p52 sig_type=std_logic lab=nb2}
C {ipin.sym} 70 -530 0 0 {name=p53 sig_type=std_logic lab=nb3}
C {ipin.sym} 70 -510 0 0 {name=p54 sig_type=std_logic lab=nb4}
C {ipin.sym} 70 -490 0 0 {name=p66 sig_type=std_logic lab=nt0}
C {ipin.sym} 70 -470 0 0 {name=p73 sig_type=std_logic lab=nt1}
C {ipin.sym} 70 -450 0 0 {name=p77 sig_type=std_logic lab=nt2}
C {ipin.sym} 70 -430 0 0 {name=p78 sig_type=std_logic lab=nt3}
C {ipin.sym} 70 -410 0 0 {name=p79 sig_type=std_logic lab=nt4}
C {ipin.sym} 70 -390 0 0 {name=p80 sig_type=std_logic lab=nt5}
C {ipin.sym} 70 -370 0 0 {name=p81 sig_type=std_logic lab=nt6}
C {lab_pin.sym} 290 -340 3 0 {name=p1 lab=Vhi}
C {gnd.sym} 250 -340 0 1 {name=l2 lab=GND}
C {isource.sym} 430 -560 2 0 {name=Itest value="dc 0 ac 1"}
C {gnd.sym} 430 -530 0 1 {name=l3 lab=GND}
C {code_shown.sym} 600 -620 0 0 {name=SIM only_toplevel=false value=".option wnflag=1

.control
  foreach c 0 1 31 32 127 128 200 255
    alter Vcode dc = $c
    echo \\"code = $c\\"
    ac lin 1 1k 1k
  
    * gives Rout since I = 1A so V / I = V
    print mag(v(DAC_PARAX_OUT))
  end
.endc
"}
C {lab_pin.sym} 430 -590 0 1 {name=p2 sig_type=std_logic lab=DAC_PARAX_OUT}
C {vsource.sym} 190 -220 0 0 {name=Vhi value=3.3 savecurrent=false}
C {gnd.sym} 190 -190 0 1 {name=l4 lab=GND}
C {lab_pin.sym} 190 -270 0 0 {name=p3 lab=Vhi}
C {vsource.sym} 90 -220 0 0 {name=Vcode value=0 savecurrent=false}
C {gnd.sym} 90 -190 0 1 {name=l5 lab=GND}
C {lab_pin.sym} 90 -270 0 0 {name=p4 lab=code}
