v {xschem version=3.4.4 file_version=1.2
}
G {}
K {}
V {}
S {}
E {}
T {Choose W_pfet = 48u and W_nfet = 16u for largest switch

This gives 92 Ohm for PFET and 98 Ohm for NFET

That way, since there are 5 binary bits, the smallest 
switch would be 48/2^4 / 16/2^4 = 3u / 1u and so can 
use 2um fingers for each switch for better matching} 300 -500 0 0 0.3 0.3 {}
N 90 -240 90 -220 {
lab=G}
N 180 -240 180 -220 {
lab=VDD}
N 270 -240 270 -220 {
lab=Q}
C {title.sym} 170 -50 0 0 {name=l1 author="Judy Yu, Gracia Xia"}
C {vsource.sym} 180 -190 0 0 {name=Vdd value=3.3 savecurrent=false}
C {gnd.sym} 180 -160 0 0 {name=l2 lab=GND}
C {gnd.sym} 200 -390 0 0 {name=l3 lab=GND}
C {lab_pin.sym} 140 -450 0 0 {name=p1 sig_type=std_logic lab=G}
C {lab_pin.sym} 230 -450 0 1 {name=p2 sig_type=std_logic lab=Q}
C {devices/code_shown.sym} 40 -750 0 0 {name=MODELS only_toplevel=true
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
C {vsource.sym} 90 -190 0 0 {name=Vg value=0 savecurrent=false}
C {gnd.sym} 90 -160 0 0 {name=l4 lab=GND}
C {lab_pin.sym} 90 -240 0 0 {name=p3 sig_type=std_logic lab=G}
C {lab_pin.sym} 180 -240 0 0 {name=p4 sig_type=std_logic lab=VDD}
C {lab_pin.sym} 200 -410 0 1 {name=p5 sig_type=std_logic lab=VDD}
C {isource.sym} 270 -190 2 0 {name=Iload value=0}
C {gnd.sym} 270 -160 0 0 {name=l5 lab=GND}
C {lab_pin.sym} 270 -240 0 0 {name=p6 sig_type=std_logic lab=Q}
C {dac_switch_inv.sym} 180 -450 0 0 {name=x1}
C {code.sym} 740 -760 0 0 {name=sweep only_toplevel=false value=".param W_pfet=4u W_nfet=2u


.control
  echo \\"W  chord_ohm  incremental_ohm\\" > dac_switch_inv_ron_sweep.txt

  * ---- PMOS: gate low -> Q high, DAC pulls current out of Q ----
  echo \\"--- PMOS (Q high), chord Ron at 70 uA ---\\"
  foreach wp 1u 2u 4u 8u 16u 24u 32u 36u 40u 44u 48u 52u
    alterparam W_pfet = $wp
    reset
    alter Vg dc = 0
    dc Iload 0 -100u -5u
    let rch  = abs(v(q)[14] - v(q)[0]) / 70u
    let rinc = abs(deriv(v(q)))
    let ri14 = rinc[14]
    echo \\"Wp = $wp   chord = $&rch ohm   incremental = $&ri14 ohm\\" >> dac_switch_inv_ron_sweep.txt
    destroy all
  end

  * ---- NMOS: gate high -> Q low, DAC pushes current into Q ----
  echo \\"--- NMOS (Q low), chord Ron at 70 uA ---\\"
  foreach wn 0.5u 1u 2u 4u 8u 16u 20u
    alterparam W_nfet = $wn
    reset
    alter Vg dc = 3.3
    dc Iload 0 100u 5u
    let rch  = abs(v(q)[14] - v(q)[0]) / 70u
    let rinc = abs(deriv(v(q)))
    let ri14 = rinc[14]
    echo \\"Wn = $wn   chord = $&rch ohm   incremental = $&ri14 ohm\\" >> dac_switch_inv_ron_sweep.txt
    destroy all
  end
.endc"}
