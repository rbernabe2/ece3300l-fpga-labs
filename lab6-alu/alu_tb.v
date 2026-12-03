`timescale 1ns / 1ps
//  Exhaustively checks add and subtract over all BCD pairs, plus the
//  "illegal ctrl -> 0" cases.
module alu_tb;

    reg  [3:0] A, B;
    reg  [1:0] ctrl;
    wire [7:0] result;
    integer    a, b, errors = 0;
    reg  [7:0] expected;

    alu dut (.A(A), .B(B), .ctrl(ctrl), .result(result));

    initial begin
        $display("=== alu_tb ===");

        // --- ADD: all 100 BCD combinations ---------------------------------
        ctrl = 2'b00;
        for (a = 0; a <= 9; a = a + 1)
          for (b = 0; b <= 9; b = b + 1) begin
            A = a[3:0]; B = b[3:0]; #5;
            expected = a + b;
            if (result !== expected) begin
                $display("ADD ERROR %0d+%0d = %0d (exp %0d)", a, b, result, expected);
                errors = errors + 1;
            end
          end
        $display("add checked: 9+9 = %0d (0x%02h)", result, result);

        // --- SUB: all 100 BCD combinations, 8-bit wrap ---------------------
        ctrl = 2'b01;
        for (a = 0; a <= 9; a = a + 1)
          for (b = 0; b <= 9; b = b + 1) begin
            A = a[3:0]; B = b[3:0]; #5;
            expected = (a - b) & 8'hFF;
            if (result !== expected) begin
                $display("SUB ERROR %0d-%0d = 0x%02h (exp 0x%02h)", a, b, result, expected);
                errors = errors + 1;
            end
          end
        A = 4'd3; B = 4'd5; #5;
        $display("sub wrap check: 3-5 = 0x%02h (expect 0xFE)", result);

        // --- illegal ctrl codes -------------------------------------------
        A = 4'd7; B = 4'd4;
        ctrl = 2'b10; #5;
        if (result !== 8'h00) begin $display("ctrl=10 ERROR"); errors = errors + 1; end
        ctrl = 2'b11; #5;
        if (result !== 8'h00) begin $display("ctrl=11 ERROR"); errors = errors + 1; end
        $display("illegal ctrl -> result = 0x%02h", result);

        if (errors == 0) $display("alu: ALL CHECKS PASSED");
        else             $display("alu: %0d ERROR(S)", errors);
        $finish;
    end

endmodule
