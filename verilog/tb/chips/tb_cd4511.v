/*
[PT-BR]
    Teste individual do chip cd4511

[EN-US]
    Individual test of the chip cd4511

*/

`timescale 1ns/1ps

module tb_cd4511;
    reg  [3:0] bcd_in = 0;
    reg        latch_enable = 0;    // 0 = transparent
    reg        blank = 1;           // active low
    reg        lamp_test = 1;       // active low
    wire [6:0] seg_out;


    //
    // CHIP UNDER TEST
    //

    cd4511 u_cd4511 (
        .bcd_in       (bcd_in),
        .latch_enable (latch_enable),
        .blank        (blank),
        .lamp_test    (lamp_test),
        .seg_out      (seg_out)
    );


    //
    // SHOW THE STEP AND WAIT FOR ENTER
    //

    task printChip(input [8*32:1] description);
        integer c;
        begin
            #1;
            $write("\033[2J\033[H");
            $display("Step: %0s", description);
            $display("BCD: %0d  LE: %b  BL: %b  LT: %b", bcd_in, latch_enable, blank, lamp_test);
            $display("CD4511: %b", seg_out[0],  seg_out[1],  seg_out[2],  seg_out[3],  seg_out[4],  seg_out[5],  seg_out[6]);
            $write("\nPress 'ENTER' to next test case ");
            $fflush;

            c = $fgetc(32'h8000_0000);
            while (c != "\n" && c != -1) begin
                c = $fgetc(32'h8000_0000);
            end
            if (c == -1) begin
                $finish(0);
            end
        end
    endtask


    //
    // TEST CASES
    //

    integer i;

    initial begin
        forever begin
            lamp_test = 0;
            printChip("lamp test: all segments on");
            lamp_test = 1;

            for (i = 0; i < 10; i = i + 1) begin
                bcd_in = i;
                printChip("digit");
            end

            blank = 0;
            printChip("blank: all segments off");
            blank = 1;

            bcd_in = 3; #1; latch_enable = 1; #1; bcd_in = 8;
            printChip("latch: must keep showing 3");
            latch_enable = 0;
        end
    end

endmodule