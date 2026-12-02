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
T {Tian's method} 400 -1450 0 0 0.4 0.4 {}
T {Vout = -G*Vin + (1 + G)*Vref = Vref - G (Vin - Vref)
from combining inverting and non-inverting
op-amp formula since VPLUS is not grounded
(using GND as VSS thus Vref is 3.3V/2 instead of 0)

G = XR2/(XR3 + ROUT_DAC)

Since DAC outputs roughly rail-to-rail but 
op-amp's VTC non-linear below ~150mV and above ~3V
(see tb_op_amp_dc_follower.sch),
using inverting op-amp config instead of follower
to attenuate the DAC input by factor of 2/3 so that
bounds are 1.65 - (2/3)*(0 - 1.65) = 3.135V for Vin = 0
and 1.65 - (2/3)*(3.3 - 1.65) = 0.165V for Vin = 3.3V

From tb_dac_rout.sch, found that ROUT_DAC = 5.1k
so by setting XR3 ~= 5k and XR2 ~= 6.7k gives G ~= 0.66} 530 -1050 0 0 0.3 0.3 { layer=14}
T {No. of Data Rows : 316
fu                  =  7.846156e+07
phu                 =  -9.669803e+01
(180 + phu) = 8.330197e+01
t5m                 =  2.344260e+01} 1470 -730 0 0 0.3 0.3 { layer=6}
N 320 -910 320 -890 {
lab=VDD}
N 230 -910 230 -890 {
lab=VIN}
N 680 -1140 730 -1140 {
lab=VOUT}
N 540 -1140 580 -1140 {
lab=a}
N 380 -1360 380 -1340 {
lab=b}
N 490 -1360 560 -1360 {
lab=a}
N 560 -1300 560 -1140 {
lab=a}
N 240 -1300 240 -1180 {
lab=#net1}
N 560 -1140 560 -1120 {
lab=a}
N 580 -1140 620 -1140 {
lab=a}
N 240 -1360 270 -1360 {
lab=#net1}
N 330 -1360 430 -1360 {
lab=b}
N 560 -1360 560 -1300 {
lab=a}
N 240 -1360 240 -1300 {
lab=#net1}
N 240 -1180 320 -1180 {
lab=#net1}
N 140 -1180 180 -1180 {
lab=#net2}
N 40 -1180 80 -1180 {
lab=VIN}
N 270 -1500 270 -1360 {
lab=#net1}
N 330 -1500 330 -1360 {
lab=b}
N 130 -1100 290 -1100 {
lab=VREF}
N 180 -1100 180 -1090 {
lab=VREF}
N 160 -1040 160 -1030 {
lab=GND}
N 240 -1120 240 -1100 {
lab=VREF}
N 290 -1100 320 -1100 {
lab=VREF}
N 50 -1100 70 -1100 {
lab=VDD}
N 40 -1100 50 -1100 {
lab=VDD}
N 440 -1030 440 -1020 {
lab=GND}
N 290 -1100 320 -1100 {
lab=VREF}
N 310 -1040 310 -1020 {
lab=GND}
C {op_amp.sym} 410 -1140 0 0 {name=x1}
C {gnd.sym} 440 -1020 0 0 {name=l1 lab=GND}
C {lab_pin.sym} 730 -1140 0 1 {name=p1 sig_type=std_logic lab=VOUT}
C {lab_pin.sym} 40 -1180 0 0 {name=p2 lab=VIN}
C {title.sym} 180 -60 0 0 {name=l2 author="Judy Yu, Gracia Xia"}
C {lab_pin.sym} 320 -910 0 1 {name=p3 sig_type=std_logic lab=VDD}
C {lab_pin.sym} 440 -1050 0 1 {name=p5 sig_type=std_logic lab=VDD}
C {vsource.sym} 230 -860 0 0 {name=VIN value=1.65 savecurrent=false}
C {gnd.sym} 230 -830 0 0 {name=l3 lab=GND}
C {lab_pin.sym} 230 -910 0 1 {name=p8 sig_type=std_logic lab=VIN}
C {parax_cap.sym} 700 -1130 0 0 {name=C1 gnd=0 value=5p m=1}
C {devices/code_shown.sym} 960 -1510 0 0 {name=MODELS only_toplevel=true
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
C {res.sym} 650 -1140 1 0 {name=R1
value=500
footprint=1206
device=resistor
m=1}
C {vsource.sym} 460 -1360 3 1 {name=Vp value="dc 0 ac 1" savecurrent=false}
C {isource.sym} 380 -1310 2 1 {name=Ip value="dc 0 ac 0"}
C {lab_pin.sym} 380 -1340 0 0 {name=p4 lab=b}
C {gnd.sym} 380 -1280 0 0 {name=l5 lab=GND}
C {lab_pin.sym} 560 -1120 0 0 {name=p6 lab=a}
C {code.sym} 970 -1290 0 0 {name=AC_TEST only_toplevel=false value=".option wnflag=1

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

write tb_op_amp_ac.raw db(T) T db(ac1.tv)
.endc"}
C {symbols/ppolyf_u_1k.sym} 300 -1360 3 0 {name=R2
W=2e-6
L=13.4e-6
model=ppolyf_u_1k
spiceprefix=X
m=1}
C {symbols/ppolyf_u_1k.sym} 210 -1180 3 0 {name=R3
W=2e-6
L=10e-6
model=ppolyf_u_1k
spiceprefix=X
m=1}
C {vsource.sym} 320 -860 0 0 {name=VDD value=3.3 savecurrent=false}
C {gnd.sym} 320 -830 0 0 {name=l4 lab=GND}
C {res.sym} 110 -1180 1 0 {name=ROUT_DAC
value=5100
footprint=1206
device=resistor
m=1}
C {gnd.sym} 210 -1160 0 0 {name=l6 lab=GND}
C {gnd.sym} 300 -1340 0 0 {name=l7 lab=GND}
C {launcher.sym} 710 -170 0 0 {name=h5
descr="load waves" 
tclcommand="xschem raw_read $netlist_dir/tb_op_amp_ac.raw ac"
}
C {lab_pin.sym} 240 -1120 2 0 {name=p7 sig_type=std_logic lab=VREF}
C {symbols/ppolyf_u_1k.sym} 100 -1100 3 0 {name=R4
W=2e-6
L=40e-6
model=ppolyf_u_1k
spiceprefix=X
m=1}
C {symbols/ppolyf_u_1k.sym} 160 -1070 2 1 {name=R5
W=2e-6
L=40e-6
model=ppolyf_u_1k
spiceprefix=X
m=1}
C {lab_pin.sym} 40 -1100 0 0 {name=p10 lab=VDD}
C {gnd.sym} 160 -1030 0 0 {name=l8 lab=GND}
C {gnd.sym} 140 -1070 0 1 {name=l9 lab=GND}
C {gnd.sym} 100 -1080 0 1 {name=l10 lab=GND}
C {momcap_1p5_parax.sym} 300 -1500 3 0 {name=XCf}
C {gnd.sym} 300 -1480 0 0 {name=l12 lab=GND}
C {gnd.sym} 310 -1020 0 0 {name=l11 lab=GND}
C {momcap_3p0_parax.sym} 310 -1070 0 0 {name=XCref}
C {gnd.sym} 290 -1070 0 1 {name=l13 lab=GND}
