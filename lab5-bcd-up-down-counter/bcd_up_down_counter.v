// bcd_up_down_counter.v
// Cascades two bcd_digit_counter instances to make a two-digit
// (00-99) up/down counter. The units digit always counts (en=1).
// The tens digit only advances (en=units_rollover) the same cycle
// the units digit wraps 9->0 (counting up) or 0->9 (counting down),
// which gives correct carry/borrow behavior.
module bcd_up_down_counter (
    input  wire       clk_div,
    input  wire       rst_n,
    input  wire       dir,      // 1 = up, 0 = down
    output wire [3:0] units,
    output wire [3:0] tens
);

    wire units_rollover;

    bcd_digit_counter units_cnt (
        .clk_div  (clk_div),
        .rst_n    (rst_n),
        .dir      (dir),
        .en       (1'b1),
        .bcd      (units),
        .rollover (units_rollover)
    );

    bcd_digit_counter tens_cnt (
        .clk_div  (clk_div),
        .rst_n    (rst_n),
        .dir      (dir),
        .en       (units_rollover),
        .bcd      (tens),
        .rollover ()            // unused; would cascade a 3rd digit
    );

endmodule
