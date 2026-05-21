`timescale 1ns / 1ps
module seq_dect_1010 ( input clk, rst, din, output reg dout, output [3:0] led);
    parameter S0 = 2'b00, S1 = 2'b01, S2 = 2'b10, S3 = 2'b11;
    reg [1:0] state, next_state;
    reg [1:0] digit_sel;
    reg [3:0] shift_display;
    assign led = shift_display;
    always @(posedge clk or posedge rst) 
    begin
        if (rst) 
        begin
            state <= S0;
            shift_display <= 4'b0000;
            digit_sel <= 2'b00;
        end
        else 
        begin
            state <= next_state;
            shift_display <= {shift_display[2:0], din};
            digit_sel <= digit_sel + 1;
        end
    end
    always @(*) 
    begin
        case (state)
            S0: next_state = (din) ? S1 : S0;
            S1: next_state = (din) ? S1 : S2;
            S2: next_state = (din) ? S3 : S0;
            S3: next_state = (din) ? S1 : S2;
            default : next_state = S0;
        endcase
    end
    always @(*)
    begin
        dout = (shift_display == 4'b1010) ? 1 : 0;
    end
endmodule

`timescale 1ns / 1ps

module tb_seq_dect_1010;

    reg  clk, rst, din;
    wire dout;
    wire [3:0] led;

    seq_dect_1010 uut (
        .clk(clk),
        .rst(rst),
        .din(din),
        .dout(dout),
        .led(led)
    );

    localparam CLK_PERIOD = 10;
    initial clk = 0;
    always #(CLK_PERIOD/2) clk = ~clk;

    integer errors = 0;

    // Task: send one bit and check output after clock edge
    task send_bit;
        input bit_in;
        input expected_dout;
        input [3:0] expected_led;
        begin
            din = bit_in;
            @(posedge clk); #1;
            if (dout !== expected_dout) begin
                $display("  FAIL: din=%b led=%b dout=%b expected=%b",
                          bit_in, led, dout, expected_dout);
                errors = errors + 1;
            end
            if (led !== expected_led) begin
                $display("  FAIL: led=%b expected=%b",
                          led, expected_led);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        $dumpfile("tb_seq_dect_1010.vcd");
        $dumpvars(0, tb_seq_dect_1010);
    end

    initial begin
        $display("============================================");
        $display("  seq_dect_1010 Testbench Starting");
        $display("============================================");

        // Reset
        rst = 1; din = 0;
        @(posedge clk); #1;
        rst = 0;

        rst = 1; @(posedge clk); #1; rst = 0;
        send_bit(1, 0, 4'b0001);
        send_bit(0, 0, 4'b0010);
        send_bit(1, 0, 4'b0101);
        send_bit(0, 1, 4'b1010); // 1st detect
        send_bit(1, 0, 4'b0101);
        send_bit(0, 1, 4'b1010); // 2nd detect
        if (errors == 0) $display("  PASS: overlapping sequences detected");

        // -------------------------------------------------
        // Summary
        // -------------------------------------------------
        $display("\n============================================");
        if (errors == 0)
            $display("  ALL TESTS PASSED");
        else
            $display("  %0d TEST(S) FAILED", errors);
        $display("============================================\n");

        $finish;
    end

    initial begin
        #10_000;
        $display("TIMEOUT");
        $finish;
    end

endmodule