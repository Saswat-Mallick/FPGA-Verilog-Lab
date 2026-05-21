module bin_to_bcd(input [3:0] bin,output bcd);

reg [3:0] tens;
reg[3:0] ones;
always @(*) begin
    if (bin < 10) 
    begin
        tens = 0;
        ones = bin;
    end 
    else begin
        tens = 1;
        ones = bin - 10;
    end
end
assign bcd = tens+ones;

endmodule