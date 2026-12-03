`timescale 1ns / 1ps
//======================================================================
// decoder4x16_gate.v
// 4-to-16 decoder, GATE-LEVEL (structural) implementation
// When E=1, exactly one Y[i] is HIGH (i = value of A). When E=0, Y=0.
//======================================================================
module decoder4x16_gate(
    input  wire [3:0]  A,   // SW3..SW0
    input  wire        E,   // SW4 enable
    output wire [15:0] Y    // LD15..LD0
);
    // Each output is the AND of the enable with the correct combination
    // of the four address bits (true or complemented).
    assign Y[0]  = E & ~A[3] & ~A[2] & ~A[1] & ~A[0]; // A = 0000
    assign Y[1]  = E & ~A[3] & ~A[2] & ~A[1] &  A[0]; // A = 0001
    assign Y[2]  = E & ~A[3] & ~A[2] &  A[1] & ~A[0]; // A = 0010
    assign Y[3]  = E & ~A[3] & ~A[2] &  A[1] &  A[0]; // A = 0011
    assign Y[4]  = E & ~A[3] &  A[2] & ~A[1] & ~A[0]; // A = 0100
    assign Y[5]  = E & ~A[3] &  A[2] & ~A[1] &  A[0]; // A = 0101
    assign Y[6]  = E & ~A[3] &  A[2] &  A[1] & ~A[0]; // A = 0110
    assign Y[7]  = E & ~A[3] &  A[2] &  A[1] &  A[0]; // A = 0111
    assign Y[8]  = E &  A[3] & ~A[2] & ~A[1] & ~A[0]; // A = 1000
    assign Y[9]  = E &  A[3] & ~A[2] & ~A[1] &  A[0]; // A = 1001
    assign Y[10] = E &  A[3] & ~A[2] &  A[1] & ~A[0]; // A = 1010
    assign Y[11] = E &  A[3] & ~A[2] &  A[1] &  A[0]; // A = 1011
    assign Y[12] = E &  A[3] &  A[2] & ~A[1] & ~A[0]; // A = 1100
    assign Y[13] = E &  A[3] &  A[2] & ~A[1] &  A[0]; // A = 1101
    assign Y[14] = E &  A[3] &  A[2] &  A[1] & ~A[0]; // A = 1110
    assign Y[15] = E &  A[3] &  A[2] &  A[1] &  A[0]; // A = 1111
endmodule
