`timescale 1ns / 1ps

module JK_flipflop(output q, output qbar, input j,input k,input clk, input rst);
wire d,a,b;
    assign a = j & ~q;
    assign b = ~k & q;
    assign d=a|b;
    manual_clock_using_dff dff1(.q(q),.qbar(qbar),.d(d),.clk(clk),.rst(rst));
endmodule
