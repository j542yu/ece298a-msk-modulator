v {xschem version=3.4.4 file_version=1.2
}
G {}
K {}
V {}
S {}
E {}
B 2 50 -620 850 -220 {flags=graph
y1=-180
y2=180
ypos1=0
ypos2=2
divy=5
subdivy=4
unity=1
x1=3

divx=5
subdivx=8
xlabmag=1.0
ylabmag=1.0
node="db(t_out)
ph(t_out)"
color="12 7"
dataset=-1
unitx=1
logx=1
logy=0

hilight_wave=0
x2=9.30103}
B 2 890 -620 1690 -220 {flags=graph
y1=0.21
y2=87
ypos1=0
ypos2=2
divy=5
subdivy=4
unity=1
x1=3

divx=5
subdivx=8
xlabmag=1.0
ylabmag=1.0
node="db(t_out)
db(ac1.tv)"
color="12 7"
dataset=-1
unitx=1
logx=1
logy=0
x2=9.30103
hilight_wave=-1}
B 2 1720 -620 2520 -220 {flags=graph
y1=-180
y2=180
ypos1=0
ypos2=2
divy=5
subdivy=1
unity=1
x1=3
x2=9.30103
divx=5
subdivx=8
xlabmag=1.0
ylabmag=1.0


dataset=-1
unitx=1
logx=1
logy=0
color="7 8 9"
node="db(g)
ph(g)
gd"
hilight_wave=2}
T {fu                  =  6.347831e+07
phu                 =  -1.066370e+02
(180 + phu) = 7.336300e+01
t8m                 =  1.815741e+01} 1460 -730 0 0 0.3 0.3 { layer=6}
T {Tian's method} 680 -950 0 0 0.4 0.4 {}
T {g_dc = -3.46952e+00
f3db = 1.359858e+07
flat75_db = 4.239210e-01
dgd75_ns = 8.612900e-01
flat5_db = 6.465900e-01
dgd5_ns = 1.575410e+00} 2320 -760 0 0 0.3 0.3 { layer=6}
T {This gives loop gain and phase margin measurements} 1300 -780 0 0 0.3 0.3 {}
T {This gives delay and gain difference measurements
between the two MSK tones, for centered at 5 and 10 MHz} 2120 -820 0 0 0.3 0.3 {}
N 330 -760 330 -740 {
lab=VDD}
N 240 -760 240 -740 {
lab=VIN}
N 690 -880 740 -880 {
lab=VOUT}
N 590 -880 590 -860 {
lab=a}
N 100 -940 140 -940 {
lab=VIN}
N 500 -920 570 -920 {
lab=a}
N 570 -920 570 -880 {
lab=a}
N 570 -880 610 -880 {
lab=a}
N 610 -1000 650 -1000 {
lab=GND}
N 500 -940 610 -940 {
lab=b}
N 610 -880 630 -880 {
lab=a}
C {title.sym} 180 -60 0 0 {name=l2 author="Judy Yu, Gracia Xia"}
C {devices/code_shown.sym} 950 -1000 0 0 {name=MODELS only_toplevel=true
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
C {launcher.sym} 710 -170 0 0 {name=h5
descr="load waves" 
tclcommand="xschem raw_read $netlist_dir/tb_buffer_ac_parax.raw ac"
}
C {lab_pin.sym} 740 -880 0 1 {name=p1 sig_type=std_logic lab=VOUT}
C {lab_pin.sym} 100 -940 0 0 {name=p2 lab=VIN}
C {lab_pin.sym} 330 -760 0 1 {name=p3 sig_type=std_logic lab=VDD}
C {vsource.sym} 240 -710 0 0 {name=VIN value=1.65 savecurrent=false}
C {gnd.sym} 240 -680 0 0 {name=l3 lab=GND}
C {lab_pin.sym} 240 -760 0 1 {name=p8 sig_type=std_logic lab=VIN}
C {parax_cap.sym} 710 -870 0 0 {name=C1 gnd=0 value=5p m=1}
C {res.sym} 660 -880 1 0 {name=R1
value=500
footprint=1206
device=resistor
m=1}
C {vsource.sym} 610 -910 0 1 {name=Vp value="dc 0 ac 1" savecurrent=false}
C {isource.sym} 610 -970 0 1 {name=Ip value="dc 0 ac 0"}
C {lab_pin.sym} 610 -940 2 0 {name=p4 lab=b}
C {gnd.sym} 650 -1000 0 0 {name=l5 lab=GND}
C {lab_pin.sym} 590 -860 0 0 {name=p6 lab=a}
C {vsource.sym} 330 -710 0 0 {name=VDD value=3.3 savecurrent=false}
C {gnd.sym} 330 -680 0 0 {name=l4 lab=GND}
C {res.sym} 170 -940 1 0 {name=ROUT_DAC
value=5100
footprint=1206
device=resistor
m=1}
C {buffer_parax.sym} 350 -910 0 0 {name=x2}
C {lab_pin.sym} 500 -900 0 1 {name=p5 sig_type=std_logic lab=VDD}
C {gnd.sym} 500 -880 0 0 {name=l1 lab=GND}
C {code.sym} 950 -780 0 0 {name=AC only_toplevel=false value=".option wnflag=1

.control
ac dec 50 1k 2G

* run 1: voltage injection
* default is Vp ac 1 and Vi ac0
let tv = -v(a)/v(b)

* run 2: current injection
alter @Vp[acmag] = 0
alter @Ip[acmag] = 1
ac dec 50 1k 2G
let ti = i(Vp)/(1 - i(Vp))

* Formula from Middlebrook method
let T   = (ac1.tv*ti - 1)/(ac1.tv + ti + 2)
let Tdb = db(T)
let Tph = 180/pi*cph(T)

* crossover frequency
meas ac fu  when Tdb=0

* 180 - |phu| is phase margin
meas ac phu find Tph at=fu
print (180 + phu)

* measuring loop gain at 8.28 MHz
* because TT clock max 50 MHz
* F_if/F_s = 0.175 gives tone at 8.28 MHz
meas ac T8M find Tdb at=8.28e6

* closed loop gain + phase to find how buffer 
* affects the two tones differently
alter @Vp[acmag] = 0
alter @Ip[acmag] = 0
alter @VIN[acmag] = 1
ac dec 50 1k 2G

* -ve sign removes inverting
let g   = -v(vout)/v(vin)
let gdb = db(g)
let gph = 180/pi*cph(g)
let gd  = -deriv(cph(g))/(2*pi)

meas ac g_dc   find gdb at=100e3
let t3 = g_dc - 3
meas ac f3db   when gdb=$&t3 fall=1

* 7.5 MHz center: tones 6.72 / 8.28 MHz
meas ac g75_lo  find gdb at=6.72e6
meas ac g75_hi  find gdb at=8.28e6
meas ac p75_lo  find gph at=6.72e6
meas ac p75_hi  find gph at=8.28e6
meas ac gd75_lo find gd  at=6.72e6
meas ac gd75_hi find gd  at=8.28e6

* 5 MHz center: tones 3.4375 / 6.5625 MHz
meas ac g5_lo   find gdb at=3.4375e6
meas ac g5_hi   find gdb at=6.5625e6
meas ac p5_lo   find gph at=3.4375e6
meas ac p5_hi   find gph at=6.5625e6
meas ac gd5_lo  find gd  at=3.4375e6
meas ac gd5_hi  find gd  at=6.5625e6

let flat75_dB  = g75_lo - g75_hi
let dgd75_ns   = (gd75_lo - gd75_hi)*1e9
let flat5_dB   = g5_lo - g5_hi
let dgd5_ns    = (gd5_lo - gd5_hi)*1e9
print g_dc f3db flat75_dB dgd75_ns flat5_dB dgd5_ns

let t_out = ac2.T
write tb_buffer_ac_parax.raw db(t_out) t_out db(ac1.tv) db(g) g gd
.endc"}
