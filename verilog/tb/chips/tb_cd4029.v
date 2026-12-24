/*
[PT-BR]
    Teste de dois CIs CD4029 em cascata. Cada vez que a tecla ENTER é pressionada, um pulso de clock é aplicado ao 
    primeiro chip. Se o primeiro chip gerar um Carry Out, o segundo chip recebe um pulso de clock, simulando a 
    contagem em cascata. O estado atual de cada chip e seu Carry Out são exibidos no terminal.

[EN-US]
    Test for two CD4029 ICs in cascade. Each time the ENTER key is pressed, a clock pulse is applied to the first 
    chip. If the first chip generates a Carry Out, the second chip receives a clock pulse, simulating cascade counting.
    The current state of each chip and its Carry Out are displayed in the terminal.
*/

`timescale 1ps/1ps

module tb_cd4029;
    reg         clock;
    reg         carry_in1, carry_in2;
    reg         preset_enable1, preset_enable2;
    reg         up_down1, up_down2;
    reg         binary_decade1, binary_decade2;
    reg  [3:0]  preset_data1, preset_data2;
    wire [3:0]  q1, q2;
    wire        carry_out1, carry_out2; 


    //
    // CHIP UNDER TEST
    //

    cd4029 u_cd4029_a (
        .clock         (clock),
        .carry_in      (carry_in1),
        .preset_enable (preset_enable1),
        .up_down       (up_down1),
        .binary_decade (binary_decade1),
        .preset_data   (preset_data1),
        .q             (q1),
        .carry_out     (carry_out1)
    );

    cd4029 u_cd4029_b (
        .clock         (clock),
        .carry_in      (carry_out1),
        .preset_enable (preset_enable2),
        .up_down       (up_down2),
        .binary_decade (binary_decade2),
        .preset_data   (preset_data2),
        .q             (q2),
        .carry_out     (carry_out2)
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

            $display("CHIP1:  %b %b %b %b  Carry Out %b", q1[3], q1[2], q1[1], q1[0], carry_out1);
            $display("CHIP2:  %b %b %b %b  Carry Out %b", q2[3], q2[2], q2[1], q2[0], carry_out2);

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
        // Configure
        clock = 0;
        carry_in1 = 1;                              // enables counting
        up_down1 = 1;       up_down2 = 1;           // counts up
        binary_decade1 = 1; binary_decade2 = 1;     // 0 to 9
        preset_data1 = 0;   preset_data2 = 0;

        // Initialize through preset
        preset_enable1 = 0; preset_enable2 = 0; #1;
        preset_enable1 = 1; preset_enable2 = 1; #1;
        preset_enable1 = 0; preset_enable2 = 0;
        printChip("preset");

        // Stimulate and observe
        forever begin
            clock = 1; #1; clock = 0;
            printChip("clock");
        end
    end

endmodule