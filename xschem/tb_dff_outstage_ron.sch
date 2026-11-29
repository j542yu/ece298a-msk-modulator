v {xschem version=3.4.4 file_version=1.2
}
G {}
K {}
V {}
S {}
E {}
N 80 -220 80 -200 {
lab=G}
N 170 -220 170 -200 {
lab=VDD}
N 260 -220 260 -200 {
lab=Q}
C {dff_outstage.sym} 170 -430 0 0 {name=x1}
C {vsource.sym} 170 -170 0 0 {name=Vdd value=3.3 savecurrent=false}
C {gnd.sym} 170 -140 0 0 {name=l1 lab=GND}
C {gnd.sym} 190 -370 0 0 {name=l2 lab=GND}
C {lab_pin.sym} 130 -430 0 0 {name=p1 sig_type=std_logic lab=G}
C {lab_pin.sym} 220 -430 0 1 {name=p2 sig_type=std_logic lab=Q}
C {title.sym} 170 -50 0 0 {name=l3 author="Judy Yu, Gracia Xia"}
C {devices/code_shown.sym} 30 -670 0 0 {name=MODELS only_toplevel=true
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
C {code_shown.sym} 350 -450 0 0 {name=s1 only_toplevel=false value=".control
  * gate low (by default) -> Q high (PMOS on)
  * DAC pulls current out of Q
  dc Iload 0 -100u -5u
  let ron_hi = deriv(v(Q))
  print ron_hi[0] ron_hi[14]
  let rch_hi = (3.3 - v(Q)[14]) / 70u
  print rch_hi

  * gate high -> Q low (NMOS on)
  * DAC pushes current into Q
  alter Vg dc = 3.3
  dc Iload 0 100u 5u
  let ron_lo = deriv(v(Q))
  print ron_lo[0] ron_lo[14]
  let rch_lo = v(Q)[14] / 70u
  print rch_lo
.endc"}
C {vsource.sym} 80 -170 0 0 {name=Vg value=0 savecurrent=false}
C {gnd.sym} 80 -140 0 0 {name=l4 lab=GND}
C {lab_pin.sym} 80 -220 0 0 {name=p3 sig_type=std_logic lab=G}
C {lab_pin.sym} 170 -220 0 0 {name=p4 sig_type=std_logic lab=VDD}
C {lab_pin.sym} 190 -390 0 1 {name=p5 sig_type=std_logic lab=VDD}
C {isource.sym} 260 -170 2 0 {name=Iload value=0}
C {gnd.sym} 260 -140 0 0 {name=l5 lab=GND}
C {lab_pin.sym} 260 -220 0 0 {name=p6 sig_type=std_logic lab=Q}
