`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////
// ECE3300L Lab 6 - top_lab6.v
//   Dual BCD up/down counters + ALU + control display on 7-segment.
//   Target board: Nexys A7 (100 MHz clock on E3).
//
//   NOTE ON RESET: the Nexys A7 push buttons read 0 when released and 1 when
//   pressed.  The lab calls BTN0 an "active-low reset", so the top level
//   inverts the raw button to make reset_n.  Press BTN0 -> counters clear.
//////////////////////////////////////////////////////////////////////////////
module top_lab6 (
    input  wire        CLK100MHZ,
    input  wire [8:0]  SW,      // SW[4:0]=speed, SW[6:5]=ALU, SW7/SW8=dir
    input  wire        BTN0,    // BTNC, active-high press -> reset
    output wire [7:0]  LED,     // LED[3:0]=units, LED[7:4]=tens
    output wire [7:0]  AN,      // only AN[2:0] used; AN[7:3] blanked
    output wire [6:0]  SEG,     // CA..CG, active low
    output wire        DP       // decimal point, off
);

    // ---- active-low reset -------------------------------------------------
    wire reset_n = ~BTN0;

    // ---- 1. clock divider -------------------------------------------------
    wire clk_div;
    clock_divider u_clkdiv (
        .clk     (CLK100MHZ),
        .sel     (SW[4:0]),
        .clk_div (clk_div)
    );

    // ---- 2. two BCD up/down counters --------------------------------------
    wire [3:0] units_bcd, tens_bcd;

    bcd_counter u_units (
        .clk_div (clk_div),
        .reset_n (reset_n),
        .dir     (SW[7]),
        .bcd     (units_bcd)
    );

    bcd_counter u_tens (
        .clk_div (clk_div),
        .reset_n (reset_n),
        .dir     (SW[8]),
        .bcd     (tens_bcd)
    );

    // ---- 3. ALU -----------------------------------------------------------
    wire [7:0] result;
    alu u_alu (
        .A      (units_bcd),
        .B      (tens_bcd),
        .ctrl   (SW[6:5]),
        .result (result)
    );

    // ---- 4. control nibble ------------------------------------------------
    wire [3:0] ctrl_nibble;
    control_decoder u_ctrl (
        .sw5         (SW[5]),
        .sw6         (SW[6]),
        .sw7         (SW[7]),
        .sw8         (SW[8]),
        .ctrl_nibble (ctrl_nibble)
    );

    // ---- 5. seven-segment scanner -----------------------------------------
    wire [2:0] an3;
    seg7_scan #(.DIV(32768)) u_seg (
        .clk     (CLK100MHZ),
        .reset_n (reset_n),
        .d0      (result[3:0]),    // AN0
        .d1      (result[7:4]),    // AN1
        .d2      (ctrl_nibble),    // AN2
        .an      (an3),
        .seg     (SEG)
    );

    // ---- 6. board outputs -------------------------------------------------
    assign AN  = {5'b11111, an3};   // AN7..AN3 off (active low)
    assign DP  = 1'b1;              // decimal point off
    assign LED = {tens_bcd, units_bcd};

endmodule
