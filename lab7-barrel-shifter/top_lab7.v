`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////
// ECE3300L Lab 7 - top_lab7.v          Target: Nexys A7-100T (XC7A100T-1CSG324C)
//
//   SW[15:0]  -> raw 16-bit word into the barrel shifter
//   BTNU      -> DIR   toggle  (0 = left, 1 = right)
//   BTND      -> ROT   toggle  (0 = logical shift, 1 = rotate)
//   BTNL      -> SHAMT[1] toggle
//   BTNR      -> SHAMT[0] toggle
//   BTNC      -> +1 on the shamt[3:2] counter (cycles the coarse shift amount)
//   CPU_RESETN-> asynchronous reset (red button, active LOW)
//
//   AN0..AN3  -> 4 hex nibbles of the result      AN4..AN7 blanked
//   LED[3:0]=SHAMT  LED[4]=ROT  LED[5]=DIR  LED[6]=2 Hz heartbeat  LED[7]=RST
//
// ---------------------------------------------------------------------------
// NOTE ON RESET: the handout says BTNC is the async reset AND that BTNC
// increments the shamt counter.  Those cannot both be true, so BTNC drives the
// counter (needed for the "cycle 0..15" demo) and the dedicated CPU_RESETN
// button is the reset.  Flip USE_BTNC_AS_RESET to 1 if your TA wants BTNC to
// be the reset instead.
// ---------------------------------------------------------------------------
//////////////////////////////////////////////////////////////////////////////

module top_lab7 #(
    parameter integer DIV_1KHZ      = 50_000,  // shrink these in simulation
    parameter integer DIV_2HZ       = 500,
    parameter integer STABLE_MS     = 10,
    parameter         LATCH_AT_2HZ  = 1'b1     // 0 -> pure combinational path
)(
    input  wire        CLK100MHZ,
    input  wire        CPU_RESETN,   // active low
    input  wire [15:0] SW,
    input  wire        BTNC,
    input  wire        BTNU,
    input  wire        BTND,
    input  wire        BTNL,
    input  wire        BTNR,
    output wire [15:0] LED,
    output wire [7:0]  AN,
    output wire [6:0]  SEG,          // SEG[0]=CA ... SEG[6]=CG, active low
    output wire        DP
);

    localparam USE_BTNC_AS_RESET = 1'b0;

    wire rst = USE_BTNC_AS_RESET ? BTNC : ~CPU_RESETN;   // async, active high

    // ------------------------------------------------------------------
    // 1. Clocks
    // ------------------------------------------------------------------
    wire clk_1khz, clk_2hz;

    clock_divider_fixed #(
        .DIV_1KHZ (DIV_1KHZ),
        .DIV_2HZ  (DIV_2HZ)
    ) u_div (
        .clk_100mhz (CLK100MHZ),
        .rst        (rst),
        .clk_1khz   (clk_1khz),
        .clk_2hz    (clk_2hz)
    );

    // ------------------------------------------------------------------
    // 2. Debounced / latched control buttons
    // ------------------------------------------------------------------
    wire dir_t, rot_t, sh1_t, sh0_t;
    wire btnc_pulse;

    debounce_toggle #(.STABLE_MS(STABLE_MS)) u_btnu (
        .clk_1khz(clk_1khz), .rst(rst), .btn_raw(BTNU),
        .btn_toggle(dir_t), .btn_pulse(), .btn_level());

    debounce_toggle #(.STABLE_MS(STABLE_MS)) u_btnd (
        .clk_1khz(clk_1khz), .rst(rst), .btn_raw(BTND),
        .btn_toggle(rot_t), .btn_pulse(), .btn_level());

    debounce_toggle #(.STABLE_MS(STABLE_MS)) u_btnl (
        .clk_1khz(clk_1khz), .rst(rst), .btn_raw(BTNL),
        .btn_toggle(sh1_t), .btn_pulse(), .btn_level());

    debounce_toggle #(.STABLE_MS(STABLE_MS)) u_btnr (
        .clk_1khz(clk_1khz), .rst(rst), .btn_raw(BTNR),
        .btn_toggle(sh0_t), .btn_pulse(), .btn_level());

    debounce_toggle #(.STABLE_MS(STABLE_MS)) u_btnc (
        .clk_1khz(clk_1khz), .rst(rst), .btn_raw(BTNC),
        .btn_toggle(), .btn_pulse(btnc_pulse), .btn_level());

    // ------------------------------------------------------------------
    // 3. Shift amount:  [3:2] from the counter, [1:0] from the toggles
    // ------------------------------------------------------------------
    wire [1:0] shamt_hi;

    shamt_counter u_shcnt (
        .clk_1khz  (clk_1khz),
        .rst       (rst),
        .inc_pulse (btnc_pulse),
        .shamt_hi  (shamt_hi)
    );

    wire [3:0] shamt = {shamt_hi, sh1_t, sh0_t};
    wire       dir   = dir_t;
    wire       rot   = rot_t;

    // ------------------------------------------------------------------
    // 4. The barrel shifter itself (combinational)
    // ------------------------------------------------------------------
    wire [15:0] barrel_out;

    barrel_shifter16 u_barrel (
        .data_in  (SW),
        .shamt    (shamt),
        .dir      (dir),
        .rotate   (rot),
        .data_out (barrel_out)
    );

    // Re-time the result at 2 Hz so the eye (and the camera) can follow each
    // change.  Set LATCH_AT_2HZ = 0 for the plain "assign result = barrel_out".
    reg [15:0] barrel_q;
    always @(posedge clk_2hz or posedge rst) begin
        if (rst) barrel_q <= 16'h0000;
        else     barrel_q <= barrel_out;
    end

    wire [15:0] result_word = LATCH_AT_2HZ ? barrel_q : barrel_out;

    // ------------------------------------------------------------------
    // 5. Display: 4 hex nibbles on AN0-AN3, AN4-AN7 dark
    // ------------------------------------------------------------------
    seg7_scan8 u_scan (
        .clk_1khz (clk_1khz),
        .rst      (rst),
        .hex      ({16'h0000, result_word}),
        .blank    (8'b1111_0000),
        .dp_in    (8'b0000_0000),
        .an       (AN),
        .seg      (SEG),
        .dp       (DP)
    );

    // ------------------------------------------------------------------
    // 6. Debug LEDs
    // ------------------------------------------------------------------
    assign LED = {8'h00, rst, clk_2hz, dir, rot, shamt};

endmodule
