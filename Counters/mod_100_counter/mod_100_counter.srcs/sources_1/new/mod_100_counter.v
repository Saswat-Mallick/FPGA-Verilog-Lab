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

module rest_preset_JK(output reg q, output qbar, input j, k, clk, prst, clr);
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

`timescale 1ns / 1ps
module mod_100_counter( output [6:0]seg, output [3:0]an, input clk, input reset);

    wire clk1Hz;
    clock_divider cd(.clk(clk),.clkout(clk1Hz));

    wire [3:0]qu;
    wire [3:0]qt;
    wire carry;

    mod10_counter u(.clk(clk1Hz), .reset(reset), .q(qu), .cout(carry));
    
    mod10_counter t(.clk(~carry), .reset(reset),.q(qt));
    wire [7:0] bcd_in;
    assign bcd_in = {qt, qu};

    wire dp_unused;
    // Display both digits
    hex_display b1(.clk(clk), .reset(reset), .x(bcd_in), .seg(seg), .an(an), .dp(dp_unused));

endmodule

`timescale 1ns / 1ps

module tb_mod_100_counter;

    reg  clk;
    reg  reset;
    wire [6:0] seg;
    wire [3:0] an;

    mod_100_counter uut (
        .seg(seg),
        .an(an),
        .clk(clk),
        .reset(reset)
    );

    localparam CLK_PERIOD = 10;
    initial clk = 0;
    always #(CLK_PERIOD/2) clk = ~clk;

    integer i;
    integer errors = 0;

    initial begin
        $dumpfile("tb_mod_100_counter.vcd");
        $dumpvars(0, tb_mod_100_counter);
    end

    initial begin
        $display("============================================");
        $display("  mod_100_counter Testbench Starting");
        $display("============================================");

        reset = 0;
        @(posedge clk); #1;

        for (i = 1; i <= 100; i = i + 1) begin : count_loop

            force uut.clk1Hz = 1; #5;
            force uut.clk1Hz = 0; #5;
            release uut.clk1Hz;
            #2;

            // Units check
            if (uut.qu !== i % 10) begin
                $display("  FAIL @ count %0d: units=%0d expected=%0d",
                          i, uut.qu, i % 10);
                errors = errors + 1;
            end

            // Tens check
            begin : tens_check
                integer expected_tens;
                if (uut.qu == 4'd9)
                    expected_tens = (i / 10) + 1;
                else
                    expected_tens = i / 10;

                if (expected_tens == 10)
                    expected_tens = 0;

                if (uut.qt !== expected_tens) begin
                    $display("  FAIL @ count %0d: tens=%0d expected=%0d",
                              i, uut.qt, expected_tens);
                    errors = errors + 1;
                end
            end

        end

        $display("\n============================================");
        if (errors == 0)
            $display("  ALL TESTS PASSED");
        else
            $display("  %0d TEST(S) FAILED", errors);
        $display("============================================\n");

        $finish;
    end

    initial begin
        #5_000_000;
        $display("TIMEOUT");
        $finish;
    end

endmodule

