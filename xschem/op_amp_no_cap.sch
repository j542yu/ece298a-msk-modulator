v {xschem version=3.4.4 file_version=1.2
}
G {}
K {}
V {}
S {}
E {}
T {For LVS since lvs extraction doesn't
recognize capacitance of MOM caps} 250 -180 0 0 0.5 0.5 {}
T {Dummies at edge of
matched input diff pair
(M1, M2)} 130 -880 0 0 0.3 0.3 {}
T {Dummies at edge of
matched current mirror pair
(M3, M4)} 480 -880 0 0 0.3 0.3 {}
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
N 120 -780 120 -750 {
lab=tail}
N 120 -780 160 -780 {
lab=tail}
N 350 -780 350 -750 {
lab=tail}
N 310 -780 350 -780 {
lab=tail}
N 160 -750 310 -750 {
lab=tail}
N 160 -720 310 -720 {
lab=n2}
N 540 -740 540 -710 {
lab=VSS}
N 500 -710 540 -710 {
lab=VSS}
N 610 -740 610 -710 {
lab=VSS}
N 610 -710 650 -710 {
lab=VSS}
N 500 -790 500 -770 {
lab=n2}
N 650 -790 650 -770 {
lab=n2}
N 540 -710 610 -710 {
lab=VSS}
N 160 -780 310 -780 {
lab=tail}
N 240 -780 240 -750 {
lab=tail}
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
C {symbols/pfet_03v3.sym} 140 -750 0 0 {name=XM11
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
C {symbols/pfet_03v3.sym} 330 -750 0 1 {name=XM12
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
C {lab_pin.sym} 160 -720 0 1 {name=p22 lab=n2}
C {lab_pin.sym} 120 -750 2 1 {name=p26 sig_type=std_logic lab=tail}
C {symbols/nfet_03v3.sym} 520 -740 0 1 {name=XM9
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
C {symbols/nfet_03v3.sym} 630 -740 0 0 {name=XM10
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
C {lab_pin.sym} 500 -790 2 0 {name=p23 sig_type=std_logic lab=n2}
C {lab_pin.sym} 650 -790 2 1 {name=p24 sig_type=std_logic lab=n2}
C {lab_pin.sym} 540 -730 0 1 {name=p25 sig_type=std_logic lab=VSS}
C {lab_pin.sym} 650 -740 0 1 {name=p27 sig_type=std_logic lab=VSS}
C {lab_pin.sym} 500 -740 0 0 {name=p28 sig_type=std_logic lab=VSS}
