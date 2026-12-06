`default_nettype none
 
module tt_um_modulator (
  input wire clk,
  input wire rst_n,
  input wire enable,
  input wire data_in,
  input wire [1:0] if_select,
  input wire analog_test, // enable for ramp output

  output wire [4:0] B,
  output wire [6:0] T,

  output wire output_valid
);

wire [15:0] IF_OFFSET;
reg [15:0] phase;
wire [7:0] cos_out;
reg [7:0] ramp;

// Two stage FF synchronizer to protect against metastability
// since inputs will be driven by MCU GPIO which will not
// match clock edges exactly
reg in_meta, in_sync;
reg enable_meta, enable_sync;
reg analog_meta, analog_sync;
reg [1:0] if_meta, if_sync;
reg [1:0] if_sel; // glitch-free copy of if_sync b/c two bits (see below)

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    in_meta <= 1'b0;
    in_sync <= 1'b0;

    enable_meta <= 1'b0;
    enable_sync <= 1'b0;

    analog_meta <= 1'b0;
    analog_sync <= 1'b0;

    if_meta <= 2'b0;
    if_sync <= 2'b0;
    if_sel  <= 2'b0;
  end else begin
    in_meta <= data_in;
    in_sync <= in_meta;

    enable_meta <= enable;
    enable_sync <= enable_meta;

    analog_meta <= analog_test;
    analog_sync <= analog_meta;

    if_meta <= if_select;
    if_sync <= if_meta;

    /* 
      if_select is a 2-bit bus synchronized bit by bit, so when it changes
      the two bits can resolve one cycle apart and if_sync can hold a mixed
      (wrong) code for one cycle. Only accept if_sync once it matches if_meta,
      i.e. the bus has looked the same for two samples in a row. A mixed code
      never satisfies this, so if_sel goes straight from old to new code.
      Cost: one extra cycle on the if_select path only (3 cycles total),
      data_in path unaffected. 
    */
    if (if_meta == if_sync) if_sel <= if_sync;
  end
end

/*
  Corresponds to 0.05, 0.1, 0.15, and 0.2 so for 50 MHz,
  this is 2.5 MHz, 5 MHz, 7.5 MHz, 10 MHz

  For how this is mapped to an integer code, see:
  msk_model_py/ModulationParams.py

  Essentially this code was run in msk_model_py/main.py:
    params = ModulationParams(
      n=8, // output width
      k=8, // LUT input (address) width
      j=8, // k + j is accumulator width
      m=8, // # samples / symbol

      # For f_if/f_s = 0.1
      f_s=50_000_000,
      f_if_f_s = 0.1,
  )

    if_increment_rad = (
        2 * math.pi * params.f_if_f_s
    )

    print(f"For f_if/f_s == {params.f_if_f_s}, IF_OFFSET == {hex(rad_to_address(if_increment_rad, params))}")
*/
assign IF_OFFSET =
  (16'h0CCD & {16{(if_sel == 2'b00)}}) | (16'h199A & {16{(if_sel == 2'b01)}}) |
  (16'h2666 & {16{(if_sel == 2'b10)}}) | (16'h3333 & {16{(if_sel == 2'b11)}});

cos_lut lut (.angle_in(phase[15:8]), .cos(cos_out));

// Phase accumulator
always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    phase <= 16'h8000;
    ramp <= 8'b0;
  end else if (enable_sync && !analog_sync) begin
    // 0x800 is the integer code of pi / (2*m) where m = 8 samples / symbol
    if (in_sync) begin
      phase <= phase + IF_OFFSET + 16'h0800;
    end else begin
      phase <= phase + IF_OFFSET - 16'h0800;
    end
  end else if (analog_sync) begin
    ramp <= ramp + 8'd1;
  end
end

/* Since the digital logic will directly drive the DAC,
   adding an output register so that the outputs change
   at same time instead of having combinational logic between
   last flop and DAC input due to thermometer decoder
*/
reg [6:0] T_r;
reg [4:0] B_r;
wire [7:0] out;
assign out = (cos_out & {8{!analog_sync}}) | (ramp & {8{analog_sync}});

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    T_r <= 7'b0;
    B_r <= 5'b0;
  end else begin
    T_r <= {
      (out[7:5] >= 3'd7), (out[7:5] >= 3'd6),
      (out[7:5] >= 3'd5), (out[7:5] >= 3'd4),
      (out[7:5] >= 3'd3), (out[7:5] >= 3'd2),
      (out[7:5] >= 3'd1)
    };
    B_r <= out[4:0];
  end
end

assign T = T_r;
assign B = B_r;

assign output_valid = enable_sync;

/* Total 4 clock cycles of latency from data_in / enable / analog_test:
   * First 2 from the 2 flop synchronizer
   * 1 cycle of latency to wait for phase to update in phase accumulator
   * 1 cycle of latency to wait for T_r, B_r to update to reflect changed phase
   * This affects the ramp as well

   if_select takes 1 cycle more (3 cycles to if_sel instead of 2), because
   of the glitch filter on the 2-bit bus. It then reaches T/B 2 cycles later
   through the same phase and output registers.
   output_valid follows enable_sync, so it rises 2 cycles before the first
   T/B sample that reflects the enabled phase accumulator.
*/
 
endmodule
