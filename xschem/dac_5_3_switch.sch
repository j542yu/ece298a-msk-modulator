v {xschem version=3.4.4 file_version=1.2
}
G {}
K {}
V {}
S {}
E {}
N 420 -730 450 -730 {
lab=B[0]}
N 420 -610 450 -610 {
lab=B[1]}
N 420 -480 450 -480 {
lab=B[2]}
N 420 -350 450 -350 {
lab=B[3]}
N 420 -220 450 -220 {
lab=B[4]}
N 460 -750 460 -230 {bus=true
lab=B[4:0]}
N 280 -730 420 -730 {
lab=B[0]}
N 280 -610 420 -610 {
lab=B[1]}
N 280 -480 420 -480 {
lab=B[2]}
N 280 -350 420 -350 {
lab=B[3]}
N 280 -220 420 -220 {
lab=B[4]}
N 940 -980 970 -980 {
lab=T_5_3[0]}
N 940 -860 970 -860 {
lab=T_5_3[1]}
N 940 -730 970 -730 {
lab=T_5_3[2]}
N 940 -610 970 -610 {
lab=T_5_3[3]}
N 940 -480 970 -480 {
lab=T_5_3[4]}
N 940 -350 970 -350 {
lab=T_5_3[5]}
N 940 -220 970 -220 {
lab=T_5_3[6]}
N 980 -1020 980 -230 {bus=true
lab=T_5_3[6:0]}
N 780 -980 940 -980 {
lab=T_5_3[0]}
N 780 -860 940 -860 {
lab=T_5_3[1]}
N 780 -730 940 -730 {
lab=T_5_3[2]}
N 780 -610 940 -610 {
lab=T_5_3[3]}
N 780 -480 940 -480 {
lab=T_5_3[4]}
N 780 -350 940 -350 {
lab=T_5_3[5]}
N 780 -220 940 -220 {
lab=T_5_3[6]}
C {dac_5_3.sym} 1440 -370 0 0 {name=x1}
C {dac_switch_inv_14_4.sym} 230 -730 0 0 {name=x19}
C {iopin.sym} 250 -690 0 0 {name=p35 sig_type=std_logic lab=VDD_SW}
C {dac_switch_inv_14_4.sym} 230 -610 0 0 {name=x20}
C {lab_pin.sym} 250 -570 0 1 {name=p36 sig_type=std_logic lab=VDD_SW}
C {dac_switch_inv_14_4.sym} 230 -480 0 0 {name=x21}
C {lab_pin.sym} 250 -440 0 1 {name=p37 sig_type=std_logic lab=VDD_SW}
C {dac_switch_inv_28_8.sym} 230 -350 0 0 {name=x22}
C {lab_pin.sym} 250 -310 0 1 {name=p38 sig_type=std_logic lab=VDD_SW}
C {dac_switch_inv_56_16.sym} 230 -220 0 0 {name=x23}
C {lab_pin.sym} 250 -180 0 1 {name=p39 sig_type=std_logic lab=VDD_SW}
C {lab_pin.sym} 250 -670 0 1 {name=p45 sig_type=std_logic lab=VGND}
C {lab_pin.sym} 250 -550 0 1 {name=p46 sig_type=std_logic lab=VGND}
C {lab_pin.sym} 250 -420 0 1 {name=p47 sig_type=std_logic lab=VGND}
C {lab_pin.sym} 250 -290 0 1 {name=p48 sig_type=std_logic lab=VGND}
C {lab_pin.sym} 250 -160 0 1 {name=p49 sig_type=std_logic lab=VGND}
C {ipin.sym} 190 -730 0 0 {name=p50 sig_type=std_logic lab=nb0}
C {ipin.sym} 190 -610 0 0 {name=p51 sig_type=std_logic lab=nb1}
C {ipin.sym} 190 -480 0 0 {name=p52 sig_type=std_logic lab=nb2}
C {ipin.sym} 190 -350 0 0 {name=p53 sig_type=std_logic lab=nb3}
C {ipin.sym} 190 -220 0 0 {name=p54 sig_type=std_logic lab=nb4}
C {dac_switch_inv_56_16.sym} 730 -980 0 0 {name=x3}
C {dac_switch_inv_56_16.sym} 730 -860 0 0 {name=x4}
C {dac_switch_inv_56_16.sym} 730 -730 0 0 {name=x5}
C {dac_switch_inv_56_16.sym} 730 -610 0 0 {name=x6}
C {dac_switch_inv_56_16.sym} 730 -480 0 0 {name=x7}
C {dac_switch_inv_56_16.sym} 730 -350 0 0 {name=x8}
C {dac_switch_inv_56_16.sym} 730 -220 0 0 {name=x9}
C {lab_pin.sym} 750 -570 0 1 {name=p55 sig_type=std_logic lab=VDD_SW}
C {lab_pin.sym} 750 -440 0 1 {name=p56 sig_type=std_logic lab=VDD_SW}
C {lab_pin.sym} 750 -310 0 1 {name=p57 sig_type=std_logic lab=VDD_SW}
C {lab_pin.sym} 750 -180 0 1 {name=p58 sig_type=std_logic lab=VDD_SW}
C {lab_pin.sym} 750 -550 0 1 {name=p62 sig_type=std_logic lab=VGND}
C {lab_pin.sym} 750 -420 0 1 {name=p63 sig_type=std_logic lab=VGND}
C {lab_pin.sym} 750 -290 0 1 {name=p64 sig_type=std_logic lab=VGND}
C {lab_pin.sym} 750 -160 0 1 {name=p65 sig_type=std_logic lab=VGND}
C {lab_pin.sym} 750 -940 0 1 {name=p67 sig_type=std_logic lab=VDD_SW}
C {lab_pin.sym} 750 -820 0 1 {name=p68 sig_type=std_logic lab=VDD_SW}
C {lab_pin.sym} 750 -690 0 1 {name=p69 sig_type=std_logic lab=VDD_SW}
C {lab_pin.sym} 750 -920 0 1 {name=p74 sig_type=std_logic lab=VGND}
C {lab_pin.sym} 750 -800 0 1 {name=p75 sig_type=std_logic lab=VGND}
C {lab_pin.sym} 750 -670 0 1 {name=p76 sig_type=std_logic lab=VGND}
C {ipin.sym} 690 -980 0 0 {name=p66 sig_type=std_logic lab=nt0}
C {ipin.sym} 690 -860 0 0 {name=p73 sig_type=std_logic lab=nt1}
C {ipin.sym} 690 -730 0 0 {name=p77 sig_type=std_logic lab=nt2}
C {ipin.sym} 690 -610 0 0 {name=p78 sig_type=std_logic lab=nt3}
C {ipin.sym} 690 -480 0 0 {name=p79 sig_type=std_logic lab=nt4}
C {ipin.sym} 690 -350 0 0 {name=p80 sig_type=std_logic lab=nt5}
C {ipin.sym} 690 -220 0 0 {name=p81 sig_type=std_logic lab=nt6}
C {lab_pin.sym} 460 -740 0 1 {lab=B[4:0]}
C {bus_tap.sym} 460 -740 3 1 {name=l18 lab=[0]}
C {bus_tap.sym} 460 -620 3 1 {name=l19 lab=[1]}
C {bus_tap.sym} 460 -490 3 1 {name=l20 lab=[2]}
C {bus_tap.sym} 460 -360 3 1 {name=l21 lab=[3]}
C {bus_tap.sym} 460 -230 3 1 {name=l22 lab=[4]}
C {bus_tap.sym} 980 -990 3 1 {name=l34 lab=[0]}
C {bus_tap.sym} 980 -870 3 1 {name=l35 lab=[1]}
C {bus_tap.sym} 980 -740 3 1 {name=l36 lab=[2]}
C {bus_tap.sym} 980 -620 3 1 {name=l37 lab=[3]}
C {bus_tap.sym} 980 -490 3 1 {name=l38 lab=[4]}
C {bus_tap.sym} 980 -360 3 1 {name=l39 lab=[5]}
C {bus_tap.sym} 980 -230 3 1 {name=l40 lab=[6]}
C {lab_pin.sym} 980 -1020 0 1 {name=p32 lab=T_5_3[6:0]}
C {lab_pin.sym} 1290 -380 0 0 {lab=B[4:0]}
C {lab_pin.sym} 1290 -360 0 0 {name=p1 lab=T_5_3[6:0]}
C {opin.sym} 1590 -380 0 0 {name=p2 lab=DAC_OUT}
C {iopin.sym} 1480 -330 0 1 {name=p3 lab=VGND}
