-- sch_path: /home/j542yu/Documents/ece298a-msk-modem/xschem/tb_op_amp_dc_inverting.sch
entity tb_op_amp_dc_inverting is
end tb_op_amp_dc_inverting ;

architecture arch_tb_op_amp_dc_inverting of tb_op_amp_dc_inverting is

component op_amp 
port (
  OUT : out std_logic ;
  VPLUS : in std_logic ;
  VMINUS : in std_logic ;
  VDD : inout std_logic ;
  VSS : inout std_logic
);
end component ;


signal VDD : std_logic ;
signal VIN : std_logic ;
signal VSS : std_logic ;
signal net1 : std_logic ;
signal net2 : std_logic ;
signal net3 : std_logic ;
signal VOUT : std_logic ;
signal GND : std_logic ;
signal VREF : std_logic ;
begin
x1 : op_amp
port map (
   OUT => net1 ,
   VPLUS => VREF ,
   VMINUS => net2 ,
   VDD => VDD ,
   VSS => GND
);

C1 : parax_cap
generic map (
   gnd => 0 ,
   value => 5.0e-12 ,
   m => 1
)
port map (
   p => VOUT
);

R1 : res
generic map (
   value => 500 ,
   footprint => 1206 ,
   device => resistor ,
   m => 1
)
port map (
   P => VOUT ,
   M => net1
);

R2 : ppolyf_u_1k
generic map (
   W => 2.0e-6 ,
   L => 13.4E-6 ,
   model => ppolyf_u_1k ,
   spiceprefix => X ,
   m => 1
)
port map (
   M => net1 ,
   P => net2 ,
   B => GND
);

R3 : ppolyf_u_1k
generic map (
   W => 2.0e-6 ,
   L => 10.0e-6 ,
   model => ppolyf_u_1k ,
   spiceprefix => X ,
   m => 1
)
port map (
   M => net2 ,
   P => net3 ,
   B => GND
);

ROUT_DAC : res
generic map (
   value => 5100 ,
   footprint => 1206 ,
   device => resistor ,
   m => 1
)
port map (
   P => net3 ,
   M => VIN
);

C2 : cap_mim_2f0fF
generic map (
   W => 27.4E-6 ,
   L => 27.4E-6 ,
   model => cap_mim_2f0fF ,
   spiceprefix => X ,
   m => 1
)
port map (
   G => net2 ,
   B => net1
);

VIN : vsource
generic map (
   value => 1.65 ,
   savecurrent => false
)
port map (
   p => VIN ,
   m => GND
);

VDD : vsource
generic map (
   value => 3.3 ,
   savecurrent => false
)
port map (
   p => VDD ,
   m => GND
);

R4 : ppolyf_u_1k
generic map (
   W => 2.0e-6 ,
   L => 20.0e-6 ,
   model => ppolyf_u_1k ,
   spiceprefix => X ,
   m => 1
)
port map (
   M => VDD ,
   P => VREF ,
   B => VSS
);

R5 : ppolyf_u_1k
generic map (
   W => 2.0e-6 ,
   L => 20.0e-6 ,
   model => ppolyf_u_1k ,
   spiceprefix => X ,
   m => 1
)
port map (
   M => VREF ,
   P => VSS ,
   B => VSS
);

.option wnflag=1

.control
  op
  print v(vout) v(x1.tail) v(x1.n1) v(x1.n2) v(x1.vb)
  show m : id vgs vds vth vdsat gm gds
.endc


.include $::180MCU_MODELS/design.ngspice
.lib $::180MCU_MODELS/sm141064.ngspice typical
.lib $::180MCU_MODELS/sm141064.ngspice cap_mim
.lib $::180MCU_MODELS/sm141064.ngspice res_typical
.lib $::180MCU_MODELS/sm141064.ngspice moscap_typical
.lib $::180MCU_MODELS/sm141064.ngspice mimcap_typical
* .lib $::180MCU_MODELS/sm141064.ngspice res_statistical

.option wnflag=1

.control
  dc VIN 0 3.3 0.001
  let deriv_vout = deriv(v(vout))
  write tb_op_amp_dc_inverting.raw v(vin) v(vout) deriv_vout
.endc

end arch_tb_op_amp_dc_inverting ;


-- expanding   symbol:  op_amp.sym # of pins=5
-- sym_path: /home/j542yu/Documents/ece298a-msk-modem/xschem/op_amp.sym
-- sch_path: /home/j542yu/Documents/ece298a-msk-modem/xschem/op_amp.sch
entity op_amp is
port (
  OUT : out std_logic ;
  VPLUS : in std_logic ;
  VMINUS : in std_logic ;
  VDD : inout std_logic ;
  VSS : inout std_logic
);
end op_amp ;

architecture arch_op_amp of op_amp is


signal n1 : std_logic ;
signal n2 : std_logic ;
signal vb : std_logic ;
signal tail : std_logic ;
signal net1 : std_logic ;
begin
XM1 : pfet_03v3
generic map (
   L => 7.0e-07 ,
   W => 0.000256 ,
   nf => 16 ,
   m => 1 ,
   ad => 'int((nf+1)/2) * W/nf * 0.18u' ,
   pd => '2*int((nf+1)/2) * (W/nf + 0.18u)' ,
   as => 'int((nf+2)/2) * W/nf * 0.18u' ,
   ps => '2*int((nf+2)/2) * (W/nf + 0.18u)' ,
   nrd => '0.18u / W' ,
   nrs => '0.18u / W' ,
   sa => 0 ,
   sb => 0 ,
   sd => 0 ,
   model => pfet_03v3 ,
   spiceprefix => X
)
port map (
   D => n2 ,
   G => VMINUS ,
   S => tail ,
   B => tail
);

XM2 : pfet_03v3
generic map (
   L => 7.0e-07 ,
   W => 0.000256 ,
   nf => 16 ,
   m => 1 ,
   ad => 'int((nf+1)/2) * W/nf * 0.18u' ,
   pd => '2*int((nf+1)/2) * (W/nf + 0.18u)' ,
   as => 'int((nf+2)/2) * W/nf * 0.18u' ,
   ps => '2*int((nf+2)/2) * (W/nf + 0.18u)' ,
   nrd => '0.18u / W' ,
   nrs => '0.18u / W' ,
   sa => 0 ,
   sb => 0 ,
   sd => 0 ,
   model => pfet_03v3 ,
   spiceprefix => X
)
port map (
   D => n1 ,
   G => VPLUS ,
   S => tail ,
   B => tail
);

XM3 : nfet_03v3
generic map (
   L => 7.0e-07 ,
   W => 3.2e-05 ,
   nf => 2 ,
   m => 1 ,
   ad => 'int((nf+1)/2) * W/nf * 0.18u' ,
   pd => '2*int((nf+1)/2) * (W/nf + 0.18u)' ,
   as => 'int((nf+2)/2) * W/nf * 0.18u' ,
   ps => '2*int((nf+2)/2) * (W/nf + 0.18u)' ,
   nrd => '0.18u / W' ,
   nrs => '0.18u / W' ,
   sa => 0 ,
   sb => 0 ,
   sd => 0 ,
   model => nfet_03v3 ,
   spiceprefix => X
)
port map (
   D => n2 ,
   G => n2 ,
   S => VSS ,
   B => VSS
);

XM4 : nfet_03v3
generic map (
   L => 7.0e-07 ,
   W => 3.2e-05 ,
   nf => 2 ,
   m => 1 ,
   ad => 'int((nf+1)/2) * W/nf * 0.18u' ,
   pd => '2*int((nf+1)/2) * (W/nf + 0.18u)' ,
   as => 'int((nf+2)/2) * W/nf * 0.18u' ,
   ps => '2*int((nf+2)/2) * (W/nf + 0.18u)' ,
   nrd => '0.18u / W' ,
   nrs => '0.18u / W' ,
   sa => 0 ,
   sb => 0 ,
   sd => 0 ,
   model => nfet_03v3 ,
   spiceprefix => X
)
port map (
   D => n1 ,
   G => n2 ,
   S => VSS ,
   B => VSS
);

XM5 : pfet_03v3
generic map (
   L => 7.0e-07 ,
   W => 0.000288 ,
   nf => 16 ,
   m => 1 ,
   ad => 'int((nf+1)/2) * W/nf * 0.18u' ,
   pd => '2*int((nf+1)/2) * (W/nf + 0.18u)' ,
   as => 'int((nf+2)/2) * W/nf * 0.18u' ,
   ps => '2*int((nf+2)/2) * (W/nf + 0.18u)' ,
   nrd => '0.18u / W' ,
   nrs => '0.18u / W' ,
   sa => 0 ,
   sb => 0 ,
   sd => 0 ,
   model => pfet_03v3 ,
   spiceprefix => X
)
port map (
   D => tail ,
   G => vb ,
   S => VDD ,
   B => VDD
);

XM6 : nfet_03v3
generic map (
   L => 7.0e-07 ,
   W => 0.00032 ,
   nf => 20 ,
   m => 1 ,
   ad => 'int((nf+1)/2) * W/nf * 0.18u' ,
   pd => '2*int((nf+1)/2) * (W/nf + 0.18u)' ,
   as => 'int((nf+2)/2) * W/nf * 0.18u' ,
   ps => '2*int((nf+2)/2) * (W/nf + 0.18u)' ,
   nrd => '0.18u / W' ,
   nrs => '0.18u / W' ,
   sa => 0 ,
   sb => 0 ,
   sd => 0 ,
   model => nfet_03v3 ,
   spiceprefix => X
)
port map (
   D => OUT ,
   G => n1 ,
   S => VSS ,
   B => VSS
);

C1 : cap_mim_2f0fF
generic map (
   W => 27.4E-6 ,
   L => 27.4E-6 ,
   model => cap_mim_2f0fF ,
   spiceprefix => X ,
   m => 1
)
port map (
   G => OUT ,
   B => net1
);

XM7 : pfet_03v3
generic map (
   L => 7.0e-07 ,
   W => 0.00144 ,
   nf => 80 ,
   m => 1 ,
   ad => 'int((nf+1)/2) * W/nf * 0.18u' ,
   pd => '2*int((nf+1)/2) * (W/nf + 0.18u)' ,
   as => 'int((nf+2)/2) * W/nf * 0.18u' ,
   ps => '2*int((nf+2)/2) * (W/nf + 0.18u)' ,
   nrd => '0.18u / W' ,
   nrs => '0.18u / W' ,
   sa => 0 ,
   sb => 0 ,
   sd => 0 ,
   model => pfet_03v3 ,
   spiceprefix => X
)
port map (
   D => OUT ,
   G => vb ,
   S => VDD ,
   B => VDD
);

XM8 : pfet_03v3
generic map (
   L => 7.0e-07 ,
   W => 7.2e-05 ,
   nf => 4 ,
   m => 1 ,
   ad => 'int((nf+1)/2) * W/nf * 0.18u' ,
   pd => '2*int((nf+1)/2) * (W/nf + 0.18u)' ,
   as => 'int((nf+2)/2) * W/nf * 0.18u' ,
   ps => '2*int((nf+2)/2) * (W/nf + 0.18u)' ,
   nrd => '0.18u / W' ,
   nrs => '0.18u / W' ,
   sa => 0 ,
   sb => 0 ,
   sd => 0 ,
   model => pfet_03v3 ,
   spiceprefix => X
)
port map (
   D => vb ,
   G => vb ,
   S => VDD ,
   B => VDD
);

R2 : ppolyf_u_1k
generic map (
   W => 2.0e-6 ,
   L => 88.0e-6 ,
   model => ppolyf_u_1k ,
   spiceprefix => X ,
   m => 1
)
port map (
   M => VSS ,
   P => vb ,
   B => VSS
);

R1 : ppolyf_u
generic map (
   W => 2.0e-6 ,
   L => 2.0e-6 ,
   model => ppolyf_u ,
   spiceprefix => X ,
   m => 1
)
port map (
   M => net1 ,
   P => n1 ,
   B => VSS
);

end arch_op_amp ;

