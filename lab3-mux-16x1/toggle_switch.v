// toggle_switch.v — makes a pushbutton behave like a switch.
// Debounces the raw button, then flips 'state' once on each rising edge
// of the clean signal (btn_clean & !btn_prev).
module toggle_switch (
    input      clk,
    input      rst,
    input      btn_raw,
    output reg state
);
    wire btn_clean;
    reg  btn_prev;

    debounce db (.clk(clk), .btn_in(btn_raw), .btn_clean(btn_clean));

    always @(posedge clk) begin
        if (rst) begin
            state    <= 0;
            btn_prev <= 0;
        end else begin
            if (btn_clean && !btn_prev)
                state <= ~state;      // one flip per press
            btn_prev <= btn_clean;    // edge detector
        end
    end
endmodule
