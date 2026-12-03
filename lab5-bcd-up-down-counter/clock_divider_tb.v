`timescale 1ns/1ps
module clock_divider_tb;

    reg         clk;
    reg         rst_n;
    wire [31:0] cnt;

    clock_divider dut (
        .clk   (clk),
        .rst_n (rst_n),
        .cnt   (cnt)
    );

    // 100 MHz clock -> 10 ns period
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("clock_divider_tb.vcd");
        $dumpvars(0, clock_divider_tb);

        rst_n = 0;
        #20;
        if (cnt !== 32'd0)
            $display("FAIL: counter did not reset to 0 (cnt=%0d)", cnt);
        else
            $display("PASS: counter resets to 0");

        rst_n = 1;
        #100; // 10 clock edges

        if (cnt == 32'd0)
            $display("FAIL: counter did not increment after reset release");
        else
            $display("PASS: counter incrementing, cnt=%0d after 10 cycles", cnt);

        $finish;
    end

endmodule
