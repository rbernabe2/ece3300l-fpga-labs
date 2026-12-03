`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////
// ECE3300L Lab 6 - clock_divider.v
//   32-bit free-running counter driven by the 100 MHz board clock.
//   A 32x1 multiplexer (sel = SW[4:0]) picks ONE counter bit as clk_div.
//
//   Bit 31 toggles slowest, bit 0 toggles fastest.  The lab asks for
//   "0 = slowest ... 31 = fastest", so the select index is inverted:
//        index = 31 - sel
//   sel = 0  -> count[31] ~ 0.023 Hz   (very slow)
//   sel = 26 -> count[5]  ~ 1.6 MHz
//   sel = 31 -> count[0]  = 50 MHz     (way too fast to see - expected)
//   Useful demo range on hardware: sel = 4..8
//////////////////////////////////////////////////////////////////////////////
module clock_divider (
    input  wire       clk,      // 100 MHz
    input  wire [4:0] sel,      // SW[4:0] speed select
    output wire       clk_div   // divided clock
);

    reg [31:0] count = 32'd0;

    // 32-bit free-running counter
    always @(posedge clk) begin
        count <= count + 32'd1;
    end

    // 32x1 multiplexer (variable bit-select infers a 32:1 mux)
    assign clk_div = count[5'd31 - sel];

endmodule
