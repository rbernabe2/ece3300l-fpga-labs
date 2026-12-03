`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////
// ECE3300L Lab 7 - seg7_scan8_tb.v
//
// Checks, over two full refresh cycles:
//   * the anode pattern is 1-of-8 active-low for enabled digits
//   * blanked digits (AN4-AN7) drive an = 8'hFF and seg = all ones
//   * the segment code on each slot matches the golden hex_to_7seg decode of
//     that slot's nibble
//////////////////////////////////////////////////////////////////////////////

module seg7_scan8_tb;

    localparam CLK_PERIOD = 1_000_000;   // 1 ms -> 1 kHz

    reg         clk = 1'b0;
    reg         rst = 1'b1;
    reg  [31:0] hex;
    reg  [7:0]  blank;
    reg  [7:0]  dp_in;
    wire [7:0]  an;
    wire [6:0]  seg;
    wire        dp;

    integer errors = 0;
    integer i;

    seg7_scan8 dut (
        .clk_1khz (clk), .rst (rst),
        .hex (hex), .blank (blank), .dp_in (dp_in),
        .an (an), .seg (seg), .dp (dp)
    );

    always #(CLK_PERIOD/2) clk = ~clk;

    // golden decoder
    reg  [3:0] gold_nib;
    wire [6:0] gold_seg;
    hex_to_7seg u_gold (.hex(gold_nib), .seg(gold_seg));

    // which digit is currently enabled (returns 8 if none)
    function integer active_digit;
        input [7:0] a;
        integer k;
        begin
            active_digit = 8;
            for (k = 0; k < 8; k = k + 1)
                if (a[k] == 1'b0) active_digit = k;
        end
    endfunction

    function integer ones_count;
        input [7:0] a;
        integer k;
        begin
            ones_count = 0;
            for (k = 0; k < 8; k = k + 1) ones_count = ones_count + a[k];
        end
    endfunction

    integer d;

    initial begin
        hex   = 32'h0000_A5A5;    // display "A5A5" on AN3..AN0
        blank = 8'b1111_0000;     // AN4..AN7 dark
        dp_in = 8'b0000_0000;

        #(CLK_PERIOD*2) rst = 1'b0;
        @(negedge clk);

        for (i = 0; i < 16; i = i + 1) begin
            @(negedge clk);
            d = active_digit(an);

            if (d < 8) begin
                // exactly one anode low
                if (ones_count(an) != 7) begin
                    errors = errors + 1;
                    $display("FAIL: an=%b is not 1-of-8 active low", an);
                end
                if (blank[d]) begin
                    errors = errors + 1;
                    $display("FAIL: blanked digit %0d was enabled", d);
                end
                gold_nib = hex[d*4 +: 4];
                #1;
                if (seg !== gold_seg) begin
                    errors = errors + 1;
                    $display("FAIL: digit %0d nib=%h seg=%b, expected %b",
                              d, gold_nib, seg, gold_seg);
                end else begin
                    $display("ok  slot %2d : AN%0d nib=%h seg=%b",
                              i, d, gold_nib, seg);
                end
            end else begin
                // no digit enabled -> must be a blanked slot with dark segments
                if (seg !== 7'b1111111) begin
                    errors = errors + 1;
                    $display("FAIL: blanked slot but seg=%b", seg);
                end else begin
                    $display("ok  slot %2d : all anodes off (blanked)", i);
                end
            end
        end

        $display("--------------------------------------------------");
        $display("seg7_scan8_tb : %0d errors -> %s",
                  errors, (errors == 0) ? "ALL PASS" : "FAILED");
        $display("--------------------------------------------------");
        $finish;
    end

endmodule
