`timescale 1ns / 1ps
//======================================================================
// tb_decoder4x16.v
// Self-checking testbench.
//   - Sweeps A = 0..15 with E=1, verifies exactly one-hot output.
//   - Then E=0, verifies all outputs LOW.
//   - $display for PASS/FAIL, $fatal on any mismatch.
// DUT is the GATE-LEVEL module (the one being implemented on the board).
// To test the behavioral module instead, swap the instantiation below.
//======================================================================
module tb_decoder4x16;

    reg  [3:0]  A;
    reg         E;
    wire [15:0] Y;
    integer     i;

    // ---- Device Under Test ----
    decoder4x16_gate dut (.A(A), .E(E), .Y(Y));
    // decoder4x16_behav dut (.A(A), .E(E), .Y(Y));  // <-- alternative DUT

    // ---- Checker task ----
    task check;
        input [15:0] expected;
        begin
            if (Y !== expected) begin
                $display("FAIL: E=%b A=%b -> Y=%b (expected %b) @ t=%0t",
                          E, A, Y, expected, $time);
                $fatal(1, "Mismatch detected");
            end else begin
                $display("PASS: E=%b A=%b -> Y=%b", E, A, Y);
            end
        end
    endtask

    initial begin
        // Enabled: each input should produce a single one-hot output
        E = 1'b1;
        for (i = 0; i < 16; i = i + 1) begin
            A = i[3:0];
            #10;
            check(16'b1 << i);
        end

        // Disabled: all outputs must stay LOW regardless of A
        E = 1'b0;
        for (i = 0; i < 16; i = i + 1) begin
            A = i[3:0];
            #10;
            check(16'b0);
        end

        $display("=========================================");
        $display("ALL TESTS PASSED");
        $display("=========================================");
        $finish;
    end

endmodule
