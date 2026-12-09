v {xschem version=3.4.4 file_version=1.2
}
G {}
K {}
V {}
S {}
E {}
<<<<<<< HEAD
B 2 100 -520 900 -120 {flags=graph
=======
B 2 50 -490 850 -90 {flags=graph
>>>>>>> validation
y1=0
y2=3.3
ypos1=0
ypos2=2
divy=5
subdivy=1
unity=1
<<<<<<< HEAD
x1=1.09986e-05
x2=1.41952e-05
=======
x1=9.13535e-06
x2=1.97636e-05
>>>>>>> validation
divx=5
subdivx=1
xlabmag=1.0
ylabmag=1.0
<<<<<<< HEAD
node="if_sel
in_sync
out
output_valid"
color="4 12 6 8"
=======


>>>>>>> validation
dataset=-1
unitx=1
logx=0
logy=0
<<<<<<< HEAD
hilight_wave=1}
C {launcher.sym} 790 -80 0 0 {name=h5
descr="load waves" 
tclcommand="xschem raw_read $netlist_dir/stimuli_only.raw tran"
}
C {code_shown.sym} 100 -570 0 0 {name=STIMULI only_toplevel=false value=".include ./stimuli/modulator_stimuli.spice"}
C {code.sym} 920 -240 0 0 {name=SIM only_toplevel=false value=".option wnflag=1

.control
  tran 10n 15us
  write stimuli_only.raw
=======
color="6 9 7"
node="out_dig
output_valid_dig
in_sync_dig"}
C {launcher.sym} 730 -60 0 0 {name=h5
descr="load waves" 
tclcommand="xschem raw_read $netlist_dir/tb_stimuli_only.raw tran"
}
C {code_shown.sym} 880 -110 0 0 {name=STIMULI only_toplevel=false value=".include ./stimuli/modulator_stimuli.spice"}
C {code.sym} 870 -280 0 0 {name=SIM only_toplevel=false value=".option wnflag=1

.control
  tran 10n 25us
  write tb_stimuli_only.raw v(rst_n) v(output_valid_dig) v(analog_test) v(data_in) v(in_sync_dig) v(clk) v(enable) v(out_dig) v(if_sel_dig) v(if_select0) v(if_select1)
>>>>>>> validation
.endc"

spice_ignore=false}
