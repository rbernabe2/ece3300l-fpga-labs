`timescale 1ns / 1ps
//======================================================================
// top.v
// Board-level wrapper for the Switch-to-7-Segment lab (Nexys A7).
//   - 16 slide switches drive the low 4 hex digits and mirror to LEDs
//   - Upper 4 digits are blanked (shown as 0) since the board only
//     has 16 switches (= 4 nibbles).
//======================================================================
module top(
    input        CLK100MHZ,   // 100 MHz board clock  (pin E3)
    input        CPU_RESETN,  // active-low reset button (pin C12)
    input  [15:0] SW,         // slide switches
    output [15:0] LED,        // mirror the switches
    output [6:0]  Cnode,      // 7 cathode segments {a..g}, active low
    output        dp,         // decimal point
    output [7:0]  AN          // 8 anode enables, active low
);
    // Requirement: LEDs mirror the switch states
    assign LED = SW;

    // 16 switches -> 32-bit driver input. Digits 0-3 = your switches,
    // digits 4-7 = 0.
    wire [31:0] sw32 = {16'b0, SW};

    seg7_driver u_seg7 (
        .clk   (CLK100MHZ),
        .rst_n (CPU_RESETN),
        .SW    (sw32),
        .Cnode (Cnode),
        .dp    (dp),
        .AN    (AN)
    );
endmodule
