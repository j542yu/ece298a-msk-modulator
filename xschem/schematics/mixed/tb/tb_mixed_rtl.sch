v {xschem version=3.4.4 file_version=1.2
}
G {}
K {}
V {}
S {}
E {}
B 2 50 -500 850 -100 {flags=graph
y1=0
y2=3.3
ypos1=0
ypos2=2
divy=5
subdivy=1
unity=1
<<<<<<< HEAD
x1=7.89694e-06
x2=1.25882e-05
=======
x1=5.0714e-06
x2=7.81661e-06
>>>>>>> validation
divx=5
subdivx=1
xlabmag=1.0
ylabmag=1.0
node="if_sel_dig
<<<<<<< HEAD
out_dig
parax_out"
color="4 11 12"
=======
dac_ideal
out_dig
parax_out"
color="4 11 10 7"
>>>>>>> validation
dataset=-1
unitx=1
logx=0
logy=0
hilight_wave=2}
C {launcher.sym} 660 -30 0 0 {name=h5
descr="load waves" 
tclcommand="xschem raw_read $netlist_dir/tb_mixed_rtl_dec_7.raw tran"
}
C {code.sym} 40 -630 0 0 {name=DIGITAL only_toplevel=false value="
* The digital portion of the circuit is specified in compiled Verilog.
* list the inputs and outputs
adut [ clk rst_n enable data_in if_select1 if_select0 analog_test ] [ b4 b3 b2 b1 b0 t6 t5 t4 t3 t2 t1 t0 output_valid ]
+ null dut
.model dut d_cosim simulation=./modulator.so

* module tt_um_modulator (
*  input wire clk,
*  input wire rst_n,
*  input wire enable,
*  input wire data_in,
*  input wire [1:0] if_select,
*  input wire analog_test, // enable for ramp output
*
*  output wire [4:0] B,
*  output wire [6:0] T,
*  output wire output_valid
*);"}
C {analog_top_parax.sym} 1090 -310 0 0 {name=x2}
C {ipin.sym} 920 -460 0 0 {name=p13 sig_type=std_logic lab=vb0}
C {ipin.sym} 920 -430 0 0 {name=p14 sig_type=std_logic lab=vb1}
C {ipin.sym} 920 -400 0 0 {name=p15 sig_type=std_logic lab=vb2}
C {ipin.sym} 920 -370 0 0 {name=p16 sig_type=std_logic lab=vb3}
C {ipin.sym} 920 -340 0 0 {name=p17 sig_type=std_logic lab=vb4}
C {ipin.sym} 920 -310 0 0 {name=p18 sig_type=std_logic lab=vt0}
C {ipin.sym} 920 -280 0 0 {name=p19 sig_type=std_logic lab=vt1}
C {ipin.sym} 920 -250 0 0 {name=p20 sig_type=std_logic lab=vt2}
C {ipin.sym} 920 -220 0 0 {name=p21 sig_type=std_logic lab=vt3}
C {ipin.sym} 920 -190 0 0 {name=p22 sig_type=std_logic lab=vt4}
C {ipin.sym} 920 -160 0 0 {name=p23 sig_type=std_logic lab=vt5}
C {ipin.sym} 920 -130 0 0 {name=p24 sig_type=std_logic lab=vt6}
C {lab_pin.sym} 1250 -460 0 1 {name=p25 sig_type=std_logic lab=parax_out}
C {vsource.sym} 1330 -180 0 1 {name=VAPWR value=3.3 savecurrent=false}
C {gnd.sym} 1330 -150 0 1 {name=l1 lab=GND}
C {lab_pin.sym} 1330 -210 0 1 {name=p8 sig_type=std_logic lab=VAPWR}
C {gnd.sym} 1180 -90 0 0 {name=l2 lab=GND}
C {code.sym} 40 -790 0 0 {name=IDEAL_DAC only_toplevel=false value=".model ideal_dac_bridge dac_bridge(out_low=0 out_high=3.3)

a_b0 [b0] [vb0] ideal_dac_bridge
a_b1 [b1] [vb1] ideal_dac_bridge
a_b2 [b2] [vb2] ideal_dac_bridge
a_b3 [b3] [vb3] ideal_dac_bridge
a_b4 [b4] [vb4] ideal_dac_bridge

a_t0 [t0] [vt0] ideal_dac_bridge
a_t1 [t1] [vt1] ideal_dac_bridge
a_t2 [t2] [vt2] ideal_dac_bridge
a_t3 [t3] [vt3] ideal_dac_bridge
a_t4 [t4] [vt4] ideal_dac_bridge
a_t5 [t5] [vt5] ideal_dac_bridge
a_t6 [t6] [vt6] ideal_dac_bridge

Bideal dac_ideal 0 V = (32*(V(vt0)+V(vt1)+V(vt2)+V(vt3)+V(vt4)+V(vt5)+V(vt6)) +
+ V(vb0)+2*V(vb1)+4*V(vb2)+8*V(vb3)+16*V(vb4))/256"

spice_ignore=false}
C {code.sym} 200 -790 0 0 {name=MODELS only_toplevel=false value=".include /usr/local/share/pdk/gf180mcuD/libs.tech/ngspice/design.ngspice
.lib /usr/local/share/pdk/gf180mcuD/libs.tech/ngspice/sm141064.ngspice typical
.lib /usr/local/share/pdk/gf180mcuD/libs.tech/ngspice/sm141064.ngspice cap_mim
.lib /usr/local/share/pdk/gf180mcuD/libs.tech/ngspice/sm141064.ngspice res_typical
.lib /usr/local/share/pdk/gf180mcuD/libs.tech/ngspice/sm141064.ngspice moscap_typical
.lib /usr/local/share/pdk/gf180mcuD/libs.tech/ngspice/sm141064.ngspice mimcap_typical
* .lib /usr/local/share/pdk/gf180mcuD/libs.tech/ngspice/sm141064.ngspice res_statistical"}
C {lab_pin.sym} 1150 -90 0 0 {name=p1 sig_type=std_logic lab=VAPWR}
C {code_shown.sym} 60 -880 0 0 {name=STIMULI only_toplevel=false value=".include ./stimuli/modulator_stimuli.spice"}
C {code.sym} 200 -630 0 0 {name=SIM only_toplevel=false value=".option wnflag=1

.control
<<<<<<< HEAD
  tran 10n 15us
  meas tran iavg avg i(VAPWR) from=6u to=7u
  let p_avg = -iavg*3.3
  print p_avg
  write tb_mixed_rtl_dec_7.raw v(parax_out) v(dac_ideal) v(VAPWR) v(rst_n) v(output_valid) v(output_valid_dig) v(analog_test) v(data_in) v(in_sync_dig) v(clk) v(enable) v(out_dig) v(if_sel_dig) v(if_select0) v(if_select1)
=======
  tran 10n 85us
  meas tran iavg avg i(VAPWR) from=6u to=7u
  let p_avg = -iavg*3.3
  print p_avg
  write tb_mixed_rtl.raw v(parax_out) v(dac_ideal) v(VAPWR) v(rst_n) v(output_valid) v(output_valid_dig) v(analog_test) v(data_in) v(in_sync_dig) v(clk) v(enable) v(out_dig) v(if_sel_dig) v(if_select0) v(if_select1)
>>>>>>> validation
.endc"

spice_ignore=false}
