`timescale 1ns / 1ps

module clock_divider(output reg clkout, input clk);
    reg [31:0] count = 0;
    initial clkout = 0;
    always@(negedge clk)
    begin
        count <= count + 1;
        if(count == 50000000)
        begin
            clkout <= ~clkout;
            count <= 0;
        end
    end
endmodule
