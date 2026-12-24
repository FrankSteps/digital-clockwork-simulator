/*
[PT-BR]

[EN-US]

*/

`timescale 1ns/1ps

module digital_alarm(
    input wire        q6,
    input wire        ADVANCE, DISARM, PROGRAM, RESET,
    input wire        meridiem,
    input wire [6:0]  weekDays,
    input wire [15:0] busData,

    output wire [6:0] currentDay,
    output wire       outputSystem
);
    // power-on reset
    reg por;

    initial begin
        por = 1'b0;
        #1  por = 1'b1;
        #10 por = 1'b0;
    end



    //
    //  MEMORY
    //

    wire [17:0] cd4013_data  = {1'b1, meridiem, busData};
    wire [17:0] cd4013_reset = {RESET | DISARM | por, {17{RESET | por}}};
    wire [17:0] cd4013_out, cd4013_outN;

    genvar i;
    generate
        for (i = 0; i < 9; i = i + 1) begin : memory
            cd4013 u_cd4013 (
                // FLIP FLOP D #1
                .d1     (cd4013_data[2*i]),
                .set1   (1'b0),
                .reset1 (cd4013_reset[2*i]),
                .clock1 (PROGRAM),
                .q1     (cd4013_out[2*i]),
                .qn1    (cd4013_outN[2*i]),

                // FLIP FLOP D #2
                .d2     (cd4013_data[2*i+1]),
                .set2   (1'b0),
                .reset2 (cd4013_reset[2*i+1]),
                .clock2 (PROGRAM),
                .q2     (cd4013_out[2*i+1]),
                .qn2    (cd4013_outN[2*i+1])
            );
        end
    endgenerate



    //
    //  TIME COMPARATOR
    //

    wire [19:0] cd4063_a = {3'b000, cd4013_out[16], cd4013_out[15:0]};
    wire [19:0] cd4063_b = {3'b000, meridiem,       busData};
    wire [5:0]  outputEqual, outputGreater, outputSmaller;

    assign outputEqual[0] = 1'b1;
    assign outputGreater[0] = 1'b0;
    assign outputSmaller[0] = 1'b0;

    generate
        for (i = 0; i < 5; i = i + 1) begin : comparators
            cd4063 u_cd4063 (
                .A          (cd4063_a[4*i +: 4]),
                .B          (cd4063_b[4*i +: 4]),

                .a_eq_b_in  (outputEqual[i]),
                .a_gt_b_in  (outputGreater[i]),
                .a_lt_b_in  (outputSmaller[i]),

                .a_eq_b_out (outputEqual[i+1]),
                .a_gt_b_out (outputGreater[i+1]),
                .a_lt_b_out (outputSmaller[i+1])
            );
        end
    endgenerate



    //
    //  DAY COUNTER
    //

    wire [9:0] q4017;

    cd4017 u_cd4017 (
        .clock        (ADVANCE ^ ~meridiem),
        .reset        (q4017[7] | por),
        .clock_enable (1'b1),
        .q            (q4017)
    );

    assign currentDay = q4017[6:0];



    //
    //  DAY COMPARATOR
    //

    wire [3:0] cd4081_out0, cd4081_out1, cd4081_out2;
    wire [3:0] cd4071_out0, cd4071_out1;

    cd4081 u_cd4081_0 (
        .a (currentDay[3:0]),
        .b (weekDays[3:0]),
        .c (cd4081_out0)
    );

    cd4071 u_cd4071_0 (
        .a ({cd4081_out1[2],    cd4081_out1[0],     cd4081_out0[2],     cd4081_out0[0]}),
        .b ({1'b0,              cd4081_out1[1],     cd4081_out0[3],     cd4081_out0[1]}),
        .c (cd4071_out0)
    );

    cd4071 u_cd4071_1 (
        .a ({1'b0,      cd4071_out1[0],     cd4071_out0[2],     cd4071_out0[0]}),
        .b ({1'b0,      cd4071_out1[1],     cd4071_out0[3],     cd4071_out0[1]}),
        .c (cd4071_out1)
    );



    //
    //  ALARM TRIGGER
    //

    wire checkDay  = cd4071_out1[2];
    wire checkTime = outputEqual[5];

    cd4081 u_cd4081_1 (
        .a ({checkDay,      currentDay[6:4]}),
        .b ({checkTime,     weekDays[6:4]}),
        .c (cd4081_out1)
    );

    cd4081 u_cd4081_2 (
        .a ({2'b00, cd4081_out2[0],     cd4081_out1[3]}),
        .b ({2'b00, q6,                 cd4013_out[17]}),
        .c (cd4081_out2)
    );

    assign outputSystem = cd4081_out2[1];

endmodule