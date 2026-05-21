`timescale 1ns / 1ps
module serial_2comp( output reg led, input in, input clk, input rst);

    parameter A = 1'd0, B = 1'd1;
    reg state, next_state;

    always @(posedge clk or posedge rst) 
    begin
        if(rst) state <= A;
        else state <= next_state;
    end

    always @(*) 
    begin

        next_state = state;
        led = 1'b0;

        case(state)
            A:  if(in == 1) 
                    begin
                        next_state = B;
                        led = 1'b1;
                    end
                else
                    begin
                        next_state = A;
                        led = 1'b0;
                    end
            B:  if(in == 0) 
                    begin
                        next_state = B;
                        led = 1'b1;
                    end
                else
                    begin
                        next_state = B;
                        led = 1'b0;
                    end
            default:    next_state = A;
        endcase
    end
endmodule

`timescale 1ns / 1ps

module serial_2comp_tb;

    // ----------------------------------------------------------
    // DUT ports
    // ----------------------------------------------------------
    reg  clk, rst, in;
    wire led;

    serial_2comp uut (.led(led),.in (in),.clk(clk),.rst(rst));

    // ----------------------------------------------------------
    // 10 ns clock
    // ----------------------------------------------------------
    initial clk = 0;
    always  #5 clk = ~clk;

    // ----------------------------------------------------------
    // Helper: drive one bit, check led one cycle later
    // ----------------------------------------------------------
    task apply_and_check;
        input      in_bit;
        input      exp_led;
        input [80*8-1:0] msg;
        begin
            in = in_bit;
            @(posedge clk); #1;
            if (led !== exp_led)
                $display("FAIL  %-40s  in=%b  led=%b  exp=%b  t=%0t",
                          msg, in_bit, led, exp_led, $time);
            else
                $display("PASS  %-40s  in=%b  led=%b", msg, in_bit, led);
        end
    endtask

    // ----------------------------------------------------------
    // Helper: synchronous reset
    // ----------------------------------------------------------
    task do_reset;
        begin
            rst = 1; in = 0;
            @(posedge clk); #1;
            rst = 0;
        end
    endtask

    // ----------------------------------------------------------
    // Stimulus
    // ----------------------------------------------------------
    initial begin
        $dumpfile("serial_2comp_tb.vcd");
        $dumpvars(0, serial_2comp_tb);

        // ======================================================
        // TC1  Reset - FSM must land in state A, led = 0
        // ======================================================
        $display("\n=== TC1: power-on reset ===");
        rst = 1; in = 0;
        repeat(2) @(posedge clk); #1;
        if (led !== 1'b0)
            $display("FAIL  reset hold: led=%b (exp 0)", led);
        else
            $display("PASS  reset hold: led=0");
        rst = 0;

        // ======================================================
        // TC2  All-zero stream  0000  ->  0000
        //      Never hits a '1', stays in A, copies zeros
        // ======================================================
        $display("\n=== TC2: 0000 -> 0000 (no 1 ever) ===");
        apply_and_check(0, 0, "A: in=0 -> led=0");
        apply_and_check(0, 0, "A: in=0 -> led=0");
        apply_and_check(0, 0, "A: in=0 -> led=0");
        apply_and_check(0, 0, "A: in=0 -> led=0");

        // ======================================================
        // TC3  +6 = 0110  LSB-first input : 0, 1, 1, 0
        //      -6 = 1010  LSB-first output: 0, 1, 0, 1
        //            copy  copy(1st1)  inv   inv
        // ======================================================
        $display("\n=== TC3: +6 (0110) -> -6 (1010), LSB first ===");
        do_reset;
        apply_and_check(0, 0, "A:    in=0, copy   -> 0");
        apply_and_check(1, 1, "A->B: in=1, copy   -> 1");
        apply_and_check(1, 0, "B:    in=1, invert -> 0");
        apply_and_check(0, 1, "B:    in=0, invert -> 1");

        // ======================================================
        // TC4  +5 = 0101 LSB-first : 1, 0, 1, 0
        //      -5 = 1011 LSB-first : 1, 1, 0, 1
        // ======================================================
        $display("\n=== TC4: +5 (0101) -> -5 (1011), LSB first ===");
        do_reset;
        apply_and_check(1, 1, "A->B: in=1, copy   -> 1");
        apply_and_check(0, 1, "B:    in=0, invert -> 1");
        apply_and_check(1, 0, "B:    in=1, invert -> 0");
        apply_and_check(0, 1, "B:    in=0, invert -> 1");

        // ======================================================
        // TC5  +1 = 0001 LSB-first : 1, 0, 0, 0
        //      -1 = 1111 LSB-first : 1, 1, 1, 1
        // ======================================================
        $display("\n=== TC5: +1 (0001) -> -1 (1111), LSB first ===");
        do_reset;
        apply_and_check(1, 1, "A->B: in=1, copy   -> 1");
        apply_and_check(0, 1, "B:    in=0, invert -> 1");
        apply_and_check(0, 1, "B:    in=0, invert -> 1");
        apply_and_check(0, 1, "B:    in=0, invert -> 1");

        // ======================================================
        // TC6  -1 = 1111 LSB-first : 1, 1, 1, 1
        //      +1 = 0001 LSB-first : 1, 0, 0, 0
        // ======================================================
        $display("\n=== TC6: -1 (1111) -> +1 (0001), LSB first ===");
        do_reset;
        apply_and_check(1, 1, "A->B: in=1, copy   -> 1");
        apply_and_check(1, 0, "B:    in=1, invert -> 0");
        apply_and_check(1, 0, "B:    in=1, invert -> 0");
        apply_and_check(1, 0, "B:    in=1, invert -> 0");

        // ======================================================
        // TC7  Leading zeros: +4 = 0100 LSB-first : 0, 0, 1, 0
        //                     -4 = 1100 LSB-first : 0, 0, 1, 1
        // ======================================================
        $display("\n=== TC7: +4 (0100) -> -4 (1100), LSB first ===");
        do_reset;
        apply_and_check(0, 0, "A:    in=0, copy   -> 0");
        apply_and_check(0, 0, "A:    in=0, copy   -> 0");
        apply_and_check(1, 1, "A->B: in=1, copy   -> 1");
        apply_and_check(0, 1, "B:    in=0, invert -> 1");

        // ======================================================
        // TC8  8-bit: +10 = 0000_1010 LSB-first: 0,1,0,1,0,0,0,0
        //             -10 = 1111_0110 LSB-first: 0,1,1,0,1,1,1,1
        // ======================================================
        $display("\n=== TC8: 8-bit +10 -> -10 ===");
        do_reset;
        apply_and_check(0, 0, "TC8 bit0: copy   0->0");
        apply_and_check(1, 1, "TC8 bit1: copy   1->1 (first 1)");
        apply_and_check(0, 1, "TC8 bit2: invert 0->1");
        apply_and_check(1, 0, "TC8 bit3: invert 1->0");
        apply_and_check(0, 1, "TC8 bit4: invert 0->1");
        apply_and_check(0, 1, "TC8 bit5: invert 0->1");
        apply_and_check(0, 1, "TC8 bit6: invert 0->1");
        apply_and_check(0, 1, "TC8 bit7: invert 0->1");

        // ======================================================
        // TC9  Mid-stream reset: enter B, assert rst, verify
        //      FSM returns to A and copies correctly again
        // ======================================================
        $display("\n=== TC9: mid-stream reset ===");
        do_reset;
        apply_and_check(1, 1, "pre-rst: A->B");
        apply_and_check(0, 1, "pre-rst: B invert 0->1");
        rst = 1; in = 0;
        @(posedge clk); #1;
        rst = 0;
        if (led !== 1'b0)
            $display("FAIL  mid-rst: led=%b (exp 0)", led);
        else
            $display("PASS  mid-rst: back in A, led=0");
        apply_and_check(0, 0, "post-rst A:    copy   0->0");
        apply_and_check(1, 1, "post-rst A->B: copy   1->1");
        apply_and_check(1, 0, "post-rst B:    invert 1->0");

        // ======================================================
        // TC10 -128 in 8-bit (1000_0000) LSB-first: 0,0,0,0,0,0,0,1
        //      2's comp of -128 is -128 (self-complementing)
        //      Output LSB-first:                    0,0,0,0,0,0,0,1
        // ======================================================
        $display("\n=== TC10: -128 (10000000) is self-complementing ===");
        do_reset;
        apply_and_check(0, 0, "TC10 bit0: copy 0");
        apply_and_check(0, 0, "TC10 bit1: copy 0");
        apply_and_check(0, 0, "TC10 bit2: copy 0");
        apply_and_check(0, 0, "TC10 bit3: copy 0");
        apply_and_check(0, 0, "TC10 bit4: copy 0");
        apply_and_check(0, 0, "TC10 bit5: copy 0");
        apply_and_check(0, 0, "TC10 bit6: copy 0");
        apply_and_check(1, 1, "TC10 bit7: copy 1 (first and only 1)");

        $display("\n=== Simulation complete ===");
        #20; $finish;
    end

endmodule