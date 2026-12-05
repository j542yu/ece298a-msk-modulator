/*
 * Copyright (c) 2024 Judy Yu, Gracia Xia
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

// Just a stub to keep TT tools happy but ports match
// those of actual subcells that were then connected
// in layout in ../mag/top.mag
module tt_um_ece298a_msk_modulator (
    input wire        VGND,
    input wire        VDPWR,
    input wire        VAPWR,
    
    input  wire [7:0] ui_in,    // Dedicated inputs
    output wire [7:0] uo_out,   // Dedicated outputs
    input  wire [7:0] uio_in,   // IOs: Input path
    output wire [7:0] uio_out,  // IOs: Output path
    output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)

    inout  wire [7:0] ua,       // analog pins

    input  wire       ena,      // always 1 when the design is powered, so you can ignore it
    input  wire       clk,      // clock
    input  wire       rst_n     // reset_n - low to reset
);

  // Match how it's tied in GDS
  // Doesn't really matter since the IO ports are not used
  assign uio_oe[0] = VGND;
  assign uio_oe[1] = VGND;
  assign uio_oe[2] = VGND;
  assign uio_oe[3] = VGND;
  assign uio_oe[4] = VGND;
  assign uio_oe[5] = VGND;
  assign uio_oe[6] = VGND;
  assign uio_oe[7] = VGND;

  wire [4:0] B;
  wire [6:0] T;
  wire dac_out;

  // --- digital --- //
  tt_um_modulator modulator_inst(
    .clk(clk),
    .rst_n(rst_n),
    .enable(ui_in[1]),
    .data_in(ui_in[0]),

    .B(B),
    .T(T),
    
    // set for ramp output to test DAC
    .analog_test(ui_in[2]),

    .output_valid(uo_out[0]),

    .VPWR(VDPWR),
    .VGND(VGND)
  );
  
  // --- analog --- //
  
  // R-2R and thermometer segmented DAC
  // with analog switches (CMOS inverters)
  dac_5_3_switch dac_inst(
    // buffer is op-amp in inverting config
    // so digital still outputs active high 
    // since output will get negated again later
    .nb0(B[0]),
    .nb1(B[1]),
    .nb2(B[2]),
    .nb3(B[3]),
    .nb4(B[4]),
    .nt0(T[0]),
    .nt1(T[1]),
    .nt2(T[2]),
    .nt3(T[3]),
    .nt4(T[4]),
    .nt5(T[5]),
    .nt6(T[6]),
    
    .VDD_SW(VAPWR),
    .VGND(VGND),
    
    .DAC_OUT(dac_out)
  );

  buffer buffer_inst(
    .VDD(VAPWR),
    .VSS(VGND),
    .VIN(dac_out),
    .VOUT(ua[0]),
    
    // cut in feedback loop to measure
    // loop delay in NGspice but connected
    // with VOUT in layout
    .LOOP_1(ua[0])
  );

  // Tie unused outputs to VGND
  assign uio_out[0] = VGND;
  assign uio_out[1] = VGND;
  assign uio_out[2] = VGND;
  assign uio_out[3] = VGND;
  assign uio_out[4] = VGND;
  assign uio_out[5] = VGND;
  assign uio_out[6] = VGND;
  assign uio_out[7] = VGND;
  
  assign uo_out[1] = VGND;
  assign uo_out[2] = VGND;
  assign uo_out[3] = VGND;
  assign uo_out[4] = VGND;
  assign uo_out[5] = VGND;
  assign uo_out[6] = VGND;
  assign uo_out[7] = VGND;
    
  // List all unused inputs to prevent warnings
  wire _unused = &{ena, ui_in[7:3], uio_in[7:0], 1'b0};
                   

endmodule
