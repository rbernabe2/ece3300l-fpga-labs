`timescale 1ns / 1ps
//======================================================================
// seg7_driver.v
// Time-multiplexed 8-digit 7-segment driver for the Nexys A7.
//   - SW[31:0] : 8 nibbles, one hex digit each (digit0 = SW[3:0] ...)
//   - Cnode    : 7 active-low cathode segments {a,b,c,d,e,f,g}
//   - dp       : decimal point (tied off)
//   - AN       : 8 active-low anode enables (one-hot low)
//======================================================================
module seg7_driver(
    input  clk,
    input  rst_n,
    input  [31:0] SW,
    output reg [6:0] Cnode,
    output dp,
    output [7:0] AN
);
    reg [19:0] tmp;
    reg [3:0]  digit;

    assign dp = 1'b1;              // decimal point off (active low)

    // ---- Hex value -> 7-segment pattern (active low: 0 = ON) ----
    always @(digit)
        case (digit)
            4'd0 : Cnode = 7'b0000001; 4'd1 : Cnode = 7'b1001111; 4'd2 : Cnode = 7'b0010010;
            4'd3 : Cnode = 7'b0000110; 4'd4 : Cnode = 7'b1001100; 4'd5 : Cnode = 7'b0100100;
            4'd6 : Cnode = 7'b0100000; 4'd7 : Cnode = 7'b0001111; 4'd8 : Cnode = 7'b0000000;
            4'd9 : Cnode = 7'b0001100; 4'd10: Cnode = 7'b0001000; 4'd11: Cnode = 7'b1100000;
            4'd12: Cnode = 7'b0110001; 4'd13: Cnode = 7'b1000010; 4'd14: Cnode = 7'b0110000;
            4'd15: Cnode = 7'b0111000; default: Cnode = 7'b1111111;
        endcase

    // ---- Refresh counter ----
    always @(posedge clk or negedge rst_n)
        if (!rst_n) tmp <= 20'd0;
        else        tmp <= tmp + 1'b1;

    wire [2:0] s = tmp[19:17];     // ~1.3 ms per digit @ 100 MHz

    // ---- Which nibble is shown this time-slot ----
    always @(s, SW)
        case (s)
            3'd0: digit = SW[3:0];   3'd1: digit = SW[7:4];
            3'd2: digit = SW[11:8];  3'd3: digit = SW[15:12];
            3'd4: digit = SW[19:16]; 3'd5: digit = SW[23:20];
            3'd6: digit = SW[27:24]; 3'd7: digit = SW[31:28];
            default: digit = 4'b0000;
        endcase

    // ---- Which anode is enabled this time-slot (one-hot low) ----
    reg [7:0] AN_tmp;
    always @(s)
        case (s)
            3'd0: AN_tmp = 8'b11111110; 3'd1: AN_tmp = 8'b11111101;
            3'd2: AN_tmp = 8'b11111011; 3'd3: AN_tmp = 8'b11110111;
            3'd4: AN_tmp = 8'b11101111; 3'd5: AN_tmp = 8'b11011111;
            3'd6: AN_tmp = 8'b10111111; 3'd7: AN_tmp = 8'b01111111;
            default: AN_tmp = 8'b11111111;
        endcase

    assign AN = AN_tmp;
endmodule
