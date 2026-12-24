/*
[PT-BR]
    Teste individual do chip CD4013. Este programa testa os dois flip-flops D do CD4013,
    permitindo observar o comportamento das saídas Q e Q̄ ao aplicar Set, Reset e Clock
    manualmente pressionando 'ENTER' para avançar pelos casos de teste.

[EN-US]
    Individual test for the CD4013 chip. This program tests both D flip-flops of the CD4013,
    allowing observation of the Q and Q̄ output behavior when applying Set, Reset and Clock
    manually by pressing 'ENTER' to advance through the test cases.
*/

`timescale 1ns/1ps

module tb_cd4013;
    reg  d1 = 0, d2 = 0;
    reg  clock1 = 0, clock2 = 0;
    reg  set1 = 0, set2 = 0;
    reg  reset1 = 0, reset2 = 0;
    wire q1, q2, qn1, qn2;


    //
    // CHIP UNDER TEST
    //

    cd4013 u_cd4013 (
        .d1(d1),            .d2(d2),                //
        .clock1(clock1),    .clock2(clock2),        //
        .set1(set1),        .set2(set2),            //
        .reset1(reset1),    .reset2(reset2),        //
        .q1(q1),            .q2(q2),                //
        .qn1(qn1),          .qn2(qn2)               //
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
            $display("CD4013:  FF0: Q=%b nQ=%b  FF1: Q=%b nQ=%b", q1, qn1, q2, qn2);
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

    initial begin
        forever begin
            reset1 = 1; reset2 = 1; #1; reset1 = 0; reset2 = 0; #1;

            set1 = 1; #1; set1 = 0;
            printChip("FF0: set");

            reset1 = 1; #1; reset1 = 0;
            printChip("FF0: reset");

            d1 = 1; #1; clock1 = 1; #1; clock1 = 0;
            printChip("FF0: clock with data = 1");

            set2 = 1; #1; set2 = 0;
            printChip("FF1: set");

            reset2 = 1; #1; reset2 = 0;
            printChip("FF1: reset");

            d2 = 1; #1; clock2 = 1; #1; clock2 = 0;
            printChip("FF1: clock with data = 1");
        end
    end
endmodule