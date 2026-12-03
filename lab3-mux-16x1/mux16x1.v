// mux16x1.v — 16-to-1 mux as a binary tree of 2x1 muxes
// out = in[sel], where sel[0] is the least-significant select bit.
// Generate-for blocks are given labels (L1/L2/L3) so instance names are
// unique and Vivado is happy; functionally identical to the handout.
module mux16x1 (
    input  [15:0] in,
    input  [3:0]  sel,
    output        out
);
    wire [15:0] level1;   // only [7:0] used
    wire [7:0]  level2;
    wire [3:0]  level3;

    genvar i;
    generate
        // Level 1: 8 muxes select on sel[0]
        for (i = 0; i < 8; i = i + 1) begin : L1
            mux2x1 m (.a(in[2*i]),     .b(in[2*i+1]),     .sel(sel[0]), .y(level1[i]));
        end
        // Level 2: 4 muxes select on sel[1]
        for (i = 0; i < 4; i = i + 1) begin : L2
            mux2x1 m (.a(level1[2*i]), .b(level1[2*i+1]), .sel(sel[1]), .y(level2[i]));
        end
        // Level 3: 2 muxes select on sel[2]
        for (i = 0; i < 2; i = i + 1) begin : L3
            mux2x1 m (.a(level2[2*i]), .b(level2[2*i+1]), .sel(sel[2]), .y(level3[i]));
        end
        // Level 4: final mux selects on sel[3]
        mux2x1 m4 (.a(level3[0]), .b(level3[1]), .sel(sel[3]), .y(out));
    endgenerate
endmodule
