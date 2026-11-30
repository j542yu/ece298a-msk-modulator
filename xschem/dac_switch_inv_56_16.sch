v {xschem version=3.4.4 file_version=1.2
}
G {}
K {}
V {}
S {}
E {}
N 130 -250 130 -220 {
lab=NOT_IN}
N 130 -160 130 -140 {
lab=VSS}
N 130 -330 130 -310 {
lab=VDD}
N 90 -280 90 -190 {
lab=IN}
C {title.sym} 160 -50 0 0 {name=l1 author="Judy Yu, Gracia Xia"}
C {symbols/pfet_03v3.sym} 110 -280 0 0 {name=XM1
L=0.7u
W=56u
nf=14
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
C {symbols/nfet_03v3.sym} 110 -190 0 0 {name=XM2
L=0.7u
W=16u
nf=4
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
C {iopin.sym} 130 -330 0 1 {name=p1 sig_type=std_logic lab=VDD}
C {iopin.sym} 130 -140 0 1 {name=p2 sig_type=std_logic lab=VSS}
C {ipin.sym} 90 -240 0 0 {name=p3 lab=IN}
C {opin.sym} 130 -240 0 0 {name=p4 lab=NOT_IN}
C {lab_pin.sym} 130 -280 0 1 {name=p5 sig_type=std_logic lab=VDD}
C {lab_pin.sym} 130 -190 0 1 {name=p6 sig_type=std_logic lab=VSS}
