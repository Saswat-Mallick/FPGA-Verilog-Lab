`timescale 1ns / 1ps
module rippleCounter( input clk, input reset, output [3:0] count);
wire clk1Hz;
wire [3:0] qbar;
wire a;
wire b;
assign a=count[3]&count[2]&count[1];
assign b=count[3]|count[2]|count[1];
clock_divider cD(.clk(clk),.clkout(clk1Hz));
rest_preset_JK jk0(.j(1),.k(1),.clr(reset|a),.prst(0),.clk(clk1Hz),.q(count[0]),.qbar(qbar[0]));
rest_preset_JK jk1(.j(1),.k(1),.clr(reset|a),.prst(~b),.clk(qbar[0]),.q(count[1]),.qbar(qbar[1]));
rest_preset_JK jk2(.j(1),.k(1),.clr(reset|a),.prst(0),.clk(count[1]),.q(count[2]),.qbar(qbar[2]));
rest_preset_JK jk3(.j(1),.k(1),.clr(reset|a),.prst(0),.clk(count[2]),.q(count[3]),.qbar(qbar[3]));
endmodule
