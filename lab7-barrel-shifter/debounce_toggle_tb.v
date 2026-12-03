`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////
// ECE3300L Lab 7 - debounce_toggle_tb.v
//
// Injects realistic contact bounce (random 0/1 chatter for a few ms) around
// each press and release, then verifies:
//   * btn_toggle flips exactly ONCE per press
//   * a short glitch (shorter than STABLE_MS) is completely ignored
//////////////////////////////////////////////////////////////////////////////

module debounce_toggle_tb;

    localparam integer STABLE_MS = 10;
    localparam CLK_PERIOD = 1_000_000;   // 1 ms in ns -> 1 kHz

    reg  clk = 1'b0;
    reg  rst = 1'b1;
    reg  btn = 1'b0;

    wire toggle, pulse, level;

    integer errors = 0;
    integer pulses = 0;

    debounce_toggle #(.STABLE_MS(STABLE_MS)) dut (
        .clk_1khz   (clk),
        .rst        (rst),
        .btn_raw    (btn),
        .btn_toggle (toggle),
        .btn_pulse  (pulse),
        .btn_level  (level)
    );

    always #(CLK_PERIOD/2) clk = ~clk;

    // count clean press events
    always @(posedge clk) if (pulse) pulses = pulses + 1;

    // ---- bouncy press: chatter for BOUNCE_MS, then settle to `val` ----
    task bounce_to;
        input val;
        input integer bounce_ms;
        integer k;
        begin
            for (k = 0; k < bounce_ms; k = k + 1) begin
                btn = $random;
                #(CLK_PERIOD/3);
                btn = ~btn;
                #(CLK_PERIOD*2/3);
            end
            btn = val;
        end
    endtask

    task press;                      // full press + release with bounce
        begin
            bounce_to(1'b1, 6);
            #(CLK_PERIOD*40);        // hold 40 ms
            bounce_to(1'b0, 6);
            #(CLK_PERIOD*40);
        end
    endtask

    reg prev_toggle;

    initial begin
        #(CLK_PERIOD*3) rst = 1'b0;
        #(CLK_PERIOD*5);

        // ---- three clean presses ----
        prev_toggle = toggle;
        press;
        if (toggle === prev_toggle) begin
            errors = errors + 1; $display("FAIL: press 1 did not toggle");
        end else $display("ok: press 1 toggled -> %b", toggle);

        prev_toggle = toggle;
        press;
        if (toggle === prev_toggle) begin
            errors = errors + 1; $display("FAIL: press 2 did not toggle");
        end else $display("ok: press 2 toggled -> %b", toggle);

        prev_toggle = toggle;
        press;
        if (toggle === prev_toggle) begin
            errors = errors + 1; $display("FAIL: press 3 did not toggle");
        end else $display("ok: press 3 toggled -> %b", toggle);

        if (pulses != 3) begin
            errors = errors + 1;
            $display("FAIL: expected 3 clean pulses, saw %0d", pulses);
        end else $display("ok: exactly 3 clean pulses for 3 presses");

        // ---- short glitch, must be ignored ----
        prev_toggle = toggle;
        btn = 1'b1; #(CLK_PERIOD*3); btn = 1'b0;   // 3 ms < STABLE_MS
        #(CLK_PERIOD*40);
        if (toggle !== prev_toggle) begin
            errors = errors + 1; $display("FAIL: 3 ms glitch got through");
        end else $display("ok: 3 ms glitch rejected");

        $display("--------------------------------------------------");
        $display("debounce_toggle_tb : %0d errors -> %s",
                  errors, (errors == 0) ? "ALL PASS" : "FAILED");
        $display("--------------------------------------------------");
        $finish;
    end

endmodule
