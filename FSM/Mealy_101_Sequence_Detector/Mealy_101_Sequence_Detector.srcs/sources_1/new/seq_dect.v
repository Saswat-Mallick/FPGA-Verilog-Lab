`timescale 1ns / 1ps
module seq_det ( input clk, rst, din, output reg dout );
parameter S0 = 2'b00, S1 = 2'b01, S2 = 2'b10;
reg [1:0] state, next_state;
always @(posedge clk or posedge rst) begin
    if (rst)
        state <= S0;
    else
        state <= next_state;
end
always @(*) begin
    next_state = state;
    dout = 0;

    case (state)
        S0: next_state = (din) ? S1 : S0;
        S1: next_state = (din) ? S1 : S2;
        S2: begin
            if (din) begin
                dout = 1;      // output 1 when sequence detected
                next_state = S1; // overlapping allowed
            end
            else
                next_state = S0;
        end
    endcase
end
endmodule

`timescale 1ns / 1ps

//module seq_det_tb;

    // ─── DUT Ports ────────────────────────────────────────────────────────────
    reg  clk;
    reg  rst;
    reg  din;
    wire dout;

    // ─── DUT Instantiation ────────────────────────────────────────────────────
    seq_det uut (
        .clk  (clk),
        .rst  (rst),
        .din  (din),
        .dout (dout)
    );

    // ─── Clock: 10 ns period ──────────────────────────────────────────────────
    initial clk = 0;
    always  #5 clk = ~clk;

    // ─── GTKWave VCD Dump ─────────────────────────────────────────────────────
    initial begin
        $dumpfile("seq_det_tb.vcd");
        $dumpvars(0, seq_det_tb);
    end

    // ─── Task: apply one bit on din, then check dout ──────────────────────────
    task apply_bit;
        input       bit_in;
        input       expected_dout;
        input [7:0] test_num;
        begin
            din = bit_in;
            @(posedge clk); #1;   // let FSM settle after clock edge
            if (dout !== expected_dout)
                $display("FAIL  Test#%0d | din=%b | dout=%b (expected %b) | state=%b",
                         test_num, bit_in, dout, expected_dout, uut.state);
            else
                $display("PASS  Test#%0d | din=%b | dout=%b | state=%b",
                         test_num, bit_in, dout, uut.state);
        end
    endtask

    // ─── Task: feed a bit-vector MSB-first ───────────────────────────────────
    task feed_sequence;
        input [15:0] seq;
        input [4:0]  len;          // number of valid bits
        integer i;
        begin
            for (i = len-1; i >= 0; i = i - 1) begin
                din = seq[i];
                @(posedge clk); #1;
                $display("  bit[%0d]=%b | dout=%b | state=%b",
                         i, seq[i], dout, uut.state);
            end
        end
    endtask

    // ─── Main Stimulus ────────────────────────────────────────────────────────
    initial begin
        // ── Initialise ────────────────────────────────────────────────────────
        rst = 1; din = 0;
        repeat(3) @(posedge clk);
        #1 rst = 0;

        // ══════════════════════════════════════════════════════════════════════
        // TEST 1: Exact sequence  1 → 0 → 1   (expect dout=1 on last bit)
        // ══════════════════════════════════════════════════════════════════════
        $display("\n─── TEST 1: Exact sequence 1-0-1 (should detect) ───");
        apply_bit(1, 0, 1);   // S0 →(1)→ S1,  dout=0
        apply_bit(0, 0, 2);   // S1 →(0)→ S2,  dout=0
        apply_bit(1, 1, 3);   // S2 →(1)→ S0,  dout=1  ← DETECTION

        $finish;
    end

endmodule