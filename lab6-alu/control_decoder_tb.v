`timescale 1ns / 1ps
//  Sweeps all 16 switch combinations and checks the packed nibble order.
module control_decoder_tb;

    reg        sw5, sw6, sw7, sw8;
    wire [3:0] ctrl_nibble;
    integer    i, errors = 0;

    control_decoder dut (.sw5(sw5), .sw6(sw6), .sw7(sw7), .sw8(sw8),
                         .ctrl_nibble(ctrl_nibble));

    initial begin
        $display("=== control_decoder_tb ===");
        for (i = 0; i < 16; i = i + 1) begin
            {sw8, sw7, sw6, sw5} = i[3:0];
            #5;
            $display("SW8=%b SW7=%b SW6=%b SW5=%b -> nibble=%b (hex %h)",
                     sw8, sw7, sw6, sw5, ctrl_nibble, ctrl_nibble);
            if (ctrl_nibble !== i[3:0]) begin
                $display("ERROR: expected %b", i[3:0]);
                errors = errors + 1;
            end
        end
        if (errors == 0) $display("control_decoder: ALL CHECKS PASSED");
        else             $display("control_decoder: %0d ERROR(S)", errors);
        $finish;
    end

endmodule
