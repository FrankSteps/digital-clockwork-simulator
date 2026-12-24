/*
[PT-BR]
    Teste individual do chip CD4063. Este programa compara dois números de 4 bits (A e B) e exibe
    os resultados das saídas A>B, A=B e A<B. Os valores de A e B podem ser alterados manualmente
    pressionando 'ENTER' para avançar pelos casos de teste.
    
[EN-US]
    Individual test for the CD4063 chip. This program compares two 4-bit numbers (A and B) and displays
    the results of the outputs A>B, A=B and A<B. The values of A and B can be changed manually
    by pressing 'ENTER' to advance through the test cases.
*/

`timescale 1ns/1ps

module tb_cd4063;
    reg  [3:0] A, B;
    reg        a_eq_b_in = 1;
    reg        a_gt_b_in = 0;
    reg        a_lt_b_in = 0;
    wire       a_gt_b_out, a_eq_b_out, a_lt_b_out;


    //
    // CHIP UNDER TEST
    //

    cd4063 u_cd4063 (
        .A          (A),
        .B          (B),
        .a_gt_b_in  (a_gt_b_in),
        .a_lt_b_in  (a_lt_b_in),
        .a_eq_b_in  (a_eq_b_in),
        .a_gt_b_out (a_gt_b_out),
        .a_lt_b_out (a_lt_b_out),
        .a_eq_b_out (a_eq_b_out)
    );


    //
    // SHOW THE STEP AND WAIT FOR ENTER
    //

    task printChip;
        integer c;
        begin
            #1;
            $write("\033[2J\033[H");
            $display("A: %b  B: %b", A, B);
            $display("CD4063: A>B: %b  A=B: %b  A<B: %b", a_gt_b_out, a_eq_b_out, a_lt_b_out);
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
            A = 4'd0;  B = 4'd0;  printChip;
            A = 4'd5;  B = 4'd9;  printChip;
            A = 4'd9;  B = 4'd5;  printChip;
            A = 4'd15; B = 4'd15; printChip;
        end
    end

endmodule