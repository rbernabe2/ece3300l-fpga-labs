`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////
// ECE3300L Lab 7 - barrel_shifter16_tb.v
//
// Exhaustive self-checking sweep: for each test pattern, every combination of
// shamt (0..15) x dir (L/R) x rotate (shift/rotate) is compared against a
// behavioural golden model.  Prints PASS/FAIL summary at the end.
//////////////////////////////////////////////////////////////////////////////

module barrel_shifter16_tb;

    reg  [15:0] data_in;
    reg  [3:0]  shamt;
    reg         dir, rotate;
    wire [15:0] data_out;

    integer errors = 0;
    integer checks = 0;

    barrel_shifter16 dut (
        .data_in  (data_in),
        .shamt    (shamt),
        .dir      (dir),
        .rotate   (rotate),
        .data_out (data_out)
    );

    // ---------------- golden model ----------------
    function [15:0] expected;
        input [15:0] x;
        input [3:0]  s;
        input        d;      // 0 = left, 1 = right
        input        r;      // 0 = logical, 1 = rotate
        begin
            if (s == 4'd0)
                expected = x;
            else if (d == 1'b0)                       // LEFT
                expected = r ? ((x << s) | (x >> (16 - s))) : (x << s);
            else                                      // RIGHT
                expected = r ? ((x >> s) | (x << (16 - s))) : (x >> s);
        end
    endfunction

    task check;
        reg [15:0] exp;
        begin
            #1;
            exp = expected(data_in, shamt, dir, rotate);
            checks = checks + 1;
            if (data_out !== exp) begin
                errors = errors + 1;
                $display("FAIL  in=%h shamt=%0d dir=%b rot=%b -> got %h, exp %h",
                          data_in, shamt, dir, rotate, data_out, exp);
            end else begin
                $display("ok    in=%h shamt=%2d dir=%b rot=%b -> %h",
                          data_in, shamt, dir, rotate, data_out);
            end
        end
    endtask

    integer p, s, d, r;
    reg [15:0] pattern [0:5];

    initial begin
        pattern[0] = 16'hA5A5;
        pattern[1] = 16'h8001;
        pattern[2] = 16'hFE01;
        pattern[3] = 16'h0001;
        pattern[4] = 16'hFFFF;
        pattern[5] = 16'h1234;

        for (p = 0; p < 6; p = p + 1) begin
            data_in = pattern[p];
            for (d = 0; d < 2; d = d + 1) begin
                dir = d[0];
                for (r = 0; r < 2; r = r + 1) begin
                    rotate = r[0];
                    for (s = 0; s < 16; s = s + 1) begin
                        shamt = s[3:0];
                        #5 check;
                        #5;
                    end
                end
            end
        end

        $display("--------------------------------------------------");
        $display("barrel_shifter16_tb : %0d checks, %0d errors -> %s",
                  checks, errors, (errors == 0) ? "ALL PASS" : "FAILED");
        $display("--------------------------------------------------");
        $finish;
    end

endmodule
