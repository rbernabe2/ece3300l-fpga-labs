`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////
// ECE3300L Lab 7 - seg7_scan8.v
//
// 8-digit time-multiplexed scanner.  Clocked at ~1 kHz, so each digit gets a
// 1 ms slot and the whole display refreshes at 1000/8 = 125 Hz -> flicker
// free to the eye and to a phone camera.
//
//   hex[31:0]  : eight packed nibbles, hex[3:0] = digit AN0 (right-most)
//   blank[7:0] : 1 = that digit is dark (we set 8'b1111_0000 -> AN4..AN7 off)
//   dp_in[7:0] : 1 = decimal point lit for that digit
//
// an[] and seg[] are ACTIVE LOW.
//////////////////////////////////////////////////////////////////////////////

module seg7_scan8 (
    input  wire        clk_1khz,
    input  wire        rst,          // async, active high
    input  wire [31:0] hex,
    input  wire [7:0]  blank,
    input  wire [7:0]  dp_in,
    output reg  [7:0]  an,           // active low digit enables
    output wire [6:0]  seg,          // active low segments
    output reg         dp            // active low decimal point
);

    // ---- digit index: 0,1,2,...,7,0,... ----
    reg [2:0] idx;
    always @(posedge clk_1khz or posedge rst) begin
        if (rst) idx <= 3'd0;
        else     idx <= idx + 1'b1;
    end

    // ---- select this slot's nibble and decode it ----
    wire [3:0] nib = hex[idx*4 +: 4];

    wire [6:0] seg_raw;
    hex_to_7seg u_dec (
        .hex (nib),
        .seg (seg_raw)
    );

    // blanked digit -> all segments off (all ones)
    assign seg = blank[idx] ? 7'b1111111 : seg_raw;

    // ---- 1-of-8 anode enable (also held off for blanked digits) ----
    always @* begin
        an       = 8'hFF;
        if (!blank[idx]) an[idx] = 1'b0;
        dp = ~(dp_in[idx] & ~blank[idx]);
    end

endmodule
