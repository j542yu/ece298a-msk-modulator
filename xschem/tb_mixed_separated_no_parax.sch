v {xschem version=3.4.4 file_version=1.2
}
G {}
K {}
V {}
S {}
E {}
B 2 60 -520 860 -120 {flags=graph
y1=-0.528375
y2=3.61882
ypos1=0
ypos2=2
divy=5
subdivy=1
unity=1
x1=-3.66337e-08
x2=1.53913e-06
divx=5
subdivx=1
xlabmag=1.0
ylabmag=1.0
node="data_in
dac_no_parax_out"
color="3 10"
dataset=-1
unitx=1
logx=0
logy=0
}
N 450 -640 510 -640 {
lab=GND}
C {vsource.sym} 450 -590 0 1 {name=V1 value=3.3 savecurrent=false}
C {gnd.sym} 450 -560 0 1 {name=l1 lab=GND}
C {ipin.sym} 150 -660 0 0 {name=p1 lab=data_in}
C {ipin.sym} 150 -640 0 0 {name=p2 lab=enable}
C {ipin.sym} 150 -620 0 0 {name=p3 lab=clk}
C {ipin.sym} 150 -600 0 0 {name=p4 lab=rst_n}
C {launcher.sym} 740 -70 0 0 {name=h5
descr="load waves" 
tclcommand="xschem raw_read $netlist_dir/tb_mixed_no_parax.raw tran"
}
C {code_shown.sym} 930 -380 0 0 {name=SIM only_toplevel=false value=".option wnflag=1

.control
    tran 10n 850ns
    write tb_mixed_no_parax.raw
.endc
"}
C {code_shown.sym} 940 -180 0 0 {name=STIMULI only_toplevel=false value=".include ./stimuli/modulator_5_3_stimuli.spice"}
C {code_shown.sym} 930 -480 0 0 {name=CORNER only_toplevel=false value=".include /usr/local/share/pdk/gf180mcuD/libs.tech/ngspice/design.ngspice
.lib /usr/local/share/pdk/gf180mcuD/libs.tech/ngspice/sm141064.ngspice typical
.lib /usr/local/share/pdk/gf180mcuD/libs.tech/ngspice/sm141064.ngspice res_typical"}
C {gnd.sym} 510 -640 0 0 {name=l2 lab=GND}
C {opin.sym} 450 -660 0 0 {name=p29 lab=dac_no_parax_out}
C {tt_um_ece298a_msk_modulator_no_parax_separated.sym} 300 -630 0 0 {name=x1}
