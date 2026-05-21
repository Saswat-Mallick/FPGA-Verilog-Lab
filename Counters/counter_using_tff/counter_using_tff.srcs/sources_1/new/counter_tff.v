module counter_tff(
    input clk, input reset, input count, input load, input [3:0] num,
    output [3:0] q, output reg [6:0] seg, output reg [3:0] an
);

wire clk1Hz;
clock_divider cd(.clk(clk), .clkout(clk1Hz));

wire [2:0] a;
assign a[0] = q[0];
assign a[1] = a[0] & q[1];
assign a[2] = a[1] & q[2];

TFF_using_DFF tff1(.q(q[0]), .qbar(), .t(count ? 1'b1 : 1'b0), .clk(clk1Hz), .clr(reset), .load(load), .d_load(num[0]));
TFF_using_DFF tff2(.q(q[1]), .qbar(), .t(count ? a[0] : 1'b0), .clk(clk1Hz), .clr(reset), .load(load), .d_load(num[1]));
TFF_using_DFF tff3(.q(q[2]), .qbar(), .t(count ? a[1] : 1'b0), .clk(clk1Hz), .clr(reset), .load(load), .d_load(num[2]));
TFF_using_DFF tff4(.q(q[3]), .qbar(), .t(count ? a[2] : 1'b0), .clk(clk1Hz), .clr(reset), .load(load), .d_load(num[3]));

wire [6:0] seg_q, seg_num;
hex_display h1(.x(q),   .seg(seg_q));
hex_display h2(.x(num), .seg(seg_num));

reg [17:0] refresh_cnt = 0;
always @(posedge clk) refresh_cnt <= refresh_cnt + 1;
wire [1:0] phase = refresh_cnt[17:16];

always @(*) begin
    case(phase)
        2'b00: begin seg = seg_q;      an = 4'b1110; end
        2'b01: begin seg = 7'b1111111; an = 4'b1111; end
        2'b10: begin seg = seg_num;    an = 4'b0111; end
        2'b11: begin seg = 7'b1111111; an = 4'b1111; end
    endcase
end

endmodule

`timescale 1ns / 1ps

module counter_tff_tb;

    // ─── Inputs ───────────────────────────────────────────────────────────────
    reg clk;
    reg reset;
    reg count;
    reg load;
    reg [3:0] num;

    // ─── Outputs ──────────────────────────────────────────────────────────────
    wire [3:0] q;
    wire [6:0] seg;
    wire [3:0] an;

    // ─── DUT Instantiation ────────────────────────────────────────────────────
    counter_tff uut (
        .clk   (clk),
        .reset (reset),
        .count (count),
        .load  (load),
        .num   (num),
        .q     (q),
        .seg   (seg),
        .an    (an)
    );

    // ─── Clock Generation: 10 ns period (100 MHz) ─────────────────────────────
    initial clk = 0;
    always #5 clk = ~clk;

    // ─── VCD Dump for GTKWave ─────────────────────────────────────────────────
    initial begin
        $dumpfile("counter_tff_tb.vcd");
        $dumpvars(0, counter_tff_tb);
    end

    // ─── Stimulus ─────────────────────────────────────────────────────────────
    initial begin
        // ── 1. Initialise all inputs ──────────────────────────────────────────
        reset = 1;
        count = 0;
        load  = 0;
        num   = 4'b0000;

        // ── 2. Apply reset for several cycles ────────────────────────────────
        repeat (4) @(posedge clk);
        #1 reset = 0;

        $display("=== RESET RELEASED: q should be 0 ===");
        @(posedge clk); #1;
        $display("Time=%0t | q=%b | seg=%b | an=%b", $time, q, seg, an);

        // ── 3. Free-run counting (count = 1) ─────────────────────────────────
        // The internal clock divider produces clk1Hz from the fast clk,
        // so we drive enough fast-clock cycles to observe TFF toggling.
        $display("\n=== FREE-RUN COUNT UP ===");
        count = 1;
        load  = 0;
        // Each TFF1 toggle needs 1 clk1Hz edge.
        // clock_divider typically divides by 2^N; drive plenty of fast clocks.
        repeat (512) @(posedge clk);
        $display("Time=%0t | q=%b (%0d) | seg=%b | an=%b",
                 $time, q, q, seg, an);

        repeat (512) @(posedge clk);
        $display("Time=%0t | q=%b (%0d) | seg=%b | an=%b",
                 $time, q, q, seg, an);

        repeat (512) @(posedge clk);
        $display("Time=%0t | q=%b (%0d) | seg=%b | an=%b",
                 $time, q, q, seg, an);

        // ── 4. Pause counting (count = 0) ────────────────────────────────────
        $display("\n=== COUNTING PAUSED ===");
        count = 0;
        repeat (200) @(posedge clk);
        $display("Time=%0t | q=%b (%0d) — should be stable", $time, q, q);

        // ── 5. Parallel Load ─────────────────────────────────────────────────
        $display("\n=== PARALLEL LOAD: num = 1010 ===");
        num  = 4'b1010;
        load = 1;
        @(posedge clk); #1;
        $display("Time=%0t | q=%b (%0d) | expected=1010", $time, q, q);

        load = 0;

        // ── 6. Resume counting after load ────────────────────────────────────
        $display("\n=== RESUME COUNT AFTER LOAD ===");
        count = 1;
        repeat (1024) @(posedge clk);
        $display("Time=%0t | q=%b (%0d) | seg=%b | an=%b",
                 $time, q, q, seg, an);

        // ── 7. Load maximum value then watch roll-over ────────────────────────
        $display("\n=== LOAD 1111 THEN WATCH ROLL-OVER ===");
        count = 0;
        num   = 4'b1111;
        load  = 1;
        @(posedge clk); #1;
        load  = 0;
        count = 1;
        repeat (1024) @(posedge clk);
        $display("Time=%0t | q=%b (%0d) | seg=%b | an=%b",
                 $time, q, q, seg, an);

        // ── 8. Synchronous Reset mid-count ───────────────────────────────────
        $display("\n=== SYNC RESET DURING COUNT ===");
        reset = 1;
        @(posedge clk); #1;
        $display("Time=%0t | q=%b — should be 0000", $time, q);
        reset = 0;

        // ── 9. Load value 0 explicitly ───────────────────────────────────────
        $display("\n=== LOAD 0000 ===");
        num  = 4'b0000;
        load = 1;
        @(posedge clk); #1;
        $display("Time=%0t | q=%b (%0d)", $time, q, q);
        load = 0;

        // ── 10. Run long enough to capture clean waveforms ───────────────────
        count = 1;
        repeat (4096) @(posedge clk);
        $finish;
    end
endmodule