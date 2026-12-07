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
T {Tian's method} 330 -1150 0 0 0.4 0.4 {}
T {fu                  =  8.206754e+07
phu                 =  -1.058149e+02
(180 + phu) = 7.418510e+01
t5m                 =  2.311865e+01
t11m                =  1.646942e+01} 1450 -750 0 0 0.3 0.3 { layer=6}
T {DAC has output resistance of 5.1 kOhm
See tb_dac_rout.sch} 90 -1240 0 0 0.3 0.3 {}
T {g_dc = -3.47360e+00
f3db = 1.386489e+07
flat10_db = 9.266840e-01
dgd10_ns = 1.588763e+00
flat5_db = 6.218160e-01
dgd5_ns = 1.482790e+00} 2310 -770 0 0 0.3 0.3 { layer=6}
T {This gives loop gain and phase margin measurements} 1290 -800 0 0 0.3 0.3 {}
T {This gives delay and gain difference measurements
between the two MSK tones, for centered at 5 and 10 MHz} 2110 -820 0 0 0.3 0.3 {}
N 320 -910 320 -890 {
lab=VDD}
N 230 -910 230 -890 {
lab=VIN}
N 680 -1040 730 -1040 {
lab=VOUT}
N 580 -1040 580 -1020 {
lab=a}
N 90 -1100 130 -1100 {
lab=VIN}
N 490 -1080 560 -1080 {
lab=a}
N 560 -1080 560 -1040 {
lab=a}
N 560 -1040 600 -1040 {
lab=a}
N 600 -1160 640 -1160 {
lab=GND}
N 490 -1100 600 -1100 {
lab=b}
N 600 -1040 620 -1040 {
lab=a}
C {lab_pin.sym} 730 -1040 0 1 {name=p1 sig_type=std_logic lab=VOUT}
C {lab_pin.sym} 90 -1100 0 0 {name=p2 lab=VIN}
C {title.sym} 180 -60 0 0 {name=l2 author="Judy Yu, Gracia Xia"}
C {lab_pin.sym} 320 -910 0 1 {name=p3 sig_type=std_logic lab=VDD}
C {vsource.sym} 230 -860 0 0 {name=VIN value=1.65 savecurrent=false}
C {gnd.sym} 230 -830 0 0 {name=l3 lab=GND}
C {lab_pin.sym} 230 -910 0 1 {name=p8 sig_type=std_logic lab=VIN}
C {parax_cap.sym} 700 -1030 0 0 {name=C1 gnd=0 value=2.5p m=1}
C {devices/code_shown.sym} 890 -1130 0 0 {name=MODELS only_toplevel=true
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
C {res.sym} 650 -1040 1 0 {name=R1
value=500
footprint=1206
device=resistor
m=1}
C {vsource.sym} 600 -1070 0 1 {name=Vp value="dc 0 ac 1" savecurrent=false}
C {isource.sym} 600 -1130 0 1 {name=Ip value="dc 0 ac 0"}
C {lab_pin.sym} 600 -1100 2 0 {name=p4 lab=b}
C {gnd.sym} 640 -1160 0 0 {name=l5 lab=GND}
C {lab_pin.sym} 580 -1020 0 0 {name=p6 lab=a}
C {vsource.sym} 320 -860 0 0 {name=VDD value=3.3 savecurrent=false}
C {gnd.sym} 320 -830 0 0 {name=l4 lab=GND}
C {res.sym} 160 -1100 1 0 {name=ROUT_DAC
value=5100
footprint=1206
device=resistor
m=1}
C {launcher.sym} 710 -170 0 0 {name=h5
descr="load waves" 
tclcommand="xschem raw_read $netlist_dir/tb_buffer_ac.raw ac"
}
C {buffer.sym} 340 -1060 0 0 {name=x2}
C {lab_pin.sym} 490 -1040 0 1 {name=p5 sig_type=std_logic lab=VDD}
C {gnd.sym} 490 -1020 0 0 {name=l1 lab=GND}
C {parax_cap.sym} 610 -1030 0 0 {name=C2 gnd=0 value=2.5p m=1}
C {code.sym} 900 -880 0 0 {name=AC only_toplevel=false value=".option wnflag=1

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

* measuring loop gain at 5 MHz
* because TT clock max 50 MHz
* and with F_if/F_s = 0.1 in the digital
* logic, IF = 5 MHz
meas ac T5M find Tdb at=5e6
* F_if/F_s = 0.2 gives IF = 11.5625 MHz
meas ac T11M find Tdb at=11.5625e6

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

* 10 MHz center: tones 8.4375 / 11.5625 MHz
meas ac g10_lo  find gdb at=8.4375e6
meas ac g10_hi  find gdb at=11.5625e6
meas ac p10_lo  find gph at=8.4375e6
meas ac p10_hi  find gph at=11.5625e6
meas ac gd10_lo find gd  at=8.4375e6
meas ac gd10_hi find gd  at=11.5625e6

* 5 MHz center: tones 3.4375 / 6.5625 MHz
meas ac g5_lo   find gdb at=3.4375e6
meas ac g5_hi   find gdb at=6.5625e6
meas ac p5_lo   find gph at=3.4375e6
meas ac p5_hi   find gph at=6.5625e6
meas ac gd5_lo  find gd  at=3.4375e6
meas ac gd5_hi  find gd  at=6.5625e6

let flat10_dB  = g10_lo - g10_hi
let dgd10_ns   = (gd10_lo - gd10_hi)*1e9
let flat5_dB   = g5_lo - g5_hi
let dgd5_ns    = (gd5_lo - gd5_hi)*1e9
print g_dc f3db flat10_dB dgd10_ns flat5_dB dgd5_ns

let t_out = ac2.T
write tb_buffer_ac.raw db(t_out) t_out db(ac1.tv) db(g) g gd
.endc"}
