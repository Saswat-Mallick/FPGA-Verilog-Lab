module bin_to_bcd(
    input [3:0] bin,
    output [7:0] bcd
);

reg [3:0] tens;
reg [3:0] ones;

always @(*) begin
    if (bin < 10) begin
        tens = 4'd0;
        ones = bin;
    end 
    else begin
        tens = 4'd1;
        ones = bin - 4'd10;
    end
end

assign bcd = {tens, ones};

endmodule