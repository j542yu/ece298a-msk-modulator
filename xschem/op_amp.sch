v {xschem version=3.4.4 file_version=1.2
}
G {}
K {}
V {}
S {}
E {}
T {XM8 settles at whatever Vsg carries the 
current Rbias (XR2) lets through: 
Ibias = (3.3 V - Vsg8) / Rb 
       ~= (3.3 - 1.08) / 44k ~= 50 uA

Using resistors instead of diode-connected MOSFET
acting as high resistance because more predictable
(bias current's only device-dependent param is Vsg8
and resistor current changes linearly with VDD) } 10 -280 0 0 0.2 0.2 {}
T {XM5 mirrors 4x current from XM8} 470 -540 0 0 0.2 0.2 {}
T {XM7 mirrors 20x current from XM8} 960 -540 0 0 0.2 0.2 {}
T {ppolyf_u is wide P+
poly (unsalicided) which
has approx 350 ohm/sq} 540 -230 0 0 0.2 0.2 {}
T {Approx. Cc >= 0.22*CL for 60 deg PM. 
Assuming 5 pF parasitic cap at output 
pin with ~1 pF of routing, so 
CL = 6 pF and Cc = 1.5 pF (MIM cap, 2fF/um^2)} 700 -230 0 0 0.2 0.2 {}
T {Dummies at edge of
matched input diff pair} 110 -840 0 0 0.3 0.3 {}
N 320 -310 450 -310 {
lab=n2}
N 280 -390 280 -340 {
lab=n2}
N 280 -370 350 -370 {
lab=n2}
N 350 -370 350 -310 {
lab=n2}
N 280 -280 280 -250 {
lab=VSS}
N 520 -280 520 -250 {
lab=VSS}
N 520 -390 520 -340 {
lab=n1}
N 280 -480 280 -450 {
lab=tail}
N 280 -480 400 -480 {
lab=tail}
N 400 -480 520 -480 {
lab=tail}
N 520 -480 520 -450 {
lab=tail}
N 450 -310 480 -310 {
lab=n2}
N 400 -500 400 -480 {
lab=tail}
N 870 -280 870 -250 {
lab=VSS}
N 520 -370 550 -370 {
lab=n1}
N 550 -370 590 -370 {
lab=n1}
N 590 -370 610 -370 {
lab=n1}
N 670 -370 710 -370 {
lab=#net1}
N 770 -370 870 -370 {
lab=OUT}
N 870 -370 870 -340 {
lab=OUT}
N 280 -250 870 -250 {
lab=VSS}
N 870 -500 870 -370 {
lab=OUT}
N 400 -590 400 -560 {
lab=VDD}
N 870 -590 870 -560 {
lab=VDD}
N 110 -590 110 -560 {
lab=VDD}
N 150 -590 870 -590 {
lab=VDD}
N 110 -500 110 -410 {
lab=vb}
N 110 -590 150 -590 {
lab=VDD}
N 150 -530 150 -470 {
lab=vb}
N 110 -470 150 -470 {
lab=vb}
N 110 -350 110 -320 {
lab=VSS}
N 500 -250 500 -220 {
lab=VSS}
N 580 -370 580 -310 {
lab=n1}
N 580 -310 830 -310 {
lab=n1}
N 490 -630 490 -590 {
lab=VDD}
N 280 -420 310 -420 {
lab=tail}
N 310 -450 310 -420 {
lab=tail}
N 280 -450 310 -450 {
lab=tail}
N 490 -420 520 -420 {
lab=tail}
N 490 -450 490 -420 {
lab=tail}
N 490 -450 520 -450 {
lab=tail}
N 130 -780 130 -750 {
lab=#net2}
N 130 -780 170 -780 {
lab=#net2}
N 360 -780 360 -750 {
lab=#net3}
N 320 -780 360 -780 {
lab=#net3}
N 170 -750 320 -750 {
lab=tail}
N 170 -720 320 -720 {
lab=n2}
N 550 -740 550 -710 {
lab=VSS}
N 510 -710 550 -710 {
lab=VSS}
N 620 -740 620 -710 {
lab=VSS}
N 620 -710 660 -710 {
lab=VSS}
N 510 -790 510 -770 {
lab=n2}
N 660 -790 660 -770 {
lab=n2}
N 550 -710 620 -710 {
lab=VSS}
C {iopin.sym} 490 -630 0 1 {name=p11 lab=VDD}
C {iopin.sym} 500 -220 0 1 {name=p12 lab=VSS}
C {ipin.sym} 560 -420 0 1 {name=p13 lab=VPLUS}
C {ipin.sym} 240 -420 0 0 {name=p14 lab=VMINUS}
C {opin.sym} 870 -430 0 0 {name=p19 lab=OUT}
C {title.sym} 170 -50 0 0 {name=l1 author="Judy Yu, Gracia Xia"}
C {symbols/pfet_03v3.sym} 260 -420 0 0 {name=XM1
L=0.7u
W=256u
nf=16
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
C {symbols/pfet_03v3.sym} 540 -420 0 1 {name=XM2
L=0.7u
W=256u
nf=16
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
C {symbols/nfet_03v3.sym} 300 -310 0 1 {name=XM3
L=0.7u
W=32u
nf=2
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
C {symbols/nfet_03v3.sym} 500 -310 0 0 {name=XM4
L=0.7u
W=32u
nf=2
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
C {symbols/pfet_03v3.sym} 380 -530 0 0 {name=XM5
L=0.7u
W=288u
nf=16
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
C {symbols/nfet_03v3.sym} 850 -310 0 0 {name=XM6
L=0.7u
W=320u
nf=20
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
C {symbols/pfet_03v3.sym} 850 -530 0 0 {name=XM7
L=0.7u
W=1440u
nf=80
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
C {symbols/pfet_03v3.sym} 130 -530 0 1 {name=XM8
L=0.7u
W=72u
nf=4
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
C {lab_pin.sym} 110 -320 0 0 {name=p1 sig_type=std_logic lab=VSS}
C {lab_pin.sym} 280 -310 0 0 {name=p3 sig_type=std_logic lab=VSS}
C {lab_pin.sym} 520 -310 0 1 {name=p4 sig_type=std_logic lab=VSS}
C {lab_pin.sym} 870 -310 0 1 {name=p2 sig_type=std_logic lab=VSS}
C {lab_pin.sym} 110 -530 0 0 {name=p7 sig_type=std_logic lab=VDD}
C {lab_pin.sym} 400 -530 0 1 {name=p8 sig_type=std_logic lab=VDD}
C {lab_pin.sym} 870 -530 0 1 {name=p9 sig_type=std_logic lab=VDD}
C {symbols/ppolyf_u_1k.sym} 110 -380 0 1 {name=R2
W=2e-6
L=88e-6
model=ppolyf_u_1k
spiceprefix=X
m=1}
C {symbols/ppolyf_u.sym} 640 -370 3 1 {name=R1
W=2e-6
L=2e-6
model=ppolyf_u
spiceprefix=X
m=1}
C {lab_pin.sym} 130 -380 0 1 {name=p10 sig_type=std_logic lab=VSS}
C {lab_pin.sym} 640 -390 0 1 {name=p15 sig_type=std_logic lab=VSS}
C {lab_pin.sym} 150 -530 2 0 {name=p5 sig_type=std_logic lab=vb}
C {lab_pin.sym} 360 -530 2 1 {name=p6 sig_type=std_logic lab=vb}
C {lab_pin.sym} 830 -530 2 1 {name=p16 sig_type=std_logic lab=vb}
C {lab_pin.sym} 520 -370 2 1 {name=p17 sig_type=std_logic lab=n1}
C {lab_pin.sym} 350 -330 2 0 {name=p18 sig_type=std_logic lab=n2}
C {lab_pin.sym} 400 -490 2 1 {name=p20 sig_type=std_logic lab=tail}
C {momcap_1p5_parax.sym} 740 -370 3 0 {}
C {lab_pin.sym} 740 -350 0 1 {name=p21 sig_type=std_logic lab=VSS}
C {symbols/pfet_03v3.sym} 150 -750 0 0 {name=XM11
L=0.7u
W=16u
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
C {symbols/pfet_03v3.sym} 340 -750 0 1 {name=XM12
L=0.7u
W=16u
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
C {lab_pin.sym} 170 -720 0 1 {name=p22 lab=n2}
C {lab_pin.sym} 170 -750 2 0 {name=p26 sig_type=std_logic lab=tail}
C {symbols/nfet_03v3.sym} 530 -740 0 1 {name=XM9
L=0.7u
W=16u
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
C {symbols/nfet_03v3.sym} 640 -740 0 0 {name=XM10
L=0.7u
W=16u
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
C {lab_pin.sym} 510 -790 2 0 {name=p23 sig_type=std_logic lab=n2}
C {lab_pin.sym} 660 -790 2 1 {name=p24 sig_type=std_logic lab=n2}
C {lab_pin.sym} 550 -730 0 1 {name=p25 sig_type=std_logic lab=VSS}
C {lab_pin.sym} 660 -740 0 1 {name=p27 sig_type=std_logic lab=VSS}
C {lab_pin.sym} 510 -740 0 0 {name=p28 sig_type=std_logic lab=VSS}
