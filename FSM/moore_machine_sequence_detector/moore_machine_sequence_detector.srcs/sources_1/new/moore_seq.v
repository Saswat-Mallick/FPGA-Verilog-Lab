`timescale 1ns / 1ps

module moore_seq( output reg out, input clk, input a, input b);

    parameter S0=2'd0,S1=2'd1,S2=2'd2;
    reg [1:0] next_state,state;

    always @(*)
    begin
        case(state)
            S0:
                if( a==1 && b==0) next_state = S1;
                else next_state = S0;
            S1:
                if ( a==1 && b==0) next_state = S1;
                else if (a==0 && b==1) next_state = S2;
                else next_state = S0;    
            S2:
                if( a==1 && b==0) next_state = S1;
                else next_state = S0;

            default :  next_state = S0;         
        endcase
    end
    always @(posedge clk)
    begin
        state <= next_state;
        
        case(next_state)
            S2: out=1;
            default: out=0;
        endcase
    end
endmodule

`timescale 1ns / 1ps

module tb_moore_seq;

    // -------------------------------------------------------------------------
    // DUT signals
    // -------------------------------------------------------------------------
    reg  clk, a, b;
    wire out;

    // -------------------------------------------------------------------------
    // Instantiate DUT
    // -------------------------------------------------------------------------
    moore_seq uut (.out(out),.clk(clk),.a(a),.b(b));

    // -------------------------------------------------------------------------
    // Clock: 10 ns period
    // -------------------------------------------------------------------------
    initial clk = 0;
    always #5 clk = ~clk;

    // -------------------------------------------------------------------------
    // Helpers
    // -------------------------------------------------------------------------
    integer pass_count = 0;
    integer fail_count = 0;

    // Apply inputs, tick clock, check output
    task tick;
        input in_a, in_b;
        input expected_out;
        input [63:0] test_num;
        input [191:0] desc;
        begin
            a = in_a; b = in_b;
            @(posedge clk); #1;
            if (out === expected_out) begin
                $display("PASS [T%0d] %-38s | a=%b b=%b -> out=%b",
                         test_num, desc, in_a, in_b, out);
                pass_count = pass_count + 1;
            end else begin
                $display("FAIL [T%0d] %-38s | a=%b b=%b -> expected out=%b  got out=%b",
                         test_num, desc, in_a, in_b, expected_out, out);
                fail_count = fail_count + 1;
            end
        end
    endtask

    // Hard reset: drive both inputs low for 2 cycles so FSM settles in S0
    task reset_fsm;
        begin
            a = 0; b = 0;
            @(posedge clk); #1;
            @(posedge clk); #1;
        end
    endtask

    initial begin
        $dumpfile("tb_moore_seq.vcd");
        $dumpvars(0, tb_moore_seq);

        a = 0; b = 0;

        // -------------------------------------------------------------------
        // Test 1 – Happy path: S0 -> S1 -> S2 (out=1)
        // -------------------------------------------------------------------
        $display("\n--- Test 1: Happy path S0->S1->S2 ---");
        reset_fsm;
        tick(1, 0, 0, 3, "S0->S1: a=1,b=0 (out=0)              ");
        tick(0, 1, 1, 3, "S1->S2: a=0,b=1 (out=1) [DETECT]     ");

        // -------------------------------------------------------------------
        // Test 2 – Extended sequence: multiple back-to-back detections
        // -------------------------------------------------------------------
        $display("\n--- Test 2: Back-to-back detections ---");
        reset_fsm;
        // sequence: (1,0) (0,1) (1,0) (0,1) (1,0) (1,0) (0,1)
        tick(1, 0, 0, 8, "S0->S1                               ");
        tick(0, 1, 1, 8, "S1->S2  detect #1 (out=1)            ");
        tick(1, 0, 0, 8, "S2->S1                               ");
        tick(0, 1, 1, 8, "S1->S2  detect #2 (out=1)            ");
        tick(1, 0, 0, 8, "S2->S1                               ");
        tick(1, 0, 0, 8, "S1->S1  self-loop                    ");
        tick(0, 1, 1, 8, "S1->S2  detect #3 (out=1)            ");

        // -------------------------------------------------------------------
        // Summary
        // -------------------------------------------------------------------
        $display("\n========================================");
        $display("  Results: %0d PASSED,  %0d FAILED", pass_count, fail_count);
        $display("========================================\n");

        #20 $finish;
    end

endmodule