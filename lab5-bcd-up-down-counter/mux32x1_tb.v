`timescale 1ns/1ps
module mux32x1_tb;

    reg  [31:0] cnt;
    reg  [4:0]  sel;
    wire        clk_out;

    mux32x1 dut (
        .cnt     (cnt),
        .sel     (sel),
        .clk_out (clk_out)
    );

    integer i;
    reg     expected;
    integer errors;

    initial begin
        $dumpfile("mux32x1_tb.vcd");
        $dumpvars(0, mux32x1_tb);

        errors = 0;
        cnt = 32'b1011_0110_0000_1111_1010_0101_0011_1100;

        for (i = 0; i < 32; i = i + 1) begin
            sel = i[4:0];
            #10;
            expected = cnt[31 - sel];
            if (clk_out !== expected) begin
                $display("FAIL: sel=%0d expected=%b got=%b", sel, expected, clk_out);
                errors = errors + 1;
            end
        end

        if (errors == 0)
            $display("PASS: all 32 mux selections correct");
        else
            $display("FAIL: %0d mismatches found", errors);

        $finish;
    end

endmodule
