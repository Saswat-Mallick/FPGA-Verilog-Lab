`timescale 1ns / 1ps

module mod10_counter( input clk, input reset, output [3:0] q, output reg cout);

    wire [2:0] a;
    wire b;
    // wire [7:0] in;

    // toggle chain
    assign a[0] = q[0];
    assign a[1] = a[0] & q[1];
    assign a[2] = a[1] & q[2];

    // reset at 6 + external reset
    assign b = (q[3] & q[1]) | reset;
    
    always@(*)
    begin
        if(q == 4'd9)
            cout=1;
        else
            cout=0;
    end
    // JK flip-flops
    rest_preset_JK jk1(.q(q[0]), .qbar(), .j(1'b1), .k(1'b1), .clk(clk), .prst(1'b0), .clr(b));
    rest_preset_JK jk2(.q(q[1]), .qbar(), .j(a[0]), .k(a[0]), .clk(clk), .prst(1'b0), .clr(b));
    rest_preset_JK jk3(.q(q[2]), .qbar(), .j(a[1]), .k(a[1]), .clk(clk), .prst(1'b0), .clr(b));
    rest_preset_JK jk4(.q(q[3]), .qbar(), .j(a[2]), .k(a[2]), .clk(clk), .prst(1'b0), .clr(b));

    // // binary → BCD
    // bin_to_bcd c1(.bin(q), .bcd(in));

    // // display
    // hex_display b1(.x(in), .seg(seg), .an(an));

endmodule