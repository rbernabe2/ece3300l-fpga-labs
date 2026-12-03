// seg7_scan.v
// Time-multiplexes two BCD digits onto a single 7-segment display
// using digit-enable lines AN[1:0]. Runs off the full 100 MHz clk
// (NOT clk_div) so the display refresh rate is independent of the
// counting speed -- otherwise the display would flicker or go dark
// at slow SW settings.
//
// refresh_counter[15] toggles at ~1.5 kHz (100MHz / 2^16), which is
// fast enough that the human eye sees both digits lit at once.
//
// NOTE: AN and SEG are assumed ACTIVE-LOW, which is standard on the
// Nexys A7 (a segment/digit is lit when its pin is driven to 0).
// Double check this against your board's reference manual.
module seg7_scan (
    input  wire       clk,      // 100 MHz board clock
    input  wire       rst_n,
    input  wire [3:0] digit0,   // units digit (shown on AN0)
    input  wire [3:0] digit1,   // tens digit  (shown on AN1)
    output reg  [1:0] an,       // active-low digit enables
    output reg  [6:0] seg       // active-low segments {g,f,e,d,c,b,a}
);

    reg [15:0] refresh_counter;
    reg [3:0]  bcd_value;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            refresh_counter <= 16'd0;
        else
            refresh_counter <= refresh_counter + 16'd1;
    end

    // Pick which digit is active based on the scan bit
    always @(*) begin
        if (refresh_counter[15] == 1'b0) begin
            an        = 2'b10;   // AN0 active (low), AN1 off
            bcd_value = digit0;
        end else begin
            an        = 2'b01;   // AN1 active (low), AN0 off
            bcd_value = digit1;
        end
    end

    // BCD to 7-segment decoder (active-low, common anode style)
    always @(*) begin
        case (bcd_value)
            4'd0: seg = 7'b1000000;
            4'd1: seg = 7'b1111001;
            4'd2: seg = 7'b0100100;
            4'd3: seg = 7'b0110000;
            4'd4: seg = 7'b0011001;
            4'd5: seg = 7'b0010010;
            4'd6: seg = 7'b0000010;
            4'd7: seg = 7'b1111000;
            4'd8: seg = 7'b0000000;
            4'd9: seg = 7'b0010000;
            default: seg = 7'b1111111; // all off
        endcase
    end

endmodule
