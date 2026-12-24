/*
[PT-BR]
    Testbench do módulo principal (main). Este testbench exibe no terminal o horário, o indicador AM/PM, o estado do alarme
    e o dia da semana, redesenhando o painel sempre que algum desses valores muda.
 
[EN-US]
    Testbench for the top module (main). This testbench displays the time, the AM/PM indicator, the alarm state and the
    day of the week in the terminal, redrawing the panel whenever any of these values changes.
*/
 
`timescale 1ns/1ps
 
module tb_top;
    reg ADVANCE = 0, DISARM = 0, FAST = 0, PROGRAM = 0, RESET = 0, SLOW = 0;
    reg [6:0] weekDays = 7'b0111110;
 
    wire [6:0] uMin, tMin, uHours, tHours;
    wire [6:0] currentDay;
    wire       buzzer;
 
 
    //
    // MODULE UNDER TEST
    //

    main dut (
        .ADVANCE(ADVANCE), .DISARM(DISARM), .FAST(FAST), .PROGRAM(PROGRAM), .RESET(RESET), .SLOW(SLOW), .weekDays(weekDays),
        .uMin(uMin), .tMin(tMin), .uHours(uHours), .tHours(tHours), .currentDay(currentDay), .buzzer(buzzer)
    );
 
 
    //
    // LED
    //
 
    function [23:0] led(input on);
        led = on ? "(o)" : "( )";
    endfunction
 
 
    //
    // DISPLAY
    //
 
    always @(dut.busData or dut.meridiem or currentDay or buzzer) begin
        #1;
        $write("\033[2J\033[H");
        $write("%0d%0d: %0d%0d | ", dut.busData[15:12], dut.busData[11:8], dut.busData[7:4],   dut.busData[3:0]);
        $write("AM: %s  PM: %s | ", led(!dut.meridiem), led(dut.meridiem));
        $write("ALARM:%s\n", led(buzzer));
        $write("SUN: %s  MON: %s  TUE: %s  WED: %s  ", led(currentDay[0]), led(currentDay[1]), led(currentDay[2]), led(currentDay[3]));
        $write("THU: %s  FRI: %s  SAT: %s\n", led(currentDay[4]), led(currentDay[5]), led(currentDay[6]));
    end
 
 
    //
    // SIMULATION TIME
    //
 
    initial begin
        repeat (3600 * 61 * 168) @(posedge dut.clk);
        $finish;
    end
endmodule