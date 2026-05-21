module syn_counter(
    input clk,
    input reset,
    output [3:0]q,
    output [6:0] seg,
    output [3:0] an
);

wire clk1Hz;
clock_divider cd(.clk(clk), .clkout(clk1Hz));

wire [2:0] a;

assign a[0] = q[0];
assign a[1] = a[0] & q[1];
assign a[2] = a[1] & q[2];

wire rst = reset; 

T_flipflop t1(.q(q[0]), .qbar(), .t(1'b0), .clk(clk1Hz), .prst(1'b0), .clr(rst));
T_flipflop t2(.q(q[1]), .qbar(), .t(a[0]), .clk(clk1Hz), .prst(1'b0), .clr(rst));
T_flipflop t3(.q(q[2]), .qbar(), .t(a[1]), .clk(clk1Hz), .prst(1'b0), .clr(rst));
T_flipflop t4(.q(q[3]), .qbar(), .t(a[2]), .clk(clk1Hz), .prst(1'b0), .clr(rst));

hex_display h1(.x(q), .seg(seg), .an(an));

endmodule