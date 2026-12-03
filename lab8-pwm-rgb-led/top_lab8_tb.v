// top_lab8_tb.v
// Walks the whole board sequence in simulation: reset, then four LOAD presses
// with different switch values, checking the slot LEDs and the stored registers
// after each press. The dividers are shrunk via parameters so this runs in
// microseconds instead of the ~100 ms the real 1 kHz design would need.
`timescale 1ns/1ps
module top_lab8_tb;

    reg clk = 0;
    always #5 clk = ~clk;                 // 100 MHz

    reg        btnc_n = 0;                // active-low reset, held asserted
    reg        btnr   = 0;
    reg  [7:0] sw     = 8'd0;
    wire [3:0] led;
    wire       rgb_r, rgb_g, rgb_b;

    top_lab8 #(
        .INPUT_HZ    (100_000_000),
        .TICK1_HZ    ( 10_000_000),       // "clk_1k" = 10 MHz here
        .PWM_HZ      ( 50_000_000),       // "clk_pwm" = 50 MHz here
        .STABLE_TICKS(2),
        .ACTIVE_LOW  (0)
    ) dut (
        .clk100mhz(clk), .btnc_n(btnc_n), .btnr(btnr), .sw(sw),
        .led(led), .rgb_r(rgb_r), .rgb_g(rgb_g), .rgb_b(rgb_b)
    );

    integer errors = 0;

    task check_led(input [3:0] expect_led, input [255:0] label);
        begin
            if (led !== expect_led) begin
                $display("  [FAIL] %0s led = %b, expected %b", label, led, expect_led);
                errors = errors + 1;
            end else
                $display("  [ ok ] %0s led = %b", label, led);
        end
    endtask

    task check_reg(input [7:0] got, input [7:0] expect_val, input [255:0] label);
        begin
            if (got !== expect_val) begin
                $display("  [FAIL] %0s = %0d, expected %0d", label, got, expect_val);
                errors = errors + 1;
            end else
                $display("  [ ok ] %0s = %0d", label, got);
        end
    endtask

    task press_load(input [7:0] value);
        begin
            sw = value;
            #200;
            btnr = 1'b1;  #1000;           // hold well past STABLE_TICKS
            btnr = 1'b0;  #1000;
        end
    endtask

    initial begin
        $display("--- top_lab8 load sequence ---");
        #200 btnc_n = 1'b1;                // release reset
        #200;
        check_led(4'b0001, "reset:");
        check_reg(dut.reg_res, 8'd63, "reg_res default");

        press_load(8'd8);
        check_led(4'b0010, "press1:");
        check_reg(dut.reg_res, 8'd8, "reg_res");

        press_load(8'd128);
        check_led(4'b0100, "press2:");
        check_reg(dut.reg_r, 8'd128, "reg_r");

        press_load(8'd64);
        check_led(4'b1000, "press3:");
        check_reg(dut.reg_g, 8'd64, "reg_g");

        press_load(8'd200);
        check_led(4'b0001, "press4:");
        check_reg(dut.reg_b, 8'd200, "reg_b");

        measure_duty;

        if (errors == 0) $display("TOP_LAB8_TB: PASS");
        else             $display("TOP_LAB8_TB: FAIL (%0d check(s))", errors);
        $finish;
    end

    // With RES = 8 the effective period is 9 ticks. duty_r = 128 and duty_b = 200
    // both clamp to 8, duty_g = 64 clamps to 8 as well -> every channel sits at
    // 8/9. This is exactly why the handout tells you to retry with RES = 200:
    // a duty value larger than RES carries no color information.
    integer k, n_r, n_g, n_b;
    task measure_duty;
        begin
            n_r = 0; n_g = 0; n_b = 0;
            for (k = 0; k < 90; k = k + 1) begin
                @(posedge dut.clk_pwm);
                n_r = n_r + rgb_r; n_g = n_g + rgb_g; n_b = n_b + rgb_b;
            end
            $display("  duty over 90 pwm ticks (RES=8): R=%0d/90 G=%0d/90 B=%0d/90", n_r, n_g, n_b);
            $display("  (all clamped to 8/9 = 80/90 because each duty > RES)");
        end
    endtask
endmodule
