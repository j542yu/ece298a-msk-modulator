v {xschem version=3.4.4 file_version=1.2
}
G {}
K {}
V {}
S {}
E {}
B 2 60 -530 860 -130 {flags=graph
y1=-0.197818
y2=4.35038
ypos1=0
ypos2=2
divy=5
subdivy=1
unity=1
x1=-2.81235e-07
x2=1.46583e-06
divx=5
subdivx=1
xlabmag=1.0
ylabmag=1.0
node="data_in
parax_out
enable"
color="3 10 13"
dataset=-1
unitx=1
logx=0
logy=0
hilight_wave=1}
N 550 -690 660 -690 {
lab=GND}
C {launcher.sym} 740 -70 0 0 {name=h5
descr="load waves" 
tclcommand="xschem raw_read $netlist_dir/tb_mixed_layout_parax.raw tran"
}
C {code_shown.sym} 890 -140 0 0 {name=STIMULI only_toplevel=false value=".include ./stimuli/modulator_5_3_stimuli.spice"}
C {devices/code_shown.sym} 880 -530 0 0 {name=MODELS only_toplevel=true
format="tcleval( @value )"
value="
.include $::180MCU_MODELS/design.ngspice
.lib $::180MCU_MODELS/sm141064.ngspice typical
.lib $::180MCU_MODELS/sm141064.ngspice cap_mim
.lib $::180MCU_MODELS/sm141064.ngspice res_typical
.lib $::180MCU_MODELS/sm141064.ngspice moscap_typical
.lib $::180MCU_MODELS/sm141064.ngspice mimcap_typical
* .lib $::180MCU_MODELS/sm141064.ngspice res_statistical
"}
C {vsource.sym} 930 -640 0 1 {name=VAPWR value=3.3 savecurrent=false}
C {gnd.sym} 930 -610 0 1 {name=l1 lab=GND}
C {ipin.sym} 250 -710 0 0 {name=p1 lab=data_in}
C {ipin.sym} 250 -670 0 0 {name=p2 lab=enable}
C {ipin.sym} 250 -650 0 0 {name=p3 lab=clk}
C {ipin.sym} 250 -630 0 0 {name=p4 lab=rst_n}
C {code_shown.sym} 880 -330 0 0 {name=SIM only_toplevel=false value=".option wnflag=1

.control
    tran 10n 6us
    write tb_mixed_layout_parax.raw
.endc
"}
C {lab_pin.sym} 550 -710 0 1 {name=p5 sig_type=std_logic lab=parax_out}
C {top_parax.sym} 400 -670 0 0 {name=x1}
C {ipin.sym} 250 -690 0 0 {name=p6 lab=analog_test}
C {lab_pin.sym} 550 -650 0 1 {name=p7 sig_type=std_logic lab=VAPWR}
C {gnd.sym} 660 -690 0 0 {name=l2 lab=GND}
C {lab_pin.sym} 930 -670 0 1 {name=p8 sig_type=std_logic lab=VAPWR}
C {lab_pin.sym} 550 -670 0 1 {name=p9 sig_type=std_logic lab=output_valid}
