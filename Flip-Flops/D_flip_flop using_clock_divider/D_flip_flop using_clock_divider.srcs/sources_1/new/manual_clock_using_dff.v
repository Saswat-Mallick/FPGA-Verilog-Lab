`timescale 1ns / 1ps

module manual_clock_using_dff(output reg q, output reg qbar, input d, input clk, input rst);
always @(posedge clk) //responds to the positive edge of clock
begin
    if (rst == 0)
        begin
            q <= 0;
            qbar <= 1;
        end 
    else
        begin
            q <= d;
            qbar <= ~d;
        end
end
endmodule
