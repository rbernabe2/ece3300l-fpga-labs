// clock_divider.v
// Free-running 32-bit counter. Each bit of the counter toggles at
// half the frequency of the bit below it, so this single counter
// gives us every divided frequency we could want (bit 0 = clk/2,
// bit 1 = clk/4, ... bit 31 = clk/2^32). The mux32x1 module picks
// which bit to actually use as clk_div.
module clock_divider (
    input  wire        clk,     // 100 MHz board clock
    input  wire        rst_n,   // active-low async reset
    output wire [31:0] cnt      // free-running counter value
);

    reg [31:0] counter;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            counter <= 32'd0;
        else
            counter <= counter + 32'd1;
    end

    assign cnt = counter;

endmodule
