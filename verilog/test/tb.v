`default_nettype none
`timescale 1ns / 1ps

/* This testbench just instantiates the module and makes some convenient wires
   that can be driven / tested by the cocotb test.py.
*/
module tb ();

  // Dump the signals to a VCD file. You can view it with gtkwave or surfer.
  initial begin
    $dumpfile("tb.vcd");
    $dumpvars(0, tb);
    #1;
  end

  // Wire up the inputs and outputs:
  reg clk;
  reg rst_n;
  reg enable;
  reg data_in;
  reg [4:0] B;
  reg [6:0] T;
  reg analog_test;
  reg output_valid;
  reg [1:0] if_select;

  `ifdef DEBUG
  reg [1:0] if_sel;
  `endif

  `ifdef GL_TEST
    wire VPWR = 1'b1;
    wire VGND = 1'b0;
  `endif

  // Replace tt_um_example with your module name:
  tt_um_modulator user_project (

      // Include power ports for the Gate Level test:
    `ifdef GL_TEST
          .VPWR(VPWR),
          .VGND(VGND),
    `endif

    .clk(clk),
    .rst_n(rst_n),
    .enable(enable),
    .data_in(data_in),
    .analog_test(analog_test),
    .if_select(if_select),

    .B(B),
    .T(T),

    .output_valid(output_valid)

    `ifdef DEBUG
    ,
    .if_sel(if_sel)
    `endif
  );

endmodule
