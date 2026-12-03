// pwm_core_tb.v
// Counts how many of 8 consecutive clock cycles each PWM output is high.
// period = 7 -> eff_period = 8, so duty 2/4/6 must give exactly 2/4/6 highs.
`timescale 1ns/1ps
module pwm_core_tb;
    reg clk = 0, rst_n = 0;
    always #10 clk = ~clk;                 // 50 MHz

    reg  [7:0] period = 8'd7;              // eff_period = 8
    reg  [7:0] dr = 8'd2, dg = 8'd4, db = 8'd6;
    wire pr, pg, pb;

    pwm_core dut(.clk(clk), .rst_n(rst_n), .period(period),
                 .duty_r(dr), .duty_g(dg), .duty_b(db),
                 .pwm_r(pr), .pwm_g(pg), .pwm_b(pb));

    integer i, hr, hg, hb;
    integer errors = 0;

    task measure(input [7:0] p, input [7:0] d_r, input [7:0] d_g, input [7:0] d_b,
                 input integer n, input integer e_r, input integer e_g, input integer e_b);
        begin
            period = p; dr = d_r; dg = d_g; db = d_b;
            @(posedge clk);                // let the new values settle
            hr = 0; hg = 0; hb = 0;
            for (i = 0; i < n; i = i + 1) begin
                @(posedge clk);
                hr = hr + pr; hg = hg + pg; hb = hb + pb;
            end
            $display("period=%0d duty=(%0d,%0d,%0d) -> R=%0d/%0d G=%0d/%0d B=%0d/%0d  (expected %0d,%0d,%0d)",
                     p, d_r, d_g, d_b, hr, n, hg, n, hb, n, e_r, e_g, e_b);
            if (hr !== e_r || hg !== e_g || hb !== e_b) errors = errors + 1;
        end
    endtask

    initial begin
        #100 rst_n = 1;

        // Case 1: the handout case.
        measure(8'd7, 8'd2, 8'd4, 8'd6, 8, 2, 4, 6);

        // Case 2: 0% and clamping. duty 255 with eff_period 8 clamps to 7/8.
        measure(8'd7, 8'd0, 8'd8, 8'd255, 8, 0, 7, 7);

        // Case 3: coarser resolution still tracks duty.
        measure(8'd15, 8'd4, 8'd8, 8'd12, 16, 4, 8, 12);

        if (errors == 0) $display("PWM_CORE_TB: PASS");
        else             $display("PWM_CORE_TB: FAIL (%0d case(s))", errors);
        $finish;
    end
endmodule
