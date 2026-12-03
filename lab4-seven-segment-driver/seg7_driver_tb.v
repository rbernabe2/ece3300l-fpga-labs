`timescale 1ns / 1ps
//======================================================================
// seg7_driver_tb.v
// Behavioral testbench for seg7_driver.
// Applies two SW patterns and lets the internal refresh counter cycle
// through all 8 digit time-slots so you can verify Cnode + AN in the
// waveform viewer.
//
// NOTE: s = tmp[19:17], so a full 8-digit sweep takes ~10.5 ms of sim
// time. If that is too slow, temporarily change the tap in seg7_driver
// to e.g. tmp[5:3] for simulation only, then run for a few microseconds.
//======================================================================
module seg7_driver_tb;
    reg         clk;
    reg         rst_n;
    reg  [31:0] SW;
    wire [6:0]  Cnode;
    wire        dp;
    wire [7:0]  AN;

    // Device under test
    seg7_driver uut (
        .clk   (clk),
        .rst_n (rst_n),
        .SW    (SW),
        .Cnode (Cnode),
        .dp    (dp),
        .AN    (AN)
    );

    // 100 MHz clock -> 10 ns period
    initial clk = 1'b0;
    always #5 clk = ~clk;

    initial begin
        // Reset
        rst_n = 1'b0;
        SW    = 32'h0000_0000;
        #20;
        rst_n = 1'b1;

        // Pattern 1: digits 0..3 = 1,2,3,4 (others blank)
        SW = 32'h0000_4321;
        #12_000_000;              // ~12 ms: sweep all 8 digits

        // Pattern 2: full hex ramp
        SW = 32'h89AB_CDEF;
        #12_000_000;

        $display("Simulation complete.");
        $finish;
    end

    // Console trace: print each time the active anode/segment changes
    initial $monitor("t=%0t ns | AN=%b | Cnode=%b | dp=%b", $time, AN, Cnode, dp);
endmodule
