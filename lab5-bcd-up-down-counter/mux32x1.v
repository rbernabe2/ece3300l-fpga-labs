// mux32x1.v
// Selects one bit out of the 32-bit free-running counter to use as
// the divided clock enable for the BCD counter. SW[4:0] = 0 selects
// the slowest-changing bit region... actually bit index 0 is the
// fastest-toggling bit, so a LARGER sel index gives a SLOWER output.
// The lab spec says SW=0 -> slow, SW=31 -> fast, so we invert the
// selection here: a small SW value picks a high (slow) bit, and a
// large SW value picks a low (fast) bit.
module mux32x1 (
    input  wire [31:0] cnt,
    input  wire [4:0]  sel,
    output wire         clk_out
);

    // Map sel=0 -> cnt[31] (slowest), sel=31 -> cnt[0] (fastest)
    assign clk_out = cnt[31 - sel];

endmodule
