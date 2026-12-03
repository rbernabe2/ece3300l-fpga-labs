// top_lab8.v
// Stage 6 - integration.
//
// Parameters are exposed only so the top-level testbench can shrink the clock
// dividers; the defaults are exactly the board values from the handout.
// ACTIVE_LOW defaults to 0 because the Nexys A7 RGB LEDs are active HIGH.
//
// btnc_n is the reset and is ACTIVE LOW - map it to CPU_RESETN (pin C12), the
// red button. Do NOT map it to BTNC (N17): BTNC is active high, so the design
// would sit in reset forever unless you held the button down.
`timescale 1ns/1ps
module top_lab8 #(
    parameter integer INPUT_HZ     = 100_000_000,
    parameter integer TICK1_HZ     = 1_000,
    parameter integer PWM_HZ       = 20_000,
    parameter integer STABLE_TICKS = 20,
    parameter integer ACTIVE_LOW   = 0
)(
    input  wire        clk100mhz,
    input  wire        btnc_n,      // CPU_RESETN, active low
    input  wire        btnr,        // LOAD button
    input  wire [7:0]  sw,
    output wire [3:0]  led,
    output wire        rgb_r, rgb_g, rgb_b
);
    wire rst_n = btnc_n;
    wire clk_1k, clk_pwm;

    clock_divider_fixed #(.INPUT_HZ(INPUT_HZ), .TICK1_HZ(TICK1_HZ), .PWM_HZ(PWM_HZ))
        u_div(.clk_in(clk100mhz), .rst_n(rst_n), .clk_1k(clk_1k), .clk_pwm(clk_pwm));

    wire load_pulse;
    debounce_onepulse #(.STABLE_TICKS(STABLE_TICKS))
        u_db(.clk(clk_1k), .rst_n(rst_n), .din(btnr), .pulse(load_pulse));

    wire [1:0] slot;
    wire [3:0] slot_oh;
    wire wr_res, wr_r, wr_g, wr_b;
    load_fsm u_fsm(
        .clk(clk_1k), .rst_n(rst_n), .load_pulse(load_pulse),
        .slot(slot), .slot_onehot(slot_oh),
        .wr_res(wr_res), .wr_r(wr_r), .wr_g(wr_g), .wr_b(wr_b)
    );
    assign led = slot_oh;

    // ---- register file (1 kHz domain) ----
    reg [7:0] reg_res, reg_r, reg_g, reg_b;
    always @(posedge clk_1k or negedge rst_n) begin
        if (!rst_n) begin reg_res<=8'd63; reg_r<=0; reg_g<=0; reg_b<=0; end
        else begin
            if (wr_res) reg_res <= sw;
            if (wr_r)   reg_r   <= sw;
            if (wr_g)   reg_g   <= sw;
            if (wr_b)   reg_b   <= sw;
        end
    end

    // ---- 1 kHz -> 20 kHz clock domain crossing (two flip-flops) ----
    reg [7:0] res_q1,res_q2,r_q1,r_q2,g_q1,g_q2,b_q1,b_q2;
    always @(posedge clk_pwm or negedge rst_n) begin
        if (!rst_n) begin
            res_q1<=0; res_q2<=0; r_q1<=0; r_q2<=0;
            g_q1<=0; g_q2<=0; b_q1<=0; b_q2<=0;
        end else begin
            res_q1<=reg_res; res_q2<=res_q1;
            r_q1<=reg_r; r_q2<=r_q1;
            g_q1<=reg_g; g_q2<=g_q1;
            b_q1<=reg_b; b_q2<=b_q1;
        end
    end

    wire pwm_r, pwm_g, pwm_b;
    pwm_core u_pwm(.clk(clk_pwm), .rst_n(rst_n),
                   .period(res_q2), .duty_r(r_q2), .duty_g(g_q2), .duty_b(b_q2),
                   .pwm_r(pwm_r), .pwm_g(pwm_g), .pwm_b(pwm_b));

    rgb_led_driver #(.ACTIVE_LOW(ACTIVE_LOW)) u_led(
        .pwm_r(pwm_r), .pwm_g(pwm_g), .pwm_b(pwm_b),
        .led_r(rgb_r), .led_g(rgb_g), .led_b(rgb_b));
endmodule
