`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////
// ECE3300L Lab 7 - shamt_counter.v
//
// 2-bit free-running counter that advances one step per clean BTNC press.
// Supplies shamt[3:2] so the low two bits (BTNL/BTNR toggles) plus these two
// cover all 16 shift amounts without burning any slide switches.
//////////////////////////////////////////////////////////////////////////////

module shamt_counter (
    input  wire       clk_1khz,
    input  wire       rst,          // async, active high
    input  wire       inc_pulse,    // one-cycle pulse from debounce_toggle
    output reg  [1:0] shamt_hi
);

    always @(posedge clk_1khz or posedge rst) begin
        if (rst)
            shamt_hi <= 2'b00;
        else if (inc_pulse)
            shamt_hi <= shamt_hi + 1'b1;
    end

endmodule
