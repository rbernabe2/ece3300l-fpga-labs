// debounce.v — slow-sample debouncer
// The handout version sampled every 100 MHz edge (~30 ns), far too fast to
// filter millisecond-scale mechanical bounce, so a single press could toggle
// a select bit many times. This version samples through a ~2 ms tick, so the
// button must be stable for ~6 ms before btn_clean changes. Same ports as the
// handout, so no other module needs editing.
//
// If your instructor requires the exact handout debounce, replace the body
// with the original 3-bit shift register clocked directly on clk.
module debounce #(
    parameter DIV = 200_000   // 200_000 * 10 ns = 2 ms per sample @ 100 MHz
)(
    input      clk,
    input      btn_in,
    output reg btn_clean
);
    reg [17:0] cnt       = 0;  // 2^18 = 262144 > 200000
    reg        tick      = 0;
    reg [2:0]  shift_reg = 0;

    always @(posedge clk) begin
        // generate a slow sampling tick
        if (cnt == DIV-1) begin
            cnt  <= 0;
            tick <= 1;
        end else begin
            cnt  <= cnt + 1;
            tick <= 0;
        end

        // only shift on the slow tick: 3 stable samples ~= 6 ms
        if (tick) begin
            shift_reg <= {shift_reg[1:0], btn_in};
            if      (shift_reg == 3'b111) btn_clean <= 1;
            else if (shift_reg == 3'b000) btn_clean <= 0;
        end
    end
endmodule
