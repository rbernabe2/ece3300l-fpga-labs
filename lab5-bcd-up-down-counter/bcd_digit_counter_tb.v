`timescale 1ns/1ps
module bcd_digit_counter_tb;

    reg        clk_div;
    reg        rst_n;
    reg        dir;
    reg        en;
    wire [3:0] bcd;
    wire       rollover;

    bcd_digit_counter dut (
        .clk_div  (clk_div),
        .rst_n    (rst_n),
        .dir      (dir),
        .en       (en),
        .bcd      (bcd),
        .rollover (rollover)
    );

    initial clk_div = 0;
    always #10 clk_div = ~clk_div; // 20 ns period

    initial begin
        $dumpfile("bcd_digit_counter_tb.vcd");
        $dumpvars(0, bcd_digit_counter_tb);

        // reset
        rst_n = 0; dir = 1; en = 1;
        #25;
        if (bcd !== 4'd0) $display("FAIL: did not reset to 0");
        rst_n = 1;

        // count up through a full 0..9..0 cycle, watch for rollover.
        // Starting from 0: the 10th posedge wraps 9->0 (rollover=1),
        // so after 11 posedges bcd should be back to 1.
        repeat (11) @(posedge clk_div);
        #1;
        if (bcd === 4'd1)
            $display("PASS: bcd=%0d after 11 up-counts (correct wrap+resume)", bcd);
        else
            $display("FAIL: expected bcd=1 after 11 up-counts, got bcd=%0d", bcd);

        // switch to down counting; bcd is currently 1, so one down-step
        // brings it to 0 (no rollover yet), and the NEXT down-step from
        // 0 underflows to 9 with rollover pulsed high
        dir = 0;
        @(posedge clk_div); #1;
        $display("Down count, step 1: bcd=%0d rollover=%b (expect 0,0)", bcd, rollover);
        @(posedge clk_div); #1;
        if (bcd === 4'd9 && rollover === 1'b1)
            $display("PASS: underflow 0->9 works, bcd=%0d rollover=%b", bcd, rollover);
        else
            $display("FAIL: expected bcd=9 rollover=1, got bcd=%0d rollover=%b", bcd, rollover);

        // test enable gating: freeze the counter
        en = 0;
        begin : hold_check
            reg [3:0] held;
            held = bcd;
            repeat (3) @(posedge clk_div);
            #1;
            if (bcd !== held)
                $display("FAIL: counter changed while en=0");
            else
                $display("PASS: counter held at %0d while en=0", bcd);
        end

        $finish;
    end

endmodule
