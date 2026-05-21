`timescale 1ns / 1ps

module JK_flipflop_manual_clock(output q, output qbar, input clk, input j, input k, input rst);
wire d,a,b;
assign a = j&qbar;
assign b = ~k&q;
assign d = a|b;
manual_clock_using_dff dff1(.q(q),.qbar(qbar),.d(d),.clk(clk),.rst(rst));
endmodule
