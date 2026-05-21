`timescale 1ns / 1ps

module beh_des_jk(output reg q, input clk, input rst, input J, input K);
always @(posedge clk)
begin
    if (rst == 0)
        q <= 0;
    else
    begin
        case ({J, K})
            2'b00: q <= q;      // No change
            2'b01: q <= 0;      // Reset
            2'b10: q <= 1;      // Set
            2'b11: q <= ~q;     // Toggle
        endcase
    end
end
endmodule
