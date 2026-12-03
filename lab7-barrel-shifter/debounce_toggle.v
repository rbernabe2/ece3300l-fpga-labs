`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////
// ECE3300L Lab 7 - debounce_toggle.v
//
// Turns a bouncy mechanical push-button into three clean signals:
//
//   btn_level  : debounced level     (1 while held)
//   btn_pulse  : one-cycle pulse on each clean PRESS  (rising edge)
//   btn_toggle : flips state on each clean press  -> behaves like a switch
//
// Algorithm: 2-FF synchronizer -> "must stay different for STABLE_MS samples
// before I believe it" counter -> edge detector.  Sampled at 1 kHz, so
// STABLE_MS is literally milliseconds.
//////////////////////////////////////////////////////////////////////////////

module debounce_toggle #(
    parameter integer STABLE_MS = 10      // 10 ms of quiet required
)(
    input  wire clk_1khz,
    input  wire rst,                      // async, active high
    input  wire btn_raw,
    output reg  btn_toggle,
    output reg  btn_pulse,
    output wire btn_level
);

    // ---- 2-flop synchronizer (metastability guard) ----
    reg sync0, sync1;
    always @(posedge clk_1khz or posedge rst) begin
        if (rst) begin
            sync0 <= 1'b0;
            sync1 <= 1'b0;
        end else begin
            sync0 <= btn_raw;
            sync1 <= sync0;
        end
    end

    // ---- stability counter ----
    reg [7:0] cnt;
    reg       stable;
    always @(posedge clk_1khz or posedge rst) begin
        if (rst) begin
            cnt    <= 8'd0;
            stable <= 1'b0;
        end else if (sync1 != stable) begin
            if (cnt == STABLE_MS - 1) begin
                stable <= sync1;           // input held its new value long enough
                cnt    <= 8'd0;
            end else begin
                cnt    <= cnt + 1'b1;
            end
        end else begin
            cnt <= 8'd0;                   // bounced back, restart the timer
        end
    end

    assign btn_level = stable;

    // ---- rising-edge detect -> pulse + toggle ----
    reg stable_d;
    always @(posedge clk_1khz or posedge rst) begin
        if (rst) begin
            stable_d   <= 1'b0;
            btn_pulse  <= 1'b0;
            btn_toggle <= 1'b0;
        end else begin
            stable_d  <= stable;
            btn_pulse <= stable & ~stable_d;
            if (stable & ~stable_d)
                btn_toggle <= ~btn_toggle;
        end
    end

endmodule
