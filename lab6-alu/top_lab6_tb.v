`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////
// ECE3300L Lab 6 - top_lab6_tb.v
//   System-level, self-checking test: reset, both count directions, all four
//   ALU control codes (including subtract underflow wrap), and the control
//   nibble.  SW[4:0] = 29 selects count[2] so clk_div has an 80 ns period,
//   which keeps the simulation short but still edge-accurate.
//////////////////////////////////////////////////////////////////////////////
module top_lab6_tb;

    reg         CLK100MHZ = 0;
    reg  [8:0]  SW   = 9'b0;
    reg         BTN0 = 0;
    wire [7:0]  LED, AN;
    wire [6:0]  SEG;
    wire        DP;
    integer     errors = 0;

    top_lab6 dut (
        .CLK100MHZ(CLK100MHZ), .SW(SW), .BTN0(BTN0),
        .LED(LED), .AN(AN), .SEG(SEG), .DP(DP)
    );

    always #5 CLK100MHZ = ~CLK100MHZ;      // 100 MHz

    wire [3:0] units = LED[3:0];           // LED[3:0] = units counter
    wire [3:0] tens  = LED[7:4];           // LED[7:4] = tens counter

    // advance N divided-clock edges, then settle
    task step(input integer n);
        integer k;
        begin
            for (k = 0; k < n; k = k + 1) @(posedge dut.clk_div);
            #1;
        end
    endtask

    task expect(input [3:0] eu, input [3:0] et, input [7:0] er, input [127:0] tag);
        begin
            $display("%0s: units=%0d tens=%0d result=0x%02h nibble=%b",
                     tag, units, tens, dut.result, dut.ctrl_nibble);
            if (units !== eu || tens !== et || dut.result !== er) begin
                $display("  ERROR expected units=%0d tens=%0d result=0x%02h",
                         eu, et, er);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        $display("=== top_lab6_tb ===");

        SW[4:0] = 5'd29;      // clk_div = count[2], 80 ns period
        SW[6:5] = 2'b00;      // ALU = add
        SW[7]   = 1'b1;       // units up
        SW[8]   = 1'b1;       // tens  up

        // ---- 1. reset -----------------------------------------------------
        BTN0 = 1; #200;
        expect(4'd0, 4'd0, 8'h00, "RESET");
        BTN0 = 0;

        // ---- 2. both counters up, ADD -------------------------------------
        step(4);
        expect(4'd4, 4'd4, 8'h08, "ADD 4+4");

        // ---- 3. tens counts DOWN ------------------------------------------
        SW[8] = 1'b0;
        step(3);
        expect(4'd7, 4'd1, 8'h08, "ADD 7+1");

        // ---- 4. SUBTRACT, normal ------------------------------------------
        SW[6:5] = 2'b01; #1;
        expect(4'd7, 4'd1, 8'h06, "SUB 7-1");

        // ---- 5. SUBTRACT, underflow wrap (B > A) --------------------------
        SW[7] = 1'b0;         // units down
        SW[8] = 1'b1;         // tens  up
        step(5);
        expect(4'd2, 4'd6, 8'hFC, "SUB 2-6 wrap");

        // ---- 6. illegal ALU codes -> result = 0 ---------------------------
        SW[6:5] = 2'b10; #1;
        expect(4'd2, 4'd6, 8'h00, "CTRL=10");
        SW[6:5] = 2'b11; #1;
        expect(4'd2, 4'd6, 8'h00, "CTRL=11");

        // ---- 7. down-count wrap through zero ------------------------------
        SW[6:5] = 2'b00;      // back to add
        step(3);              // units 2->1->0->9 , tens 6->7->8->9
        expect(4'd9, 4'd9, 8'h12, "ADD 9+9 = 0x12");

        // ---- 8. control nibble --------------------------------------------
        SW[8]=1'b1; SW[7]=1'b1; SW[6]=1'b0; SW[5]=1'b1; #1;
        if (dut.ctrl_nibble !== 4'b1101) begin
            $display("ERROR ctrl_nibble=%b expected 1101", dut.ctrl_nibble);
            errors = errors + 1;
        end else
            $display("CTRL NIBBLE: %b -> AN2 shows 'd'", dut.ctrl_nibble);

        // ---- 9. reset during operation ------------------------------------
        BTN0 = 1; #30;
        if (units !== 0 || tens !== 0) begin
            $display("ERROR async reset failed"); errors = errors + 1;
        end else
            $display("ASYNC RESET: units=%0d tens=%0d", units, tens);
        BTN0 = 0;

        // ---- 10. let the 7-seg scanner run --------------------------------
        #500;
        $display("AN=%b SEG=%b (one anode low at a time)", AN, SEG);

        if (errors == 0) $display("top_lab6: ALL CHECKS PASSED");
        else             $display("top_lab6: %0d ERROR(S)", errors);
        $finish;
    end

endmodule
