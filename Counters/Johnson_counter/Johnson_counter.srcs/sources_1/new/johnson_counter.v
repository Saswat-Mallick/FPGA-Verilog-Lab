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

`timescale 1ns / 1ps

module myDff(output reg q, output reg qbar, input d, input clk, input rst, input load, input d_load);
    initial q=0; initial qbar=1;
    always @(posedge clk or posedge rst or posedge load)
    begin
        if (rst)
            begin
                q <= 0;
                qbar <= 1;
            end
        else if (load)
            begin
                q <= d_load;
                qbar <= ~d_load;
            end
        else
            begin
                q <= d;
                qbar <= ~d;
            end
    end
endmodule

`timescale 1ns / 1ps
module johnson_counter( input clk, input reset, output [3:0]q);
    
    wire clk1Hz;
    clock_divider cd(.clk(clk),.clkout(clk1Hz));

    wire fb;

    myDff d1(.q(q[3]),.qbar(),.d(fb),.clk(clk1Hz),.rst(reset),.load(1'b0),.d_load());
    myDff d2(.q(q[2]),.qbar(),.d(q[3]),.clk(clk1Hz),.rst(reset),.load(1'b0),.d_load());
    myDff d3(.q(q[1]),.qbar(),.d(q[2]),.clk(clk1Hz),.rst(reset),.load(1'b0),.d_load());
    myDff d4(.q(q[0]),.qbar(fb),.d(q[1]),.clk(clk1Hz),.rst(reset),.load(1'b0),.d_load());  
endmodule

`timescale 1ns / 1ps

module tb_johnson_counter;

    reg  clk, reset;
    wire [3:0] q;

    johnson_counter uut (
        .clk(clk),
        .reset(reset),
        .q(q)
    );

    localparam CLK_PERIOD = 10;
    initial clk = 0;
    always #(CLK_PERIOD/2) clk = ~clk;

    integer i;
    integer errors = 0;

    // Johnson counter 4-bit sequence (8 states, repeating)
    // 0000 -> 1000 -> 1100 -> 1110 -> 1111 -> 0111 -> 0011 -> 0001 -> 0000
    reg [3:0] expected_seq [0:7];
    initial begin
        expected_seq[0] = 4'b1000;
        expected_seq[1] = 4'b1100;
        expected_seq[2] = 4'b1110;
        expected_seq[3] = 4'b1111;
        expected_seq[4] = 4'b0111;
        expected_seq[5] = 4'b0011;
        expected_seq[6] = 4'b0001;
        expected_seq[7] = 4'b0000;
    end

    initial begin
        $dumpfile("tb_johnson_counter.vcd");
        $dumpvars(0, tb_johnson_counter);
    end

    initial begin
        $display("============================================");
        $display("  johnson_counter Testbench Starting");
        reset = 0;

        for (i = 0; i < 8; i = i + 1) begin
            // Tick 1Hz clock directly
            force uut.clk1Hz = 1; #5;
            force uut.clk1Hz = 0; #5;
            release uut.clk1Hz;
            #2;

            if (q !== expected_seq[i]) begin
                $display("  FAIL @ step %0d: q=%b expected=%b",
                          i, q, expected_seq[i]);
                errors = errors + 1;
            end else
                $display("  PASS @ step %0d: q=%b", i, q);
        end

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
        #5_000_000;
        $display("TIMEOUT");
        $finish;
    end

endmodule