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
