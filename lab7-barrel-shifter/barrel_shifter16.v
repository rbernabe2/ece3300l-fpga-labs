`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////
// ECE3300L Lab 7 - barrel_shifter16.v
//
// Purely combinational 16-bit barrel shifter / rotator.
//
//   dir    = 0 -> LEFT      dir    = 1 -> RIGHT
//   rotate = 0 -> LOGICAL (zero fill)   rotate = 1 -> ROTATE (wrap around)
//
// STRUCTURE (why this is 64 muxes, not 128):
//   A right shift is just "reverse -> shift left -> reverse".  Bit reversal in
//   hardware is pure wiring (zero gates), so ONE 4-stage left-shift tree
//   serves both directions.  Each stage is 16 two-input muxes selected by one
//   bit of shamt:
//
//        shamt[0] -> shift by 1     16 MUX2x1
//        shamt[1] -> shift by 2     16 MUX2x1
//        shamt[2] -> shift by 4     16 MUX2x1
//        shamt[3] -> shift by 8     16 MUX2x1
//                                 ---------------
//                                   64 MUX2x1 total
//
//   The rotate/logical choice is folded into the same mux data inputs, which
//   is why we land at 64 instead of the 128 worst case in the handout.
//////////////////////////////////////////////////////////////////////////////

module barrel_shifter16 (
    input  wire [15:0] data_in,
    input  wire [3:0]  shamt,
    input  wire        dir,        // 0 = left, 1 = right
    input  wire        rotate,     // 0 = logical shift, 1 = rotate
    output wire [15:0] data_out
);

    // Bit reversal = wiring only, no logic cost.
    function [15:0] rev16;
        input [15:0] x;
        integer j;
        begin
            for (j = 0; j < 16; j = j + 1)
                rev16[j] = x[15-j];
        end
    endfunction

    wire [15:0] pre = dir ? rev16(data_in) : data_in;

    wire [15:0] stg [0:4];         // stg[0] = input, stg[4] = result
    assign stg[0] = pre;

    genvar i;
    generate
        for (i = 0; i < 4; i = i + 1) begin : stage
            localparam integer S = (1 << i);   // 1, 2, 4, 8

            wire [15:0] shifted = {stg[i][15-S:0], {S{1'b0}}};        // zero fill
            wire [15:0] rotated = {stg[i][15-S:0], stg[i][15:16-S]};  // wrap

            // 16 two-input muxes, one per bit, selected by shamt[i]
            assign stg[i+1] = shamt[i] ? (rotate ? rotated : shifted)
                                       : stg[i];
        end
    endgenerate

    assign data_out = dir ? rev16(stg[4]) : stg[4];

endmodule
