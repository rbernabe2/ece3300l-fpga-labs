// bcd_digit_counter.v
// A single BCD digit (0-9) that counts up or down on clk_div, and
// wraps around on overflow (9 -> 0) or underflow (0 -> 9).
// `en` gates counting so this same module can be reused as the
// "tens" digit, only advancing when the "units" digit rolls over.
// `rollover` pulses HIGH for exactly one clk_div cycle on the
// 9->0 or 0->9 transition, which is what drives the next digit.
module bcd_digit_counter (
    input  wire       clk_div,
    input  wire       rst_n,
    input  wire       dir,       // 1 = up, 0 = down
    input  wire       en,        // count enable
    output reg  [3:0] bcd,
    output reg        rollover
);

    always @(posedge clk_div or negedge rst_n) begin
        if (!rst_n) begin
            bcd      <= 4'd0;
            rollover <= 1'b0;
        end else if (en) begin
            if (dir) begin
                // counting up
                if (bcd == 4'd9) begin
                    bcd      <= 4'd0;
                    rollover <= 1'b1;
                end else begin
                    bcd      <= bcd + 4'd1;
                    rollover <= 1'b0;
                end
            end else begin
                // counting down
                if (bcd == 4'd0) begin
                    bcd      <= 4'd9;
                    rollover <= 1'b1;
                end else begin
                    bcd      <= bcd - 4'd1;
                    rollover <= 1'b0;
                end
            end
        end else begin
            // not enabled this cycle: hold value, no rollover pulse
            rollover <= 1'b0;
        end
    end

endmodule
