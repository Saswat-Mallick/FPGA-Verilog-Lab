`timescale 1ns / 1ps

module bishift_reg( output [3:0] led, input S0, input S1, input [3:0] load, input clk, input rst );
    reg [3:0]data;
    assign led = data;

    always @(posedge clk)
    begin
        if (rst) 
            data = 4'b0;
        else if(S1 && S0)
            data <= load;
        else if(S1 && ~S0)
            data <= data << 1;
        else if(~S1 && S0)
            data <= data >> 1;
        else
            data <= data;
    end
endmodule

`timescale 1ns / 1ps

module tb_bishift_reg;

    // -------------------------------------------------------------------------
    // DUT signals
    // -------------------------------------------------------------------------
    reg clk;
    reg rst;
    reg S0, S1;
    reg  [3:0] load;
    wire [3:0] led;

    // -------------------------------------------------------------------------
    // Instantiate DUT
    // -------------------------------------------------------------------------
    bishift_reg uut (.led(led),.S0(S0),.S1(S1),.load(load),.clk(clk),.rst(rst));

    // -------------------------------------------------------------------------
    // Clock: 10 ns period
    // -------------------------------------------------------------------------
    initial clk = 0;
    always #5 clk = ~clk;

    // -------------------------------------------------------------------------
    // Task: apply_reset
    // -------------------------------------------------------------------------
    task apply_reset;
        begin
            rst = 1; S0 = 0; S1 = 0; load = 4'b0;
            @(posedge clk); #1;
            @(posedge clk); #1;
            rst = 0;
        end
    endtask

    // -------------------------------------------------------------------------
    // Task: tick  —  pulse one clock edge and check led
    // -------------------------------------------------------------------------
    task tick;
        input [3:0] expected;
        input [63:0] test_num;
        input [127:0] desc;
        begin
            @(posedge clk); #1;
            if (led === expected)
                $display("PASS [T%0d] %-30s | led = 4'b%b", test_num, desc, led);
            else
                $display("FAIL [T%0d] %-30s | expected 4'b%b  got 4'b%b",
                         test_num, desc, expected, led);
        end
    endtask

    // -------------------------------------------------------------------------
    // Stimulus
    // -------------------------------------------------------------------------
    initial begin
        $dumpfile("tb_bishift_reg.vcd");
        $dumpvars(0, tb_bishift_reg);

        // -------------------------------------------------------------------
        // Test 1 – Shift Left (S1=1, S0=0): data << 1 (LSB filled with 0)
        // -------------------------------------------------------------------
        $display("\n--- Test 1: Shift Left (S1=1, S0=0) ---");
        apply_reset;
        // load 4'b0001 then shift left repeatedly
        S1 = 1; S0 = 1; load = 4'b0001;
        @(posedge clk); #1;

        S1 = 1; S0 = 0;
        tick(4'b0010, 4, "SL: 0001 -> 0010    ");
        tick(4'b0100, 4, "SL: 0010 -> 0100    ");
        tick(4'b1000, 4, "SL: 0100 -> 1000    ");
        tick(4'b0000, 4, "SL: 1000 -> 0000    ");  // MSB shifted out

        // load 4'b1010 and shift left
        S1 = 1; S0 = 1; load = 4'b1010;
        @(posedge clk); #1;
        S1 = 1; S0 = 0;
        tick(4'b0100, 4, "SL: 1010 -> 0100    ");

        // -------------------------------------------------------------------
        // Test 2 – Shift Right (S1=0, S0=1): data >> 1 (MSB filled with 0)
        // -------------------------------------------------------------------
        $display("\n--- Test 2: Shift Right (S1=0, S0=1) ---");
        apply_reset;
        // load 4'b1000 then shift right repeatedly
        S1 = 1; S0 = 1; load = 4'b1000;
        @(posedge clk); #1;

        S1 = 0; S0 = 1;
        tick(4'b0100, 5, "SR: 1000 -> 0100    ");
        tick(4'b0010, 5, "SR: 0100 -> 0010    ");
        tick(4'b0001, 5, "SR: 0010 -> 0001    ");
        tick(4'b0000, 5, "SR: 0001 -> 0000    ");  // LSB shifted out

        // load 4'b1010 and shift right
        S1 = 1; S0 = 1; load = 4'b1010;
        @(posedge clk); #1;
        S1 = 0; S0 = 1;
        tick(4'b0101, 5, "SR: 1010 -> 0101    ");

        // -------------------------------------------------------------------
        // Test 3 – Alternating shift left / shift right
        // -------------------------------------------------------------------
        $display("\n--- Test 3: Alternating Left / Right ---");
        apply_reset;
        S1 = 1; S0 = 1; load = 4'b0110;
        @(posedge clk); #1;

        S1 = 1; S0 = 0; tick(4'b1100, 6, "SL: 0110 -> 1100    ");
        S1 = 0; S0 = 1; tick(4'b0110, 6, "SR: 1100 -> 0110    ");
        S1 = 1; S0 = 0; tick(4'b1100, 6, "SL: 0110 -> 1100    ");
        S1 = 0; S0 = 1; tick(4'b0110, 6, "SR: 1100 -> 0110    ");

        $display("\n--- Simulation complete ---\n");
        #20 $finish;
    end

endmodule