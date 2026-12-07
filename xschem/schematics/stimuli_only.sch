v {xschem version=3.4.4 file_version=1.2
}
G {}
K {}
V {}
S {}
E {}
B 2 100 -520 900 -120 {flags=graph
y1=0
y2=3.3
ypos1=0
ypos2=2
divy=5
subdivy=1
unity=1
x1=1.09986e-05
x2=1.41952e-05
divx=5
subdivx=1
xlabmag=1.0
ylabmag=1.0
node="if_sel
in_sync
out
output_valid"
color="4 12 6 8"
dataset=-1
unitx=1
logx=0
logy=0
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
.endc"

spice_ignore=false}
