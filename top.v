`timescale 1ns / 1ps
// ================================================
// Top-level wrapper for FPGA implementation
// ================================================

module top(
    input  wire clk100,         // 100 MHz board clock
    input  wire resetn,         // Active-low reset (e.g., button)
    input  wire dir,            // 0=left, 1=right
    input  wire [1:0] mode,     // 00=logical, 01=arith, 10=rotate
    input  wire [4:0] shift_amt,// shift amount
    input  wire [15:0] sw,      // 16-bit input switches
    output wire [15:0] led      // 16-bit output LEDs
);

    wire [31:0] data_in  = {16'b0, sw};
    wire [31:0] data_out;
    wire en = 1'b1;

    barrel_shifter u_bs(
        .clk(clk100),
        .rst_n(resetn),
        .en(en),
        .data_in(data_in),
        .shift_amt(shift_amt),
        .dir(dir),
        .mode(mode),
        .data_out(data_out)
    );

    assign led = data_out[15:0]; // display lower 16 bits

endmodule
