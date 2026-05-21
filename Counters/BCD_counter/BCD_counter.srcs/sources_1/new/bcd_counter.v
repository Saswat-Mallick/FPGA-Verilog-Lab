`timescale 1ns / 1ps
module bcd_counter( input clk, input reset,output [3:0] count);
wire clk1Hz;
wire [3:0] qbar;
wire reset_bcd;
clock_divider cD(.clk(clk),.clkout(clk1Hz));
assign reset_bcd = count[3] & count[1];
rest_preset_JK jk0(.j(1'b1),.k(1'b1),.clr(reset|reset_bcd),.prst(0),.clk(clk1Hz),.q(count[0]),.qbar(qbar[0]));
rest_preset_JK jk1(.j(1'b1),.k(1'b1),.clr(reset|reset_bcd),.prst(0),.clk(count[0]),.q(count[1]),.qbar(qbar[1]));
rest_preset_JK jk2(.j(1'b1),.k(1'b1),.clr(reset|reset_bcd),.prst(0),.clk(count[1]),.q(count[2]),.qbar(qbar[2]));
rest_preset_JK jk3(.j(1'b1),.k(1'b1),.clr(reset|reset_bcd),.prst(0),.clk(count[2]),.q(count[3]),.qbar(qbar[3]));
endmodule
