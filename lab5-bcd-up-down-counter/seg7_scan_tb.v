`timescale 1ns/1ps
module seg7_scan_tb;

    reg        clk;
    reg        rst_n;
    reg  [3:0] digit0, digit1;
    wire [1:0] an;
    wire [6:0] seg;

    seg7_scan dut (
        .clk    (clk),
        .rst_n  (rst_n),
        .digit0 (digit0),
        .digit1 (digit1),
        .an     (an),
        .seg    (seg)
    );

    initial clk = 0;
    always #5 clk = ~clk; // 100 MHz

    initial begin
        $dumpfile("seg7_scan_tb.vcd");
        $dumpvars(0, seg7_scan_tb);

        rst_n  = 0;
        digit0 = 4'd3;   // units
        digit1 = 4'd7;   // tens
        #20;
        rst_n = 1;

        // Wait for the scan bit to flip at least once (bit 15 of a
        // 16-bit counter flips every 2^15 clk cycles = 327,680 ns)
        #400000;

        $display("Final sample: an=%b seg=%b (digit0=%0d digit1=%0d)",
                  an, seg, digit0, digit1);
        $display("Check waveform to confirm AN alternates and SEG matches each digit's pattern.");

        $finish;
    end

endmodule
