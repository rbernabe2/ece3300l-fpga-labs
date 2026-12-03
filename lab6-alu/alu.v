`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////
// ECE3300L Lab 6 - alu.v
//   Purely combinational 4-bit ALU with 8-bit result.
//     ctrl = 2'b00 -> result = A + B          (0 .. 18 = 0x00 .. 0x12)
//     ctrl = 2'b01 -> result = A - B          (wraps: 3-5 = 8'hFE)
//     ctrl = other -> result = 0
//   A = units_BCD[3:0], B = tens_BCD[3:0], ctrl = SW[6:5]
//////////////////////////////////////////////////////////////////////////////
module alu (
    input  wire [3:0] A,
    input  wire [3:0] B,
    input  wire [1:0] ctrl,
    output reg  [7:0] result
);

    always @(*) begin
        case (ctrl)
            2'b00:   result = {4'b0000, A} + {4'b0000, B};  // add
            2'b01:   result = {4'b0000, A} - {4'b0000, B};  // sub, 8-bit wrap
            default: result = 8'h00;                        // 10 / 11 -> zero
        endcase
    end

endmodule
