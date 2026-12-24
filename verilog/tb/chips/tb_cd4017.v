/*
[PT-BR]
    Teste individual do chip CD4017. Este programa exibe o estado atual das saídas do contador Johnson (CD4017) 
    e permite gerar manualmente o próximo pulso de clock pressionando 'ENTER'.

[EN-US]
    Individual test for the CD4017 chip. This program shows the current output state of the Johnson counter (CD4017)
    and allows manually generating the next clock pulse by pressing 'ENTER'.
*/

`timescale 1ns/1ps

module tb_cd4017;
    reg         clock = 0;
    reg         reset = 0;
    reg         clock_enable = 1;
    wire [9:0]  q;
    wire        reset_pin = reset | q[4];


    //
    // CHIP UNDER TEST
    //

    cd4017 u_cd4017 (
        .clock        (clock),
        .reset        (reset_pin),
        .clock_enable (clock_enable),
        .q            (q)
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
            $display("\n %b %b %b %b", q[0], q[1], q[2], q[3]);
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