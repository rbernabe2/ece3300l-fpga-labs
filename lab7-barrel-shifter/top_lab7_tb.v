`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////
// ECE3300L Lab 7 - top_lab7_tb.v   (bonus system-level bench)
//
// The real dividers would need half a second of simulated time per display
// update, so the parameters are overridden to tiny values here.  The waveform
// from this bench is the one to screenshot for the "system integration"
// figure in the report: you can see button presses turn into DIR/ROT/SHAMT,
// the barrel result change, and the anodes scanning.
//////////////////////////////////////////////////////////////////////////////

module top_lab7_tb;

    reg         clk = 1'b0;
    reg         resetn = 1'b0;
    reg  [15:0] sw = 16'hFE01;
    reg         btnc = 0, btnu = 0, btnd = 0, btnl = 0, btnr = 0;

    wire [15:0] led;
    wire [7:0]  an;
    wire [6:0]  seg;
    wire        dp;

    top_lab7 #(
        .DIV_1KHZ  (5),
        .DIV_2HZ   (4),
        .STABLE_MS (3)
    ) dut (
        .CLK100MHZ  (clk),
        .CPU_RESETN (resetn),
        .SW         (sw),
        .BTNC       (btnc),
        .BTNU       (btnu),
        .BTND       (btnd),
        .BTNL       (btnl),
        .BTNR       (btnr),
        .LED        (led),
        .AN         (an),
        .SEG        (seg),
        .DP         (dp)
    );

    always #5 clk = ~clk;             // 100 MHz

    // NOTE: a task with an `inout reg` argument would NOT work here - Verilog
    // copies task arguments in at call time and out at return time, so the DUT
    // would never see the press.  Select the real register instead.
    localparam BC = 0, BU = 1, BD = 2, BL = 3, BR = 4;

    task press(input integer which);
        begin
            case (which)
                BC: btnc = 1'b1;  BU: btnu = 1'b1;  BD: btnd = 1'b1;
                BL: btnl = 1'b1;  BR: btnr = 1'b1;
            endcase
            #2000;                    // hold well past the debounce window
            case (which)
                BC: btnc = 1'b0;  BU: btnu = 1'b0;  BD: btnd = 1'b0;
                BL: btnl = 1'b0;  BR: btnr = 1'b0;
            endcase
            #2000;
        end
    endtask

    initial begin
        #200 resetn = 1'b1;           // release reset (active low)
        #2000;

        $display("t=%0t after reset: shamt=%b rot=%b dir=%b",
                  $time, led[3:0], led[4], led[5]);

        press(BR);                  // SHAMT[0] = 1
        $display("t=%0t after BTNR: shamt=%b", $time, led[3:0]);

        press(BL);                  // SHAMT[1] = 1  -> shamt = 0011
        $display("t=%0t after BTNL: shamt=%b", $time, led[3:0]);

        press(BU);                  // DIR = right
        $display("t=%0t after BTNU: dir=%b", $time, led[5]);

        press(BD);                  // ROT = rotate
        $display("t=%0t after BTND: rot=%b", $time, led[4]);

        press(BC);                  // shamt[3:2] = 01 -> shamt = 0111
        $display("t=%0t after BTNC: shamt=%b", $time, led[3:0]);

        press(BC);                  // shamt[3:2] = 10 -> shamt = 1011
        $display("t=%0t after BTNC: shamt=%b", $time, led[3:0]);

        #20000;
        $display("SW=%h shamt=%0d dir=%b rot=%b -> barrel_out=%h (displayed %h)",
                  sw, dut.shamt, dut.dir, dut.rot, dut.barrel_out, dut.result_word);
        $display("top_lab7_tb done - inspect the waveform for AN/SEG scanning");
        $finish;
    end

endmodule
