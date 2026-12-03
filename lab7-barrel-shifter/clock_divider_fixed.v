`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////
// ECE3300L Lab 7 - clock_divider_fixed.v
//
// Two cascaded counters running in the 100 MHz domain:
//
//   cnt1 : 100 MHz / DIV_1KHZ  -> toggles clk_1khz   (~1 kHz, display scan +
//                                 debounce sample clock)
//   cnt2 : enabled by cnt1's terminal count, toggles clk_2hz (~2 Hz, the
//          "human eye" demo clock)
//
// Handout reference: DIV_VALUE = 26'd50_000_000 divides 100 MHz to ~1 Hz.
// Here the same idea is split into two stages so we get BOTH rates from one
// module:  50_000 * 500 * 2 = 50_000_000 -> the divide chain is identical.
//
// Both parameters are overridable so the testbenches can shrink the dividers
// and simulate in microseconds instead of seconds.
//////////////////////////////////////////////////////////////////////////////

module clock_divider_fixed #(
    parameter integer DIV_1KHZ = 50_000,   // 100e6 / (2*50_000) = 1 kHz
    parameter integer DIV_2HZ  = 500       // 2000 ticks/s / (2*500) = 2 Hz
)(
    input  wire clk_100mhz,   // E3, 100 MHz board oscillator
    input  wire rst,          // asynchronous, ACTIVE HIGH
    output reg  clk_1khz,
    output reg  clk_2hz
);

    reg [16:0] cnt1;          // holds up to 131_071
    reg [9:0]  cnt2;          // holds up to 1_023

    wire tick_1khz = (cnt1 == DIV_1KHZ - 1);

    // ---------------- stage 1 : 100 MHz -> 1 kHz ----------------
    always @(posedge clk_100mhz or posedge rst) begin
        if (rst) begin
            cnt1     <= 17'd0;
            clk_1khz <= 1'b0;
        end else if (tick_1khz) begin
            cnt1     <= 17'd0;
            clk_1khz <= ~clk_1khz;
        end else begin
            cnt1     <= cnt1 + 1'b1;
        end
    end

    // ---------------- stage 2 : 1 kHz -> 2 Hz -------------------
    always @(posedge clk_100mhz or posedge rst) begin
        if (rst) begin
            cnt2    <= 10'd0;
            clk_2hz <= 1'b0;
        end else if (tick_1khz) begin
            if (cnt2 == DIV_2HZ - 1) begin
                cnt2    <= 10'd0;
                clk_2hz <= ~clk_2hz;
            end else begin
                cnt2    <= cnt2 + 1'b1;
            end
        end
    end

endmodule
