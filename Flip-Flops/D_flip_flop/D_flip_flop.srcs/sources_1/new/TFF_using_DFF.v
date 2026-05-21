`timescale 1ns / 1ps

module TFF_using_DFF(output q, output qbar, input t, input clk, input clr, input load, input d_load);
    wire d, q_internal;
    assign d = t ^ q_internal;
    myDff dff1(.q(q_internal),.qbar(qbar),.d(d),.clk(clk),.rst(clr), .load(load), .d_load(d_load));
    assign q = q_internal;
endmodule
