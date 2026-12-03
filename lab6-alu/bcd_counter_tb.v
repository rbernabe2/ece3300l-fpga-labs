`timescale 1ns / 1ps
//  Verifies reset, up-count wrap 9->0, and down-count wrap 0->9.
module bcd_counter_tb;

    reg        clk_div = 0;
    reg        reset_n = 0;
    reg        dir     = 1;
    wire [3:0] bcd;
    integer    errors = 0;
    integer    i;

    bcd_counter dut (.clk_div(clk_div), .reset_n(reset_n), .dir(dir), .bcd(bcd));

    always #10 clk_div = ~clk_div;   // 20 ns period

    task check(input [3:0] expected);
        begin
            if (bcd !== expected) begin
                $display("ERROR t=%0t: bcd=%0d expected=%0d", $time, bcd, expected);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        $display("=== bcd_counter_tb ===");

        // --- reset ---------------------------------------------------------
        reset_n = 0; dir = 1;
        #25 check(4'd0);
        reset_n = 1;

        // --- count up 0..9 then wrap to 0 ----------------------------------
        for (i = 1; i <= 10; i = i + 1) begin
            @(posedge clk_div); #1;
            check(i % 10);
            $display("UP   t=%0t bcd=%0d", $time, bcd);
        end

        // --- count down: from 0 the next value must be 9 -------------------
        dir = 0;
        for (i = 1; i <= 11; i = i + 1) begin
            @(posedge clk_div); #1;
            check((10 - (i % 10)) % 10);
            $display("DOWN t=%0t bcd=%0d", $time, bcd);
        end

        // --- async reset in the middle of counting -------------------------
        reset_n = 0; #3; check(4'd0);
        $display("async reset OK, bcd=%0d", bcd);
        reset_n = 1;

        #50;
        if (errors == 0) $display("bcd_counter: ALL CHECKS PASSED");
        else             $display("bcd_counter: %0d ERROR(S)", errors);
        $finish;
    end

endmodule
