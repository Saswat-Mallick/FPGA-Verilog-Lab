`timescale 1ns / 1ps
module up_down_counter( input clk, input up_down, input reset, output [3:0] q);
wire clk1Hz;
wire [3:0] count;
wire[3:0]a;
wire[3:0]b;
wire[3:0]c;
assign a[0]=(q[0]&up_down)|(~q[0]&~up_down);
assign a[1]=(q[1]&up_down)|(~q[1]&~up_down);
assign a[2]=(q[2]&up_down)|(~q[2]&~up_down);
assign a[3]=(q[3]&up_down)|(~q[3]&~up_down);
clock_divider cD(.clk(clk),.clkout(clk1Hz));
rest_preset_JK jk0(.j(1),.k(1),.clr(reset),.prst(0),.clk(clk1Hz),.q(q[0]),.qbar(count[0]));
rest_preset_JK jk1(.j(1),.k(1),.clr(reset),.prst(0),.clk(a[0]),.q(q[1]),.qbar(count[1]));
rest_preset_JK jk2(.j(1),.k(1),.clr(reset),.prst(0),.clk(a[1]),.q(q[2]),.qbar(count[2]));
rest_preset_JK jk3(.j(1),.k(1),.clr(reset),.prst(0),.clk(a[2]),.q(q[3]),.qbar(count[3]));
endmodule
