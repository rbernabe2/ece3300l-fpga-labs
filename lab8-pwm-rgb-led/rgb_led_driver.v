// rgb_led_driver.v
// Stage 5 - output polarity adapter.
//
// POLARITY NOTE: on the Nexys A7 (and Nexys 4 DDR) the tri-color LEDs LD16/LD17
// are driven through transistors and are ACTIVE HIGH - driving the pin high
// lights the LED. So ACTIVE_LOW should be 0 on this board. The default below is
// therefore 0, not 1. If your LED is glued full-on white when all duties are 0,
// you have the polarity backwards.
`timescale 1ns/1ps
module rgb_led_driver #(parameter ACTIVE_LOW = 0)(
    input  wire pwm_r, pwm_g, pwm_b,
    output wire led_r, led_g, led_b
);
    generate
        if (ACTIVE_LOW) begin : g_inv
            assign led_r = ~pwm_r;
            assign led_g = ~pwm_g;
            assign led_b = ~pwm_b;
        end else begin : g_noninv
            assign led_r = pwm_r;
            assign led_g = pwm_g;
            assign led_b = pwm_b;
        end
    endgenerate
endmodule
