v {xschem version=3.4.4 file_version=1.2
}
G {}
K {}
V {}
S {}
E {}
N 100 -120 100 -90 {
lab=OUT}
N 100 -60 100 -30 {
lab=VSS}
C {opin.sym} 100 -120 0 0 {name=p19 lab=OUT}
C {symbols/nfet_03v3.sym} 80 -60 0 0 {name=XM6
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
C {iopin.sym} 100 -60 0 0 {name=p2 sig_type=std_logic lab=VSS}
C {iopin.sym} 60 -60 0 1 {name=p1 sig_type=std_logic lab=n1}
