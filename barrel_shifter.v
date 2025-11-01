`timescale 1ns / 1ps
// ================================================
// Configurable Barrel Shifter (no # syntax required)
// Supports logical, arithmetic, and rotate modes.
// Direction: 0 = left, 1 = right
// Mode: 00 = logical, 01 = arithmetic (right), 10 = rotate
// ================================================

module barrel_shifter(
    input  wire        clk,        // Used only if PIPELINE enabled
    input  wire        rst_n,      // Active low reset
    input  wire        en,         // Enable signal
    input  wire [31:0] data_in,    // Input data
    input  wire [4:0]  shift_amt,  // Shift amount (0-31)
    input  wire        dir,        // Direction: 0 = left, 1 = right
    input  wire [1:0]  mode,       // 00=logical, 01=arith, 10=rotate
    output wire [31:0] data_out    // Shifted result
);

    // --- Parameters (can be changed here) ---
    parameter integer DATA_WIDTH = 32;
    parameter integer PIPELINE   = 1;  // 0 = combinational, 1 = registered output

    // --- Stage signals ---
    wire [DATA_WIDTH-1:0] stage_out [0:5];
    assign stage_out[0] = data_in;

    genvar i;
    generate
        for (i = 0; i < 5; i = i + 1) begin : stage
            localparam integer SHIFT = (1 << i);
            wire [DATA_WIDTH-1:0] shifted;
            wire sel = shift_amt[i];

            // Left operations
            wire [DATA_WIDTH-1:0] left_logical = stage_out[i] << SHIFT;
            wire [DATA_WIDTH-1:0] left_rotate  = (stage_out[i] << SHIFT) | (stage_out[i] >> (DATA_WIDTH - SHIFT));

            // Right operations
            wire [DATA_WIDTH-1:0] right_logical = stage_out[i] >> SHIFT;
            wire [DATA_WIDTH-1:0] right_rotate  = (stage_out[i] >> SHIFT) | (stage_out[i] << (DATA_WIDTH - SHIFT));
            wire [DATA_WIDTH-1:0] right_arith   = (stage_out[i] >> SHIFT) | ({DATA_WIDTH{stage_out[i][DATA_WIDTH-1]}} << (DATA_WIDTH - SHIFT));

            // Select based on mode and direction
            assign shifted = (dir == 1'b0) ? // left
                                ((mode == 2'b10) ? left_rotate : left_logical)
                             : // right
                                ((mode == 2'b01) ? right_arith :
                                    ((mode == 2'b10) ? right_rotate : right_logical));

            assign stage_out[i+1] = sel ? shifted : stage_out[i];
        end
    endgenerate

    wire [DATA_WIDTH-1:0] comb_out = stage_out[5];

    generate
        if (PIPELINE == 1) begin
            reg [DATA_WIDTH-1:0] out_r;
            always @(posedge clk or negedge rst_n) begin
                if (!rst_n)
                    out_r <= 0;
                else if (en)
                    out_r <= comb_out;
            end
            assign data_out = out_r;
        end else begin
            assign data_out = comb_out;
        end
    endgenerate

endmodule
