v {xschem version=3.4.4 file_version=1.2
}
G {}
K {}
V {}
S {}
E {}
L 9 540 -490 540 -110 {}
T {NMOS} 260 -420 0 0 0.4 0.4 {}
T {PMOS} 830 -420 0 0 0.4 0.4 {}
N 170 -330 240 -330 {
lab=GND}
N 380 -330 450 -330 {
lab=GND}
C {title.sym} 180 -60 0 0 {name=l1 author="Judy Yu, Gracia Xia"}
C {symbols/nfet_03v3.sym} 150 -330 0 0 {name=M1
L=\{Lnf*1e-6\}
W=\{Wn*1e-6\}
nf=1
m=1
ad="'int((nf+1)/2) * W/nf * 0.18u'"
pd="'2*int((nf+1)/2) * (W/nf + 0.18u)'"
as="'int((nf+2)/2) * W/nf * 0.18u'"
ps="'2*int((nf+2)/2) * (W/nf + 0.18u)'"
nrd="'0.18u / W'" nrs="'0.18u / W'"
sa=0 sb=0 sd=0
model=nfet_03v3
spiceprefix=X
}
C {lab_pin.sym} 130 -330 0 0 {name=p1 sig_type=std_logic lab=VG_N}
C {lab_pin.sym} 170 -360 0 1 {name=p2 sig_type=std_logic lab=VD_N}
C {gnd.sym} 170 -300 0 0 {name=l2 lab=GND}
C {vsource.sym} 100 -180 0 0 {name=VD_N value=1.65 savecurrent=false}
C {gnd.sym} 100 -150 0 0 {name=l3 lab=GND}
C {vsource.sym} 200 -180 0 0 {name=VD2_N value=1.7 savecurrent=false}
C {gnd.sym} 200 -150 0 0 {name=l4 lab=GND}
C {devices/code_shown.sym} 60 -760 0 0 {name=MODELS only_toplevel=true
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
C {code.sym} 50 -530 0 0 {name=SWEEP only_toplevel=false value=".option wnflag=1

.param Lnf=0.7 Lpf=0.7 Wn=10 Wp=10

.control
set wr_singlescale
set wr_vecnames
option numdgt=7

** ===== Part 1: DC tables at each length =====
foreach Lum 0.7 1 2
  alterparam Lnf = $Lum
  alterparam Lpf = $Lum
  reset

  ** --- NMOS: sweep Vgs 0 -> 3.3 V
  dc VG_N 0 3.3 0.005
  let vgs   = v(VG_N)
  let id    = -i(VD_N)
  let gm    = deriv(id)
  let gds   = (-i(VD2_N) - id)/0.05
  let gmid  = gm/id
  let idw   = id/10
  let gmgds = gm/gds
  wrdata nfet_L$Lum vgs id gm gmid idw gmgds

  ** --- PMOS: sweep VG 0 -> 3.3 V, i.e. Vsg 3.3 -> 0 V
  dc VG_P 0 3.3 0.005
  let vsg   = 3.3 - v(VG_P)
  let id    = i(VD_P)
  let gm    = -deriv(id)
  let gds   = (i(VD_P) - i(VD2_P))/0.05
  let gmid  = gm/id
  let idw   = id/10
  let gmgds = -gm/gds
  wrdata pfet_L$Lum vsg id gm gmid idw gmgds
end

** ===== Part 2: fT of the input-pair device (nfet, L = 0.7 um) at a few biases =====
** fT = frequency where |drain AC current / gate AC current| = 1, with the drain AC-shorted.
alterparam Lnf = 0.7
reset
foreach vg 0.7 0.8 0.9 1.0 1.2 1.5 2.0
  alter VG_N dc = $vg
  op
  print v(VG_N) -i(VD_N)
  ac dec 20 1e6 1e11
  let beta = mag(i(VD_N)/i(VG_N))
  meas ac ft_n when beta=1
end
.endc"}
C {lab_pin.sym} 200 -210 0 1 {name=p4 sig_type=std_logic lab=VD2_N}
C {gnd.sym} 240 -330 0 0 {name=l7 lab=GND}
C {symbols/nfet_03v3.sym} 360 -330 0 0 {name=M3
L=\{Lnf*1e-6\}
W=\{Wn*1e-6\}
nf=1
m=1
ad="'int((nf+1)/2) * W/nf * 0.18u'"
pd="'2*int((nf+1)/2) * (W/nf + 0.18u)'"
as="'int((nf+2)/2) * W/nf * 0.18u'"
ps="'2*int((nf+2)/2) * (W/nf + 0.18u)'"
nrd="'0.18u / W'" nrs="'0.18u / W'"
sa=0 sb=0 sd=0
model=nfet_03v3
spiceprefix=X
}
C {lab_pin.sym} 340 -330 0 0 {name=p5 sig_type=std_logic lab=VG3_N}
C {lab_pin.sym} 380 -360 0 1 {name=p6 sig_type=std_logic lab=VD2_N}
C {gnd.sym} 380 -300 0 0 {name=l9 lab=GND}
C {gnd.sym} 450 -330 0 0 {name=l10 lab=GND}
C {symbols/pfet_03v3.sym} 710 -330 0 0 {name=M2
L=\{Lpf*1e-6\}
W=\{Wp*1e-6\}
nf=1
m=1
ad="'int((nf+1)/2) * W/nf * 0.18u'"
pd="'2*int((nf+1)/2) * (W/nf + 0.18u)'"
as="'int((nf+2)/2) * W/nf * 0.18u'"
ps="'2*int((nf+2)/2) * (W/nf + 0.18u)'"
nrd="'0.18u / W'" nrs="'0.18u / W'"
sa=0 sb=0 sd=0
model=pfet_03v3
spiceprefix=X
}
C {lab_pin.sym} 690 -330 0 0 {name=p7 sig_type=std_logic lab=VG_P}
C {lab_pin.sym} 730 -300 0 1 {name=p8 sig_type=std_logic lab=VD_P}
C {symbols/pfet_03v3.sym} 920 -330 0 0 {name=M4
L=\{Lpf*1e-6\}
W=\{Wp*1e-6\}
nf=1
m=1
ad="'int((nf+1)/2) * W/nf * 0.18u'"
pd="'2*int((nf+1)/2) * (W/nf + 0.18u)'"
as="'int((nf+2)/2) * W/nf * 0.18u'"
ps="'2*int((nf+2)/2) * (W/nf + 0.18u)'"
nrd="'0.18u / W'" nrs="'0.18u / W'"
sa=0 sb=0 sd=0
model=pfet_03v3
spiceprefix=X
}
C {lab_pin.sym} 900 -330 0 0 {name=p9 sig_type=std_logic lab=VG4_P}
C {lab_pin.sym} 940 -300 0 1 {name=p10 sig_type=std_logic lab=VD2_P}
C {lab_pin.sym} 730 -360 0 1 {name=p11 sig_type=std_logic lab=VS_P}
C {lab_pin.sym} 730 -330 0 1 {name=p12 sig_type=std_logic lab=VS_P}
C {lab_pin.sym} 940 -360 0 1 {name=p15 sig_type=std_logic lab=VS_P}
C {lab_pin.sym} 940 -330 0 1 {name=p16 sig_type=std_logic lab=VS_P}
C {lab_pin.sym} 100 -210 0 1 {name=p3 sig_type=std_logic lab=VD_N}
C {vsource.sym} 300 -180 0 0 {name=VG_N value="dc 0 ac 1" savecurrent=false}
C {gnd.sym} 300 -150 0 0 {name=l8 lab=GND}
C {lab_pin.sym} 300 -210 0 1 {name=p17 sig_type=std_logic lab=VG_N}
C {lab_pin.sym} 460 -210 0 1 {name=p18 sig_type=std_logic lab=VG3_N}
C {gnd.sym} 460 -150 0 0 {name=l11 lab=GND}
C {vcvs.sym} 460 -180 0 0 {name=EG3_N value=1}
C {lab_pin.sym} 420 -200 0 0 {name=p19 sig_type=std_logic lab=VG_N}
C {gnd.sym} 420 -160 0 0 {name=l12 lab=GND}
C {vsource.sym} 610 -180 0 0 {name=VD_P value=1.65 savecurrent=false}
C {vsource.sym} 710 -180 0 0 {name=VD2_P value=1.6 savecurrent=false}
C {lab_pin.sym} 710 -210 0 1 {name=p13 sig_type=std_logic lab=VD2_P}
C {lab_pin.sym} 610 -210 0 1 {name=p14 sig_type=std_logic lab=VD_P}
C {vsource.sym} 810 -180 0 0 {name=VG_P value="dc 3.3 ac 1" savecurrent=false}
C {lab_pin.sym} 810 -210 0 1 {name=p20 sig_type=std_logic lab=VG_P}
C {lab_pin.sym} 970 -210 0 1 {name=p21 sig_type=std_logic lab=VG4_P}
C {gnd.sym} 970 -150 0 0 {name=l14 lab=GND}
C {vcvs.sym} 970 -180 0 0 {name=EG4_P value=1}
C {lab_pin.sym} 930 -200 0 0 {name=p22 sig_type=std_logic lab=VG_P}
C {gnd.sym} 930 -160 0 0 {name=l15 lab=GND}
C {gnd.sym} 610 -150 0 0 {name=l5 lab=GND}
C {gnd.sym} 710 -150 0 0 {name=l6 lab=GND}
C {gnd.sym} 810 -150 0 0 {name=l13 lab=GND}
C {vsource.sym} 1060 -180 0 0 {name=VS_P value=3.3 savecurrent=false}
C {lab_pin.sym} 1060 -210 0 1 {name=p23 sig_type=std_logic lab=VS_P}
C {gnd.sym} 1060 -150 0 0 {name=l16 lab=GND}
