v {xschem version=3.4.4 file_version=1.2
}
G {}
K {}
V {}
S {}
E {}
B 2 60 -520 860 -120 {flags=graph
y1=0
y2=3.3
ypos1=0
ypos2=2
divy=5
subdivy=1
unity=1
x1=-7.85519e-07
x2=6.60952e-06
divx=5
subdivx=1
xlabmag=1.0
ylabmag=1.0
node="dac_ideal
in
rst_n
out
output_valid"
color="4 10 7 6 12"
dataset=-1
unitx=1
logx=0
logy=0
hilight_wave=-1}
C {launcher.sym} 740 -70 0 0 {name=h5
descr="load waves" 
tclcommand="xschem raw_read $netlist_dir/tb_mixed_rtl.raw tran"
}
C {code_shown.sym} 70 -820 0 0 {name=s1 only_toplevel=false value="* The digital portion of the circuit is specified in compiled Verilog.
* list the inputs and outputs
adut [ clk rst_n enable data_in analog_test output_valid ] [ b4 b3 b2 b1 b0 t6 t5 t4 t3 t2 t1 t0 ] null dut
.model dut d_cosim simulation="../modulator.so"

* module tt_um_modulator (
*   input wire clk,
*   input wire rst_n,
*   input wire enable,
*   input wire data_in,
*   input wire analog_test, // enable for ramp output

*   output wire [4:0] B,
*   output wire [6:0] T
);"}
C {code_shown.sym} 1000 -290 0 0 {name=SIM only_toplevel=false value=".option wnflag=1

.control
    tran 19n 6us
    write tb_mixed_rtl.raw
.endc
"}
C {code_shown.sym} 1000 -130 0 0 {name=STIMULI only_toplevel=false value=".include ./stimuli/modulator_5_3_stimuli.spice"}
C {code_shown.sym} 1000 -660 0 0 {name=IDEAL_DAC only_toplevel=false value=".model ideal_dac_bridge dac_bridge(out_low=0 out_high=3.3)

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

Bideal dac_ideal 0 V = (32*(V(vt0)+V(vt1)+V(vt2)+V(vt3)+V(vt4)+V(vt5)+V(vt6)) + V(vb0)+2*V(vb1)+4*V(vb2)+8*V(vb3)+16*V(vb4))/256"}
C {devices/code_shown.sym} 1540 -300 0 0 {name=MODELS only_toplevel=true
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
