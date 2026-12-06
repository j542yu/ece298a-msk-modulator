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
node="db(T)
ph(T)"
color="12 8"
dataset=-1
unitx=1
logx=1
logy=0

hilight_wave=0
x2=9.30103}
B 2 890 -620 1690 -220 {flags=graph
y1=0.082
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
node="db(T)
db(ac1.tv)"
color="12 8"
dataset=-1
unitx=1
logx=1
logy=0
x2=9.30103
hilight_wave=0}
T {No. of Data Rows : 316 
fu                  =  6.348031e+07 
phu                 =  -1.065424e+02 
(180 + phu) = 7.345760e+01 
t5m                 =  2.221133e+01} 1460 -730 0 0 0.3 0.3 { layer=6}
T {Tian's method} 680 -950 0 0 0.4 0.4 {}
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
C {code.sym} 960 -780 0 0 {name=AC_TEST only_toplevel=false value=".option wnflag=1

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

write tb_buffer_ac_parax.raw db(T) T db(ac1.tv)
.endc"}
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
