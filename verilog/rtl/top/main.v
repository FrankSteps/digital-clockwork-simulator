/*
[PT-BR]
    O Digital Clockwork simula a lógica do circuito de um relógio digital inspirado no projeto de Wagner Rambo (WR Kits).
    O módulo main é o topo do projeto e interliga o gerador de frequência (frequency_generator), o relógio 
    (digital_clockwork) e o alarme (digital_alarm).

    Cada chip foi modelado individualmente em um módulo separado, na pasta rtl/chips. O digital_clockwork utiliza contadores 
    (CD4029), decodificadores de sete segmentos (CD4511), portas AND (CD4081), um contador Johnson (CD4017) e um contador de 
    ondulação (CD4040). O digital_alarm utiliza flip-flops D (CD4013), comparadores de magnitude (CD4063), portas AND (CD4081), 
    portas OR (CD4071) e um contador Johnson (CD4017).

[EN-US]
    A Digital Clockwork simulates the logic of a digital clock circuit inspired by the project of Wagner Rambo (WR Kits).
    The main module is the top of the project and connects the frequency generator (frequency_generator), the clock 
    (digital_clockwork) and the alarm (digital_alarm).

    Each chip was individually modeled in a separate module, in the rtl/chips folder. The digital_clockwork uses counters 
    (CD4029), seven-segment decoders (CD4511), AND gates (CD4081), a Johnson counter (CD4017) and a ripple counter (CD4040). 
    The digital_alarm uses D flip-flops (CD4013), magnitude comparators (CD4063), AND gates (CD4081), OR gates (CD4071) and 
    a Johnson counter (CD4017).
*/

`timescale 1ns/1ps

module main(
    input wire          ADVANCE, DISARM, FAST, PROGRAM, RESET, SLOW,    // PARAMETERS
    input wire  [6:0]   weekDays,                                       // 7 ON/OFF switches: [0] = SUN ... [6] = SAT
    output wire [6:0]   uMin, tMin, uHours, tHours,                     // seven-segment displays
    output wire [6:0]   currentDay,                                     // day of week LEDs
    output wire         buzzer                                          // alarm sound
);
    wire        clk;                                                    // 60 Hz
    wire [15:0] busData;                                                // HH:MM in BCD
    wire        meridiem;                                               // 0 = AM, 1 = PM
    wire        q6;                                                     // beep frequency (CD4040)


    //
    // FREQUENCY GENERATOR
    //

    frequency_generator freq (.clk(clk));


    //
    // A DIGITAL CLOCKWORK
    //

    digital_clockwork a_digital_clockwork (
        .clk      (clk),
        .FAST     (FAST),
        .SLOW     (SLOW),
        .uMin     (uMin),
        .tMin     (tMin),
        .uHour    (uHours),
        .tHour    (tHours),
        .busData  (busData),
        .meridiem (meridiem),
        .q6       (q6)
    );


    //
    // THE AMAZING DIGITAL ALARM
    //

    digital_alarm u_alarm (
        .q6             (q6),
        .ADVANCE        (ADVANCE),
        .DISARM         (DISARM),
        .PROGRAM        (PROGRAM),
        .RESET          (RESET),
        .meridiem       (meridiem),
        .weekDays       (weekDays),
        .busData        (busData),
        .currentDay     (currentDay),
        .outputSystem   (buzzer)
    );

endmodule