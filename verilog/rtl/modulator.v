
`default_nettype none

module tt_um_modulator (
  input wire clk,
  input wire rst_n,
  input wire enable,
  input wire data_in,
  input wire analog_test, // enable for ramp output

  output wire [4:0] B,
  output wire [6:0] T,
  output wire output_valid
);

/*
  For how this is mapped to an integer code, see:
  python_experiments/ModulationParams.py
  
  Essentially this code was run in python_experiments/main.py:
    params = ModulationParams(
      n=8, // output width
      k=8, // LUT input (address) width
      j=8, // k + j is accumulator width
      m=8, // # samples / symbol

      # For f_if/f_s = 0.1
      f_s=50_000_000,
      f_if=5_000_000,
  )

    if_increment_rad = (
        2 * math.pi * params.f_if / params.f_s
    )

    print(f"For f_if/f_s == 0.1, IF_OFFSET == {hex(rad_to_address(if_increment_rad, params))}")
*/
parameter IF_OFFSET = 16'h199A;

// Registers and Wires

reg [15:0] phase;
wire [7:0] cos_out;
reg [7:0] ramp;

cos_lut lut (.angle_in(phase[15:8]), .cos(cos_out));

// Two stage FF synchronizer to protect against metastability
reg in_meta, in_sync;
reg enable_meta, enable_sync;
reg analog_meta, analog_sync;

assign output_valid = enable_sync;

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    in_meta <= 1'b0;
    in_sync <= 1'b0;

    enable_meta <= 1'b0;
    enable_sync <= 1'b0;

    analog_meta <= 1'b0;
    analog_sync <= 1'b0;
  end else begin
    in_meta <= data_in;
    in_sync <= in_meta;

    enable_meta <= enable;
    enable_sync <= enable_meta;

    analog_meta <= analog_test;
    analog_sync <= analog_meta;
  end
end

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

wire [7:0] out;
assign out = (cos_out & {8{!analog_sync}}) | (ramp & {8{analog_sync}});

/* Since the digital logic will directly drive the DAC,
   adding an output register so that the outputs change
   at same time instead of having combinational logic between
   last flop and DAC input due to thermometer decoder
*/

reg [6:0] T_r;
reg [4:0] B_r;

always @(posedge clk or negedge rst_n) begin
  if (!rst_n) begin
    T_r <= 7'b0;
    B_r <= 5'b0;
  end else begin
    T_r <= {
      (out[7:5] >= 3'd7),
      (out[7:5] >= 3'd6),
      (out[7:5] >= 3'd5),
      (out[7:5] >= 3'd4),
      (out[7:5] >= 3'd3),
      (out[7:5] >= 3'd2),
      (out[7:5] >= 3'd1)
    };

    B_r <= out[4:0];
  end
end

assign T = T_r;
assign B = B_r;

/* Total 4 clock cycles of latency:
   * First 2 from the 2 flop synchronizer
   * 1 cycle of latency to wait for phase to update in phase accumulator
   * 1 cycle of latency to wait for T_r, B_r to update to reflect changed phase
   * This affects the ramp as well
*/

endmodule
