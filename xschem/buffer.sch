v {xschem version=3.4.4 file_version=1.2
}
G {}
K {}
V {}
S {}
E {}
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
lab=VOUT}
N 440 -520 670 -520 {
lab=VOUT}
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
N 150 -340 290 -340 {}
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
C {symbols/cap_mim_2f0fF.sym} 410 -660 3 0 {name=C2
W=27.4e-6
L=27.4e-6
model=cap_mim_2f0fF
spiceprefix=X
m=1}
C {title.sym} 200 -60 0 0 {name=l2 author="Judy Yu, Gracia Xia"}
C {iopin.sym} 550 -190 0 0 {name=p3 sig_type=std_logic lab=VSS}
C {lab_pin.sym} 320 -320 0 0 {name=p6 sig_type=std_logic lab=VSS}
C {lab_pin.sym} 410 -500 0 0 {name=p7 sig_type=std_logic lab=VSS}
C {lab_pin.sym} 210 -240 0 0 {name=p8 sig_type=std_logic lab=VSS}
C {lab_pin.sym} 350 -280 2 0 {name=p4 sig_type=std_logic lab=VREF}
C {symbols/ppolyf_u_1k.sym} 210 -260 3 0 {name=R4
W=2e-6
L=40e-6
model=ppolyf_u_1k
spiceprefix=X
m=1}
C {symbols/ppolyf_u_1k.sym} 270 -230 2 1 {name=R5
W=2e-6
L=40e-6
model=ppolyf_u_1k
spiceprefix=X
m=1}
C {lab_pin.sym} 150 -260 0 0 {name=p10 lab=VDD}
C {symbols/cap_mim_2f0fF.sym} 420 -230 2 0 {name=C3
W=54.8e-6
L=27.4e-6
model=cap_mim_2f0fF
spiceprefix=X
m=1}
C {lab_pin.sym} 270 -180 0 0 {name=p9 sig_type=std_logic lab=VSS}
C {lab_pin.sym} 250 -230 0 0 {name=p11 sig_type=std_logic lab=VSS}
C {lab_pin.sym} 420 -180 0 0 {name=p12 sig_type=std_logic lab=VSS}
