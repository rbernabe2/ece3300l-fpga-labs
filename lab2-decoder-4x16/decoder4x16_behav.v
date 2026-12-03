`timescale 1ns / 1ps
//======================================================================
// decoder4x16_behav.v
// 4-to-16 decoder, BEHAVIORAL implementation
// Comment color scheme from the lab:
//   GREEN  = reset      BLUE = enable check     ORANGE = case mapping
//======================================================================
module decoder4x16_behav(
    input  wire [3:0]  A,
    input  wire        E,
    output reg  [15:0] Y
);
    always @(*) begin
        Y = 16'b0;                                  // GREEN  : reset all outputs to 0
        if (E) begin                                // BLUE   : only decode when enabled
            case (A)
                4'b0000: Y = 16'b0000_0000_0000_0001; // ORANGE: output 0
                4'b0001: Y = 16'b0000_0000_0000_0010; // ORANGE: output 1
                4'b0010: Y = 16'b0000_0000_0000_0100; // ORANGE: output 2
                4'b0011: Y = 16'b0000_0000_0000_1000; // ORANGE: output 3
                4'b0100: Y = 16'b0000_0000_0001_0000; // ORANGE: output 4
                4'b0101: Y = 16'b0000_0000_0010_0000; // ORANGE: output 5
                4'b0110: Y = 16'b0000_0000_0100_0000; // ORANGE: output 6
                4'b0111: Y = 16'b0000_0000_1000_0000; // ORANGE: output 7
                4'b1000: Y = 16'b0000_0001_0000_0000; // ORANGE: output 8
                4'b1001: Y = 16'b0000_0010_0000_0000; // ORANGE: output 9
                4'b1010: Y = 16'b0000_0100_0000_0000; // ORANGE: output 10
                4'b1011: Y = 16'b0000_1000_0000_0000; // ORANGE: output 11
                4'b1100: Y = 16'b0001_0000_0000_0000; // ORANGE: output 12
                4'b1101: Y = 16'b0010_0000_0000_0000; // ORANGE: output 13
                4'b1110: Y = 16'b0100_0000_0000_0000; // ORANGE: output 14
                4'b1111: Y = 16'b1000_0000_0000_0000; // ORANGE: output 15
                default: Y = 16'b0;                   // GREEN : safety default
            endcase
        end
    end
endmodule
