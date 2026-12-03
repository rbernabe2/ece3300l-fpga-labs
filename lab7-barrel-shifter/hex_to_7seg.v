`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////
// ECE3300L Lab 7 - hex_to_7seg.v   (same table as Lab 6, reused 4x)
//
// Nexys A7 displays are COMMON ANODE: a segment lights when its cathode is
// driven LOW.  Bit order below is  seg = {g, f, e, d, c, b, a}
// i.e. seg[0]=CA, seg[1]=CB, ... seg[6]=CG.
//////////////////////////////////////////////////////////////////////////////

module hex_to_7seg (
    input  wire [3:0] hex,
    output reg  [6:0] seg      // active LOW
);

    always @* begin
        case (hex)
            4'h0: seg = 7'b1000000;
            4'h1: seg = 7'b1111001;
            4'h2: seg = 7'b0100100;
            4'h3: seg = 7'b0110000;
            4'h4: seg = 7'b0011001;
            4'h5: seg = 7'b0010010;
            4'h6: seg = 7'b0000010;
            4'h7: seg = 7'b1111000;
            4'h8: seg = 7'b0000000;
            4'h9: seg = 7'b0010000;
            4'hA: seg = 7'b0001000;
            4'hB: seg = 7'b0000011;
            4'hC: seg = 7'b1000110;
            4'hD: seg = 7'b0100001;
            4'hE: seg = 7'b0000110;
            4'hF: seg = 7'b0001110;
            default: seg = 7'b1111111;   // blank
        endcase
    end

endmodule
