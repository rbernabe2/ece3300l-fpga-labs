`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////
// ECE3300L Lab 6 - seg7_scan.v
//   3-digit time-multiplexed seven-segment scanner (Nexys A7).
//     AN and SEG are ACTIVE LOW on this board.
//     d0 -> AN0 (result[3:0])
//     d1 -> AN1 (result[7:4])
//     d2 -> AN2 (ctrl_nibble)
//
//   DIV = 32768 -> one digit every 32768/100MHz = 327.7 us
//               -> digit rate  ~3.05 kHz
//               -> full-frame refresh ~1.02 kHz  (the "~1 kHz scan")
//   Override DIV in simulation (e.g. #(.DIV(8))) so it runs fast.
//////////////////////////////////////////////////////////////////////////////
module seg7_scan #(
    parameter integer DIV = 32768
) (
    input  wire       clk,       // 100 MHz
    input  wire       reset_n,   // active low
    input  wire [3:0] d0,        // digit shown on AN0
    input  wire [3:0] d1,        // digit shown on AN1
    input  wire [3:0] d2,        // digit shown on AN2
    output reg  [2:0] an,        // active-low digit enables
    output reg  [6:0] seg        // active-low segments {g,f,e,d,c,b,a}
);

    reg [15:0] tick_cnt;
    reg [1:0]  state;
    wire       tick = (tick_cnt == DIV-1);

    // ---- scan timing ------------------------------------------------------
    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            tick_cnt <= 16'd0;
            state    <= 2'd0;
        end else if (tick) begin
            tick_cnt <= 16'd0;
            state    <= (state == 2'd2) ? 2'd0 : state + 2'd1;
        end else begin
            tick_cnt <= tick_cnt + 16'd1;
        end
    end

    // ---- digit select (one anode low at a time) ---------------------------
    reg [3:0] digit;
    always @(*) begin
        case (state)
            2'd0: begin an = 3'b110; digit = d0; end   // AN0 on
            2'd1: begin an = 3'b101; digit = d1; end   // AN1 on
            2'd2: begin an = 3'b011; digit = d2; end   // AN2 on
            default: begin an = 3'b111; digit = 4'h0; end
        endcase
    end

    // ---- hex -> seven-segment decoder (active low) ------------------------
    always @(*) begin
        case (digit)                 //          gfedcba
            4'h0: seg = 7'b1000000;
            4'h1: seg = 7'b1111001;
            4'h2: seg = 7'b0100100;
            4'h3: seg = 7'b0110000;
            4'h4: seg = 7'b0011001;
            4'h5: seg = 7'b0010010;
            4'h6: seg = 7'b0000010;
            4'h7: seg = 7'b1111000;
            4'h8: seg = 7'b0000000;
            4'h9: seg = 7'b0010000;
            4'hA: seg = 7'b0001000;
            4'hB: seg = 7'b0000011;
            4'hC: seg = 7'b1000110;
            4'hD: seg = 7'b0100001;
            4'hE: seg = 7'b0000110;
            4'hF: seg = 7'b0001110;
            default: seg = 7'b1111111;
        endcase
    end

endmodule
