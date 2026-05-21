`timescale 1ns / 1ps

module T_flipflop(output q, output qbar, input t, input clk, input rst);
wire d;
    assign d = t ^ q;
    manual_clock_using_dff dff1(.q(q),.qbar(qbar),.d(d),.clk(clk),.rst(rst));
endmodule
