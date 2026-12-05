v {xschem version=3.4.4 file_version=1.2
}
G {}
K {}
V {}
S {}
E {}
N 200 -130 230 -130 {
lab=M1_M2_S}
N 230 -160 230 -130 {
lab=M1_M2_S}
N 200 -160 230 -160 {
lab=M1_M2_S}
N 410 -130 440 -130 {
lab=M1_M2_S}
N 410 -160 410 -130 {
lab=M1_M2_S}
N 410 -160 440 -160 {
lab=M1_M2_S}
N 200 -200 200 -160 {
lab=M1_M2_S}
N 200 -200 440 -200 {
lab=M1_M2_S}
N 440 -200 440 -160 {
lab=M1_M2_S}
N 200 -100 200 -50 {
lab=M1_D}
N 440 -100 440 -50 {
lab=M2_D}
N 50 -350 50 -320 {
lab=#net1}
N 50 -350 90 -350 {
lab=#net1}
N 330 -350 330 -320 {
lab=#net2}
N 290 -350 330 -350 {
lab=#net2}
C {ipin.sym} 480 -130 0 1 {name=p13 lab=VPLUS}
C {ipin.sym} 160 -130 0 0 {name=p14 lab=VMINUS}
C {symbols/pfet_03v3.sym} 180 -130 0 0 {name=XM1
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
C {symbols/pfet_03v3.sym} 460 -130 0 1 {name=XM2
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
C {ipin.sym} 200 -200 0 0 {name=p1 lab=M1_M2_S}
C {ipin.sym} 200 -50 0 0 {name=p2 lab=M1_D}
C {ipin.sym} 440 -50 0 0 {name=p3 lab=M2_D}
C {symbols/pfet_03v3.sym} 70 -320 0 0 {name=XM3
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
C {symbols/pfet_03v3.sym} 310 -320 0 1 {name=XM4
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
C {lab_pin.sym} 90 -290 0 1 {name=p4 lab=M1_D}
C {lab_pin.sym} 90 -320 0 1 {name=p6 lab=M1_M2_S}
C {lab_pin.sym} 290 -320 0 0 {name=p7 lab=M1_M2_S}
C {lab_pin.sym} 290 -290 0 0 {name=p5 lab=M1_D}
