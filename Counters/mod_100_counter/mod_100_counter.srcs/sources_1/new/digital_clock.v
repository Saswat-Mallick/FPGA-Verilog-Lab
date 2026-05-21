module hex_display( input clk, input [7:0] x, input reset, output reg [6:0] seg, output reg [3:0] an, output dp);

    assign dp = 1'b1;

    reg [16:0] refresh_cnt;
    wire digit_sel = refresh_cnt[16];

    always @(posedge clk) 
    begin
        if(reset)
        begin
            refresh_cnt <= 0;
        end
        else begin
            refresh_cnt <= refresh_cnt + 1;
        end
    end

    reg [3:0] active_digit;

    always @(*) 
    begin
        if (digit_sel == 1'b0) begin
            // Show units on rightmost digit (an[0])
            an          <= 4'b1110;
            active_digit <= x[3:0];
        end else begin
            // Show tens on second-from-right digit (an[1])
            an          <= 4'b1101;
            active_digit <= x[7:4];
        end
    end

    always @(*) 
    begin
        case(active_digit)
            4'h0: seg = 7'b1000000;
            4'h1: seg = 7'b1111001;
            4'h2: seg = 7'b0100100;
            4'h3: seg = 7'b0110000;
            4'h4: seg = 7'b0011001;
            4'h5: seg = 7'b0010010;
            4'h6: seg = 7'b0000010;
            4'h7: seg = 7'b1111000;
            4'h8: seg = 7'b0000000;
            4'h9: seg = 7'b0010000;

            // HEX A-F
            4'hA: seg = 7'b0001000; // A
            4'hB: seg = 7'b0000011; // b
            4'hC: seg = 7'b1000110; // C
            4'hD: seg = 7'b0100001; // d
            4'hE: seg = 7'b0000110; // E
            4'hF: seg = 7'b0001110; // F

            default: seg = 7'b1111111;
        endcase
    end

endmodule