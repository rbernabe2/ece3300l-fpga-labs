// clock_divider_fixed.v
// Stage 1 - divides the 100 MHz board clock down to:
//   clk_1k   ~1 kHz  : debounce + FSM + register file domain
//   clk_pwm  ~20 kHz : PWM counter domain
`timescale 1ns/1ps
module clock_divider_fixed #(
    parameter integer INPUT_HZ = 100_000_000,
    parameter integer TICK1_HZ = 1_000,
    parameter integer PWM_HZ   = 20_000
)(
    input  wire clk_in,
    input  wire rst_n,
    output reg  clk_1k,
    output reg  clk_pwm
);
    // /2 because each counter rollover TOGGLES the output (two toggles = one period)
    localparam integer DIV1H  = (INPUT_HZ/TICK1_HZ)/2;
    localparam integer DIVPMH = (INPUT_HZ/PWM_HZ)/2;

    reg [$clog2(DIV1H):0]  c1;
    reg [$clog2(DIVPMH):0] c2;

    always @(posedge clk_in or negedge rst_n) begin
        if (!rst_n) begin
            c1 <= 0; clk_1k <= 0; c2 <= 0; clk_pwm <= 0;
        end else begin
            if (c1 == DIV1H-1)  begin c1 <= 0; clk_1k  <= ~clk_1k;  end else c1 <= c1+1;
            if (c2 == DIVPMH-1) begin c2 <= 0; clk_pwm <= ~clk_pwm; end else c2 <= c2+1;
        end
    end
endmodule
