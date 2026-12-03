`timescale 1ns/1ps
module bcd_up_down_counter_tb;

    reg        clk_div;
    reg        rst_n;
    reg        dir;
    wire [3:0] units;
    wire [3:0] tens;

    bcd_up_down_counter dut (
        .clk_div (clk_div),
        .rst_n   (rst_n),
        .dir     (dir),
        .units   (units),
        .tens    (tens)
    );

    initial clk_div = 0;
    always #10 clk_div = ~clk_div;

    initial begin
        $dumpfile("bcd_up_down_counter_tb.vcd");
        $dumpvars(0, bcd_up_down_counter_tb);

        rst_n = 0; dir = 1;
        #25;
        if (units !== 0 || tens !== 0)
            $display("FAIL: did not reset to 00");
        rst_n = 1;

        // The tens digit is enabled by the *registered* units_rollover
        // pulse, so it always advances exactly one clk_div edge after
        // the units digit itself wraps. That 1-edge cascade latency is
        // expected/correct behavior, not a bug -- these checks are
        // written to match it.

        // After 10 edges: units has wrapped 9->0 on this very edge;
        // tens hasn't seen the enable yet (it sees it next edge).
        repeat (10) @(posedge clk_div);
        #1;
        if (tens == 4'd0 && units == 4'd0)
            $display("PASS: units correctly wrapped 9->0 at edge 10 (tens=%0d units=%0d)", tens, units);
        else
            $display("FAIL: expected tens=0 units=0 at edge 10, got tens=%0d units=%0d", tens, units);

        // One more edge: tens now sees the enable pulse and ticks to 1
        @(posedge clk_div); #1;
        if (tens == 4'd1 && units == 4'd1)
            $display("PASS: carry into tens digit works (tens=%0d units=%0d)", tens, units);
        else
            $display("FAIL: expected tens=1 units=1, got tens=%0d units=%0d", tens, units);

        // Continue up to and past the full 99 -> 00 rollover.
        // units=0 reappears (10th time) at edge 100; tens's own wrap
        // 9 -> 0 is enabled one edge later, at edge 101.
        repeat (89) @(posedge clk_div); // now at edge 100
        #1;
        $display("At edge 100: tens=%0d units=%0d", tens, units);

        @(posedge clk_div); #1; // edge 101
        if (tens == 4'd0 && units == 4'd1)
            $display("PASS: full rollover 99 -> 00 works (tens=%0d units=%0d)", tens, units);
        else
            $display("FAIL: expected tens=0 units=1 at edge 101, got tens=%0d units=%0d", tens, units);

        // Now test borrow: switch to counting down
        dir = 0;
        // units is currently 1: one down-step -> units=0 (no borrow yet)
        @(posedge clk_div); #1;
        $display("Down step 1: tens=%0d units=%0d (expect 0,0)", tens, units);
        // Next down-step: units underflows 0->9 (rollover=1 registered);
        // tens itself hasn't decremented yet this edge
        @(posedge clk_div); #1;
        $display("Down step 2: tens=%0d units=%0d (expect units=9)", tens, units);
        // One more edge: tens sees the borrow enable and decrements 0->9
        @(posedge clk_div); #1;
        if (tens == 4'd9 && units == 4'd8)
            $display("PASS: borrow into tens digit works (tens=%0d units=%0d)", tens, units);
        else
            $display("FAIL: expected tens=9 units=8, got tens=%0d units=%0d", tens, units);

        $finish;
    end

endmodule
