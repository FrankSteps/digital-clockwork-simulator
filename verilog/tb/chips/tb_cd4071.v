/*
[PT-BR]
    Teste individual do chip CD4071 (quatro portas OR de 2 entradas). Este testbench aplica combinações
    de 4 bits nas entradas A e B e exibe a saída C. Pressione 'ENTER' para avançar pelos casos de teste
    e 'Ctrl+D' para sair.

[EN-US]
    Individual test for the CD4071 chip (quad 2-input OR gates). This testbench applies 4-bit combinations 
    to inputs A and B and displays output C. Press 'ENTER' to advance through the test cases and 'Ctrl+D' 
    to exit.
*/

`timescale 1ns/1ps

module tb_cd4071;
    reg  [3:0] a, b;
    wire [3:0] c;


    //
    // CHIP UNDER TEST
    //

    cd4071 u_cd4071 (
        .a (a),
        .b (b),
        .c (c)
    );


    //
    // SHOW THE STEP AND WAIT FOR ENTER
    //

    task printChip;
        integer k;
        begin
            #1;
            $write("\033[2J\033[H");
            $display("A: %b  B: %b", a, b);
            $display("CD4071: C = %b", c);
            $write("\nPress 'ENTER' to next test case ");
            $fflush;

            k = $fgetc(32'h8000_0000);
            while (k != "\n" && k != -1) begin
                k = $fgetc(32'h8000_0000);
            end
            if (k == -1) begin
                $finish(0);
            end
        end
    endtask


    //
    // TEST CASES
    //

    initial begin
        forever begin
            a = 4'b0000; b = 4'b0000; printChip;
            a = 4'b0000; b = 4'b1111; printChip;
            a = 4'b1111; b = 4'b0000; printChip;
            a = 4'b1111; b = 4'b1111; printChip;
            a = 4'b1100; b = 4'b1010; printChip;
        end
    end

endmodule