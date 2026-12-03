// pwm_core.v
// Stage 4 - one shared free-running counter, three comparators.
//
// eff_period = period + 1 so that period = 0 still gives a legal 1-count cycle
// (a modulo-0 counter would never roll over). Duty ratio = duty / (period+1).
// clamp9() caps duty at eff_period-1, so 100% is never reached - the LED always
// gets at least one OFF tick per cycle. That is intentional and is what you
// explain in the "RES + 1" paragraph of the report.
`timescale 1ns/1ps
module pwm_core(
    input  wire       clk,
    input  wire       rst_n,
    input  wire [7:0] period,
    input  wire [7:0] duty_r, duty_g, duty_b,
    output reg        pwm_r, pwm_g, pwm_b
);
    wire [8:0] eff_period = {1'b0, period} + 9'd1;  // 9 bits: max 256

    function [8:0] clamp9(input [7:0] d);
        clamp9 = ( {1'b0,d} >= eff_period ) ? (eff_period - 9'd1) : {1'b0,d};
    endfunction

    reg [8:0] cnt;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)                     cnt <= 0;
        // Handout uses "==" here. If you LOWER the RES value while cnt happens to
        // already be above the new eff_period, "==" is never satisfied and the
        // counter free-runs all the way to 511 before wrapping - about 470 dark
        // ticks (~24 ms at 20 kHz), a visible blink every time you shrink RES.
        // ">=" recovers on the very next tick and is identical otherwise.
        else if (cnt >= eff_period - 1) cnt <= 0;
        else                            cnt <= cnt + 1;
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) {pwm_r, pwm_g, pwm_b} <= 0;
        else begin
            pwm_r <= (cnt < clamp9(duty_r));
            pwm_g <= (cnt < clamp9(duty_g));
            pwm_b <= (cnt < clamp9(duty_b));
        end
    end
endmodule
