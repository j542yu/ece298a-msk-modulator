v {xschem version=3.4.4 file_version=1.2
}
G {}
K {}
V {}
S {}
E {}
N 100 -110 100 -80 {
lab=VDD}
C {symbols/pfet_03v3.sym} 80 -80 0 0 {name=XM7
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
C {iopin.sym} 100 -80 0 0 {name=p9 sig_type=std_logic lab=VDD}
C {iopin.sym} 60 -80 2 0 {name=p16 sig_type=std_logic lab=vb}
C {iopin.sym} 100 -50 0 0 {name=p1 sig_type=std_logic lab=OUT}
