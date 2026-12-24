/*
[PT-BR]
    Teste do CI CD4040 (contador de ondulação de 12 estágios). A cada pressionamento da tecla 'ENTER', um pulso de clock é 
    aplicado ao chip, e o estado atual de suas saídas (Q0–Q11) é exibido no terminal.

    O programa permite observar o comportamento do divisor de frequência, onde cada saída representa uma divisão sucessiva 
    do clock de entrada.

[EN-US]
    Test for the CD4040 IC (12-stage ripple counter). Each time the ENTER key is pressed, a clock pulse is applied to the chip,
    and the current state of its outputs (Q0–Q11) is displayed in the terminal.

    This program allows observation of the frequency division behavior, where each output represents a successive division of 
    the input clock.
*/

`timescale 1ps/1ps

module tb_cd4040;
    reg         clock;
    reg         reset;
    wire [11:0] q;


    cd4040 u_cd4040(
        .clock(clock),
        .reset(reset),
        .q(q)
    );


    task printChip(input [8*32:1] description);
        integer c;

        begin
            #1;
            $write("\033[2J\033[H");
            $display("Step: %0s", description);
            $display("\n %b %b %b %b %b %b %b %b %b %b %b %b ", q[11], q[10], q[9], q[8], q[7], q[6], q[5], q[4], q[3], q[2], q[1], q[0]);
            $write("\nPress 'ENTER' to next clock pulse ");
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
        #1; reset = 1; #1; reset = 0;
        printChip("reset");

        forever begin
            clock = 1; #1; clock = 0;
            printChip("clock");
        end
    end

endmodule