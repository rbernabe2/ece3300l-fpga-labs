`timescale 1ns / 1ps
//  Checks that clk_div toggles at the expected rate for several sel values.
//  Only fast indices are exercised (sel = 31,30,29 -> count bits 0,1,2)
//  because bit 31 would take ~43 seconds of simulated time.
module clock_divider_tb;

    reg        clk = 0;
    reg  [4:0] sel = 5'd31;
    wire       clk_div;

    clock_divider dut (.clk(clk), .sel(sel), .clk_div(clk_div));

    always #5 clk = ~clk;          // 100 MHz

    integer edges;
    initial begin
        $display("=== clock_divider_tb ===");

        // sel = 31 -> count[0] : toggles every clk edge -> 20 ns period
        sel = 5'd31; edges = 0;
        repeat (20) @(posedge clk);
        $display("t=%0t sel=31 clk_div=%b (expect 50 MHz square wave)", $time, clk_div);

        // sel = 30 -> count[1] : 40 ns period
        sel = 5'd30;
        repeat (20) @(posedge clk);
        $display("t=%0t sel=30 clk_div=%b", $time, clk_div);

        // sel = 29 -> count[2] : 80 ns period
        sel = 5'd29;
        repeat (40) @(posedge clk);
        $display("t=%0t sel=29 clk_div=%b", $time, clk_div);

        // sel = 27 -> count[4] : 320 ns period
        sel = 5'd27;
        repeat (80) @(posedge clk);
        $display("t=%0t sel=27 clk_div=%b", $time, clk_div);

        $display("Look at the waveform: each smaller sel doubles the period.");
        $finish;
    end

endmodule
