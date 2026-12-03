`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////
// ECE3300L Lab 6 - bcd_counter.v
//   One decade (0-9) up/down counter.  Instantiated twice: units and tens.
//     reset_n : active-LOW asynchronous reset  (0 -> bcd = 0)
//     dir     : 1 = count up (0->1->...->9->0)
//               0 = count down (0->9->8->...->0)
//////////////////////////////////////////////////////////////////////////////
module bcd_counter (
    input  wire       clk_div,
    input  wire       reset_n,
    input  wire       dir,
    output reg  [3:0] bcd
);

    always @(posedge clk_div or negedge reset_n) begin
        if (!reset_n) begin
            bcd <= 4'd0;
        end else if (dir) begin
            bcd <= (bcd == 4'd9) ? 4'd0 : bcd + 4'd1;   // up, wrap 9->0
        end else begin
            bcd <= (bcd == 4'd0) ? 4'd9 : bcd - 4'd1;   // down, wrap 0->9
        end
    end

endmodule
