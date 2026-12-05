v {xschem version=3.4.4 file_version=1.2
}
G {}
K {}
V {}
S {}
E {}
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
so by setting XR3 ~= 5k and XR2 ~= 6.7k gives G ~= 0.66} 860 -510 0 0 0.3 0.3 { layer=14}
T {Cut loop to allow loop delay testing} 470 -580 0 0 0.3 0.3 {}
T {VREF is also port because tying VREF to 
ua[1] in layout so that can provide extra 
decoupling cap if VREF (voltage divided 
from VAPWR) is too noisy

And also can override voltage divider
since power supply would have lower impedance
than the voltage divider (50 kOhm)} 860 -710 0 0 0.3 0.3 {}
N 650 -300 690 -300 {
lab=VOUT}
N 670 -460 670 -300 {
lab=VOUT}
N 350 -460 350 -340 {
lab=#net1}
N 350 -520 380 -520 {
lab=#net1}
N 670 -520 670 -460 {
lab=VOUT}
N 350 -520 350 -460 {
lab=#net1}
N 350 -340 430 -340 {
lab=#net1}
N 380 -660 380 -520 {
lab=#net1}
N 440 -660 440 -520 {
lab=LOOP_1}
N 240 -260 400 -260 {
lab=VREF}
N 290 -260 290 -250 {
lab=VREF}
N 270 -200 270 -190 {
lab=VSS}
N 350 -280 350 -260 {
lab=VREF}
N 400 -260 430 -260 {
lab=VREF}
N 160 -260 180 -260 {
lab=VDD}
N 150 -260 160 -260 {
lab=VDD}
N 420 -200 420 -180 {
lab=VSS}
N 270 -190 270 -180 {
lab=VSS}
N 150 -340 290 -340 {
lab=VIN}
N 440 -520 460 -520 {
lab=LOOP_1}
N 640 -520 670 -520 {
lab=VOUT}
C {op_amp.sym} 520 -300 0 0 {name=x1}
C {opin.sym} 690 -300 0 0 {name=p1 sig_type=std_logic lab=VOUT}
C {ipin.sym} 150 -340 0 0 {name=p2 lab=VIN}
C {iopin.sym} 550 -210 0 0 {name=p5 sig_type=std_logic lab=VDD}
C {symbols/ppolyf_u_1k.sym} 410 -520 3 0 {name=R2
W=2e-6
L=13.4e-6
model=ppolyf_u_1k
spiceprefix=X
m=1}
C {symbols/ppolyf_u_1k.sym} 320 -340 3 0 {name=R3
W=2e-6
L=10e-6
model=ppolyf_u_1k
spiceprefix=X
m=1}
C {title.sym} 200 -60 0 0 {name=l2 author="Judy Yu, Gracia Xia"}
C {iopin.sym} 550 -190 0 0 {name=p3 sig_type=std_logic lab=VSS}
C {lab_pin.sym} 320 -320 0 0 {name=p6 sig_type=std_logic lab=VSS}
C {lab_pin.sym} 410 -500 0 0 {name=p7 sig_type=std_logic lab=VSS}
C {lab_pin.sym} 210 -240 0 0 {name=p8 sig_type=std_logic lab=VSS}
C {iopin.sym} 350 -280 2 1 {name=p4 sig_type=std_logic lab=VREF}
C {symbols/ppolyf_u_1k.sym} 210 -260 3 0 {name=R4
W=2e-6
L=100e-6
model=ppolyf_u_1k
spiceprefix=X
m=1}
C {symbols/ppolyf_u_1k.sym} 270 -230 2 1 {name=R5
W=2e-6
L=100e-6
model=ppolyf_u_1k
spiceprefix=X
m=1}
C {lab_pin.sym} 150 -260 0 0 {name=p10 lab=VDD}
C {lab_pin.sym} 270 -180 0 0 {name=p9 sig_type=std_logic lab=VSS}
C {lab_pin.sym} 250 -230 0 0 {name=p11 sig_type=std_logic lab=VSS}
C {lab_pin.sym} 420 -180 0 0 {name=p12 sig_type=std_logic lab=VSS}
C {iopin.sym} 460 -520 0 0 {name=p13 sig_type=std_logic lab=LOOP_1}
C {momcap_3p0_parax.sym} 420 -230 0 0 {name=x2}
C {lab_pin.sym} 400 -230 0 0 {name=p14 sig_type=std_logic lab=VSS}
C {momcap_1p5_parax.sym} 410 -660 1 0 {name=xCf}
C {lab_pin.sym} 410 -680 0 1 {name=p15 sig_type=std_logic lab=VSS}
