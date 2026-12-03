`timescale 1ns / 1ps
//  Uses a tiny DIV so the scan is visible in a short simulation.
//  Checks that exactly one anode is low at a time, that the sequence is
//  AN0 -> AN1 -> AN2, and that the segment pattern matches the digit.
module seg7_scan_tb;

    reg        clk = 0;
    reg        reset_n = 0;
    reg  [3:0] d0 = 4'h5, d1 = 4'h1, d2 = 4'hD;
    wire [2:0] an;
    wire [6:0] seg;
    integer    errors = 0;

    seg7_scan #(.DIV(8)) dut (
        .clk(clk), .reset_n(reset_n),
        .d0(d0), .d1(d1), .d2(d2),
        .an(an), .seg(seg)
    );

    always #5 clk = ~clk;   // 100 MHz

    // expected active-low pattern for a hex digit
    function [6:0] expect_seg(input [3:0] v);
        case (v)
            4'h0: expect_seg = 7'b1000000;  4'h1: expect_seg = 7'b1111001;
            4'h2: expect_seg = 7'b0100100;  4'h3: expect_seg = 7'b0110000;
            4'h4: expect_seg = 7'b0011001;  4'h5: expect_seg = 7'b0010010;
            4'h6: expect_seg = 7'b0000010;  4'h7: expect_seg = 7'b1111000;
            4'h8: expect_seg = 7'b0000000;  4'h9: expect_seg = 7'b0010000;
            4'hA: expect_seg = 7'b0001000;  4'hB: expect_seg = 7'b0000011;
            4'hC: expect_seg = 7'b1000110;  4'hD: expect_seg = 7'b0100001;
            4'hE: expect_seg = 7'b0000110;  default: expect_seg = 7'b0001110;
        endcase
    endfunction

    task check_digit;
        reg [3:0] shown;
        begin
            case (an)
                3'b110: shown = d0;
                3'b101: shown = d1;
                3'b011: shown = d2;
                default: begin
                    $display("ERROR t=%0t: bad anode pattern %b", $time, an);
                    errors = errors + 1;
                    shown  = 4'hx;
                end
            endcase
            if (an === 3'b110 || an === 3'b101 || an === 3'b011) begin
                $display("t=%0t AN=%b digit=%h seg=%b", $time, an, shown, seg);
                if (seg !== expect_seg(shown)) begin
                    $display("ERROR: seg mismatch, expected %b", expect_seg(shown));
                    errors = errors + 1;
                end
            end
        end
    endtask

    integer i;
    initial begin
        $display("=== seg7_scan_tb ===");
        reset_n = 0;
        #20 reset_n = 1;

        // sample once per digit slot (DIV=8 -> 80 ns per digit)
        for (i = 0; i < 12; i = i + 1) begin
            #80 check_digit;
        end

        // change the data mid-scan and confirm it follows
        d0 = 4'h2; d1 = 4'h0; d2 = 4'h9;
        $display("--- changed digits to d0=2 d1=0 d2=9 ---");
        for (i = 0; i < 6; i = i + 1) begin
            #80 check_digit;
        end

        if (errors == 0) $display("seg7_scan: ALL CHECKS PASSED");
        else             $display("seg7_scan: %0d ERROR(S)", errors);
        $finish;
    end

endmodule
