// tb_mux16x1.v — functional testbench for the 16x1 mux
// Sweeps sel 0..15 twice with two different input patterns and checks that
// out == in[sel] each time. Add as a SIMULATION source in Vivado.
`timescale 1ns/1ps
module tb_mux16x1;
    reg  [15:0] in;
    reg  [3:0]  sel;
    wire        out;
    integer k;

    mux16x1 dut (.in(in), .sel(sel), .out(out));

    initial begin
        // ---- Pattern A ----
        in = 16'b1010_1100_1111_0000;
        for (k = 0; k < 16; k = k + 1) begin
            sel = k[3:0]; #10;
            if (out !== in[k])
                $display("MISMATCH A: sel=%0d out=%b expected=%b", k, out, in[k]);
            else
                $display("OK A: sel=%0d out=%b", k, out);
        end

        // ---- Pattern B (inverted) ----
        in = 16'b0101_0011_0000_1111;
        for (k = 0; k < 16; k = k + 1) begin
            sel = k[3:0]; #10;
            if (out !== in[k])
                $display("MISMATCH B: sel=%0d out=%b expected=%b", k, out, in[k]);
            else
                $display("OK B: sel=%0d out=%b", k, out);
        end

        $display("Testbench complete.");
        $finish;
    end
endmodule
