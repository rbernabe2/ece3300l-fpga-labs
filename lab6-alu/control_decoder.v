`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////
// ECE3300L Lab 6 - control_decoder.v
//   Bundles the four control switches into one 4-bit nibble for digit AN2.
//     ctrl_nibble = {SW8, SW7, SW6, SW5}
//         bit3 = SW8 = tens  direction
//         bit2 = SW7 = units direction
//         bit1 = SW6 = ALU ctrl MSB
//         bit0 = SW5 = ALU ctrl LSB
//   Example: SW8=1, SW7=1, SW6=0, SW5=1 -> 4'b1101 -> displays "d"
//////////////////////////////////////////////////////////////////////////////
module control_decoder (
    input  wire       sw5,
    input  wire       sw6,
    input  wire       sw7,
    input  wire       sw8,
    output wire [3:0] ctrl_nibble
);

    assign ctrl_nibble = {sw8, sw7, sw6, sw5};

endmodule
