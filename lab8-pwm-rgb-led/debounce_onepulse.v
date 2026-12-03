// debounce_onepulse.v
// Stage 2 - 2FF synchronizer + stability counter + rising-edge one-shot.
// Clocked at 1 kHz, so STABLE_TICKS = 20 means the input must hold its new
// value for ~20 ms before it is accepted. Output is exactly ONE clk-wide pulse.
`timescale 1ns/1ps
module debounce_onepulse #(
    parameter integer STABLE_TICKS = 20
)(
    input  wire clk,
    input  wire rst_n,
    input  wire din,
    output reg  pulse
);
    reg d0, d1;                                    // 2FF synchronizer
    reg stable, stable_q;
    reg [$clog2(STABLE_TICKS+1)-1:0] cnt;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin d0<=0; d1<=0; end
        else        begin d0<=din; d1<=d0; end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin cnt<=0; stable<=0; end
        else if (d1 != stable) begin               // input disagrees with accepted value
            if (cnt==STABLE_TICKS) begin stable<=d1; cnt<=0; end
            else cnt<=cnt+1;
        end else cnt<=0;                           // agreement -> restart the timer
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin stable_q<=0; pulse<=0; end
        else begin pulse <= (~stable_q) & stable; stable_q <= stable; end
    end
endmodule
