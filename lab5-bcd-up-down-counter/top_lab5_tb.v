`timescale 1ns/1ps
module top_lab5_tb;

    reg        CLK;
    reg  [4:0] SW;
    reg        BTN0;
    reg        BTN1;
    wire [1:0] AN;
    wire [6:0] SEG;
    wire [12:0] LED;

    top_lab5 dut (
        .CLK  (CLK),
        .SW   (SW),
        .BTN0 (BTN0),
        .BTN1 (BTN1),
        .AN   (AN),
        .SEG  (SEG),
        .LED  (LED)
    );

    // 100 MHz board clock -> 10 ns period. THIS is what was missing:
    // something has to actually drive CLK, or it just sits at Z.
    initial CLK = 0;
    always #5 CLK = ~CLK;

    initial begin
        $dumpfile("top_lab5_tb.vcd");
        $dumpvars(0, top_lab5_tb);

        // Pick a fast SW setting so we don't have to wait forever
        // in simulation to see the BCD digits change.
        SW   = 5'd31;   // fastest clk_div
        BTN1 = 1'b1;    // count up

        // Pulse reset: BTN0=1 means the button IS pressed (active-high
        // physical button), which asserts the internal rst_n = ~BTN0.
        BTN0 = 1'b1;    // pressed -> reset asserted
        #50;
        BTN0 = 1'b0;    // released -> reset deasserted, counting begins

        // Let it count up for a while
        #5000;
        $display("After counting up: units=%0d tens=%0d LED=%b", dut.units_bcd, dut.tens_bcd, LED);

        // Flip direction and count down
        BTN1 = 1'b0;
        #5000;
        $display("After counting down: units=%0d tens=%0d LED=%b", dut.units_bcd, dut.tens_bcd, LED);

        // Test reset again mid-count
        BTN0 = 1'b1;    // press again
        #50;
        if (dut.units_bcd == 0 && dut.tens_bcd == 0)
            $display("PASS: reset works mid-count");
        else
            $display("FAIL: reset did not clear digits");
        BTN0 = 1'b0;    // release

        #2000;
        $finish;
    end

endmodule
