v {xschem version=3.4.4 file_version=1.2
}
G {}
K {}
V {}
S {}
E {}
T {Tying VREF to ua[1] in layout so that
can provide extra decoupling cap if
VREF (voltage divided from VAPWR) is too noisy

And also can override voltage divider
since power supply would have lower impedance
than the voltage divider (50 kOhm)} 430 -1350 0 0 0.3 0.3 {}
C {title.sym} 180 -50 0 0 {name=l1 author="Judy Yu, Gracia Xia"}
C {tt_um_modulator.sym} 280 -410 0 0 {name=x1}
C {analog_top_parax.sym} 700 -410 0 0 {name=x2}
C {lab_pin.sym} 440 -560 0 1 {name=p1 sig_type=std_logic lab=b0}
C {lab_pin.sym} 440 -530 0 1 {name=p2 sig_type=std_logic lab=b1}
C {lab_pin.sym} 440 -500 0 1 {name=p3 sig_type=std_logic lab=b2}
C {lab_pin.sym} 440 -470 0 1 {name=p4 sig_type=std_logic lab=b3}
C {lab_pin.sym} 440 -440 0 1 {name=p5 sig_type=std_logic lab=b4}
C {lab_pin.sym} 440 -410 0 1 {name=p6 sig_type=std_logic lab=t0}
C {lab_pin.sym} 440 -380 0 1 {name=p7 sig_type=std_logic lab=t1}
C {lab_pin.sym} 440 -350 0 1 {name=p8 sig_type=std_logic lab=t2}
C {lab_pin.sym} 440 -320 0 1 {name=p9 sig_type=std_logic lab=t3}
C {lab_pin.sym} 440 -290 0 1 {name=p10 sig_type=std_logic lab=t4}
C {lab_pin.sym} 440 -260 0 1 {name=p11 sig_type=std_logic lab=t5}
C {lab_pin.sym} 440 -230 0 1 {name=p12 sig_type=std_logic lab=t6}
C {lab_pin.sym} 530 -560 0 0 {name=p13 sig_type=std_logic lab=b0}
C {lab_pin.sym} 530 -530 0 0 {name=p14 sig_type=std_logic lab=b1}
C {lab_pin.sym} 530 -500 0 0 {name=p15 sig_type=std_logic lab=b2}
C {lab_pin.sym} 530 -470 0 0 {name=p16 sig_type=std_logic lab=b3}
C {lab_pin.sym} 530 -440 0 0 {name=p17 sig_type=std_logic lab=b4}
C {lab_pin.sym} 530 -410 0 0 {name=p18 sig_type=std_logic lab=t0}
C {lab_pin.sym} 530 -380 0 0 {name=p19 sig_type=std_logic lab=t1}
C {lab_pin.sym} 530 -350 0 0 {name=p20 sig_type=std_logic lab=t2}
C {lab_pin.sym} 530 -320 0 0 {name=p21 sig_type=std_logic lab=t3}
C {lab_pin.sym} 530 -290 0 0 {name=p22 sig_type=std_logic lab=t4}
C {lab_pin.sym} 530 -260 0 0 {name=p23 sig_type=std_logic lab=t5}
C {lab_pin.sym} 530 -230 0 0 {name=p24 sig_type=std_logic lab=t6}
C {opin.sym} 860 -560 0 0 {name=p25 sig_type=std_logic lab=ua[0]}
C {lab_pin.sym} 790 -190 0 1 {name=p26 sig_type=std_logic lab=VAPWR}
C {iopin.sym} 340 -190 0 1 {name=p27 sig_type=std_logic lab=VAPWR}
C {iopin.sym} 370 -190 0 0 {name=p28 sig_type=std_logic lab=VGND}
C {lab_pin.sym} 760 -190 0 0 {name=p29 sig_type=std_logic lab=VGND}
C {ipin.sym} 110 -560 0 0 {name=p30 sig_type=std_logic lab=ui_in[0]}
C {ipin.sym} 110 -270 0 0 {name=p31 sig_type=std_logic lab=ui_in[1]}
C {ipin.sym} 110 -250 0 0 {name=p32 sig_type=std_logic lab=clk}
C {ipin.sym} 110 -230 0 0 {name=p33 sig_type=std_logic lab=rst_n}
C {ipin.sym} 110 -520 0 0 {name=p34 sig_type=std_logic lab=ui_in[2]}
