module rest_preset_JK(
    output reg q,
    output qbar,
    input j, k, clk, prst, clr
);
    assign qbar = ~q;
    
    initial q = 0;        // ← ADD this line

    always @(negedge clk or posedge clr or posedge prst) begin
        if (clr)        q <= 0;
        else if (prst)  q <= 1;
        else begin
            case ({j, k})
                2'b00: q <= q;
                2'b01: q <= 0;
                2'b10: q <= 1;
                2'b11: q <= ~q;
            endcase
        end
    end
endmodule