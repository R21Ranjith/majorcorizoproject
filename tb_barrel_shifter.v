`timescale 1ns / 1ps

module tb_barrel_shifter;
    reg clk = 0;
    always #5 clk = ~clk;

    reg rst_n = 0;
    reg en = 1;
    reg [31:0] data_in;
    reg [4:0] shift_amt;
    reg dir;
    reg [1:0] mode;
    wire [31:0] data_out;

    barrel_shifter dut(
        .clk(clk),
        .rst_n(rst_n),
        .en(en),
        .data_in(data_in),
        .shift_amt(shift_amt),
        .dir(dir),
        .mode(mode),
        .data_out(data_out)
    );

    initial begin
        $dumpfile("barrel_shifter.vcd");
        $dumpvars(0, tb_barrel_shifter);

        #10 rst_n = 1;

        data_in = 32'hA5A5_5A5A;
        shift_amt = 5'd3;
        dir = 0; mode = 2'b00; #20; // Left logical
        dir = 1; mode = 2'b00; #20; // Right logical
        dir = 1; mode = 2'b01; #20; // Right arithmetic
        dir = 0; mode = 2'b10; #20; // Left rotate
        dir = 1; mode = 2'b10; #20; // Right rotate

        $display("Simulation complete.");
        #50 $finish;
    end
endmodule
