// top_lab5.v
// Top-level wrapper: wires CLK, SW, BTN, AN, SEG, LED to the
// clock_divider -> mux32x1 -> bcd_up_down_counter -> seg7_scan chain.
//
// NOTE on BTN0: the board button itself is active-HIGH (BTN0=1 when
// pressed). The spec calls the reset signal "Reset_n (active low)",
// meaning the internal reset used by the modules is active-low, so
// we invert the raw button here: pressing BTN0 asserts reset.
module top_lab5 (
    input  wire        CLK,
    input  wire [4:0]  SW,
    input  wire        BTN0,   // raw board button, active-high when pressed
    input  wire        BTN1,   // direction: 1 = up, 0 = down
    output wire [1:0]  AN,
    output wire [6:0]  SEG,
    output wire [12:0] LED
);

    wire        rst_n = ~BTN0;          // internal active-low reset
    wire [31:0] free_run_cnt;
    wire        clk_div;
    wire [3:0]  units_bcd, tens_bcd;

    clock_divider u_clkdiv (
        .clk   (CLK),
        .rst_n (rst_n),
        .cnt   (free_run_cnt)
    );

    mux32x1 u_mux (
        .cnt     (free_run_cnt),
        .sel     (SW),
        .clk_out (clk_div)
    );

    bcd_up_down_counter u_bcd (
        .clk_div (clk_div),
        .rst_n   (rst_n),
        .dir     (BTN1),
        .units   (units_bcd),
        .tens    (tens_bcd)
    );

    seg7_scan u_scan (
        .clk    (CLK),
        .rst_n  (rst_n),
        .digit0 (units_bcd),
        .digit1 (tens_bcd),
        .an     (AN),
        .seg    (SEG)
    );

    // LED[4:0]  = mirror of SW[4:0] for debugging
    // LED[8:5]  = units digit BCD
    // LED[12:9] = tens digit BCD
    assign LED[4:0]  = SW;
    assign LED[8:5]  = units_bcd;
    assign LED[12:9] = tens_bcd;

endmodule
