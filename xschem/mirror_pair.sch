v {xschem version=3.4.4 file_version=1.2
}
G {}
K {}
V {}
S {}
E {}
N 160 -160 290 -160 {
lab=M3_D}
N 120 -220 190 -220 {
lab=M3_D}
N 190 -220 190 -160 {
lab=M3_D}
N 120 -130 120 -100 {
lab=VSS}
N 360 -130 360 -100 {
lab=VSS}
N 290 -160 320 -160 {
lab=M3_D}
N 360 -220 390 -220 {
lab=M4_D}
N 340 -100 340 -70 {
lab=VSS}
N 120 -100 360 -100 {
lab=VSS}
N 360 -220 360 -190 {
lab=M4_D}
N 120 -220 120 -190 {
lab=M3_D}
N 160 -330 160 -300 {
lab=VSS}
N 120 -300 160 -300 {
lab=VSS}
N 230 -330 230 -300 {
lab=VSS}
N 230 -300 270 -300 {
lab=VSS}
N 120 -380 120 -360 {
lab=M3_D}
N 270 -380 270 -360 {
lab=M3_D}
N 160 -300 230 -300 {
lab=VSS}
C {iopin.sym} 340 -70 0 1 {name=p12 lab=VSS}
C {symbols/nfet_03v3.sym} 140 -160 0 1 {name=XM3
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
C {symbols/nfet_03v3.sym} 340 -160 0 0 {name=XM4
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
C {lab_pin.sym} 120 -160 0 0 {name=p3 sig_type=std_logic lab=VSS}
C {lab_pin.sym} 360 -160 0 1 {name=p4 sig_type=std_logic lab=VSS}
C {ipin.sym} 360 -220 2 1 {name=p17 sig_type=std_logic lab=M4_D}
C {ipin.sym} 190 -180 2 0 {name=p18 sig_type=std_logic lab=M3_D}
C {symbols/nfet_03v3.sym} 140 -330 0 1 {name=XM1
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
C {symbols/nfet_03v3.sym} 250 -330 0 0 {name=XM2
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
C {lab_pin.sym} 120 -380 2 0 {name=p1 sig_type=std_logic lab=M3_D}
C {lab_pin.sym} 270 -380 2 1 {name=p2 sig_type=std_logic lab=M3_D}
C {lab_pin.sym} 160 -320 0 1 {name=p5 sig_type=std_logic lab=VSS}
C {lab_pin.sym} 270 -330 0 1 {name=p6 sig_type=std_logic lab=VSS}
C {lab_pin.sym} 120 -330 0 0 {name=p7 sig_type=std_logic lab=VSS}
