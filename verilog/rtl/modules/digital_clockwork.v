/*
[DO-CS] .-.
    .-----------------------------------------------------------------------------------------.
    | cd4029[0]:  unit of minutes  |  cd4511[0]:   seven-segment decoders to unit of minutes  | 
    | cd4029[1]:  tens of minutes  |  cd4511[1]:   seven-segment decoders to tens of minutes  |
    | cd4029[2]:  unit of hours    |  cd4511[2]:   seven-segment decoders to unit of hours    |
    | cd4029[3]:  tens of hours    |  cd4511[3]:   seven-segment decoders to tens of hours    |
    |-----------------------------------------------------------------------------------------|
    | cd4081[0]:  to counter logic            | cd4017:     AM-PM indicator                   |
    | cd4081[1]:  to frequence divide logic   | cd4040:     frequency divider                 |
    |-----------------------------------------------------------------------------------------|
    | frequency generator: 60Hz                                                               |
    '-----------------------------------------------------------------------------------------'
*/

`timescale 1ns/1ps


module digital_clockwork(
    input wire clk,
    input wire FAST, SLOW,

    output wire [6:0]  uMin, tMin, uHour, tHour,
    output wire [15:0] busData,
    output wire        meridiem,
    output wire        q6
);
    wire [3:0] cnt0, cnt1, cnt2, cnt3;
    assign busData = {cnt3, cnt2, cnt1, cnt0};


    //
    // FREQUENCY DIVIDER (CD4040)
    //

    wire        reset4040;
    wire [11:0] q4040;

    cd4040 u_cd4040 (
        .clock (clk),
        .reset (reset4040),
        .q     (q4040)
    );

    assign q6 = q4040[5];


    //
    // AND GATES (CD4081 x2)
    //

    wire [3:0] a4081 [0:1];
    wire [3:0] b4081 [0:1];
    wire [3:0] c4081 [0:1];

    cd4081 u_cd4081_0 (
        .a (a4081[0]),
        .b (b4081[0]),
        .c (c4081[0])
    );

    cd4081 u_cd4081_1 (
        .a (a4081[1]),
        .b (b4081[1]),
        .c (c4081[1])
    );


    //
    // COUNTERS (CD4029 x4)
    //

    wire [3:0] preset_data_4029   [0:3];
    wire [3:0] q_4029             [0:3];
    wire       clk4029            [0:3];
    wire       carry_in_4029      [0:3];
    wire       preset_enable_4029 [0:3];
    wire       carry_out_4029     [0:3];

    genvar i;
    generate
        for(i = 0; i < 4; i = i + 1) begin : counters
            cd4029 u_cd4029 (
                .clock         (clk4029[i]),
                .carry_in      (carry_in_4029[i]),
                .preset_enable (preset_enable_4029[i]),
                .up_down       (1'b1),
                .binary_decade (1'b0),
                .preset_data   (preset_data_4029[i]),
                .q             (q_4029[i]),
                .carry_out     (carry_out_4029[i])
            );
        end
    endgenerate

    assign cnt0 = q_4029[0];
    assign cnt1 = q_4029[1];
    assign cnt2 = q_4029[2];
    assign cnt3 = q_4029[3];


    //
    // SEVEN-SEGMENT DECODERS (CD4511 x4)
    //

    wire [6:0] seg_out [0:3];

    generate
        for(i = 0; i < 4; i = i + 1) begin : decoders
            cd4511 u_cd4511 (
                .bcd_in       (q_4029[i]),
                .latch_enable (1'b0),
                .blank        (1'b1),
                .lamp_test    (1'b1),
                .seg_out      (seg_out[i])
            );
        end
    endgenerate

    assign uMin  = seg_out[0];
    assign tMin  = seg_out[1];
    assign uHour = seg_out[2];
    assign tHour = seg_out[3];


    //
    // POWER-ON PULSE
    //

    reg por;

    initial begin
        por = 1'b0;
        #1  por = 1'b1;
        #10 por = 1'b0;
    end


    //
    // COUNTER LOGIC (CD4081[0])
    //

    // c[0]: tens of minutes = 6 | c[1]: unit of hours = 3
    // c[2]: hours = 13          | c[3]: hours = 12 (AM/PM)
    assign a4081[0] = {q_4029[2][1], c4081[0][1], q_4029[2][0], q_4029[1][1]};
    assign b4081[0] = {q_4029[3][0], q_4029[3][0], q_4029[2][1], q_4029[1][2]};


    //
    // FREQUENCY DIVIDER LOGIC (CD4081[1])
    //

    // c[2] = Q5 & Q10 & Q11 & Q12 of cd4040 = 3600 counts = 1 minute
    assign a4081[1] = {1'b0, c4081[1][0], q4040[9],  q4040[4]};
    assign b4081[1] = {1'b0, c4081[1][1], q4040[10], q4040[11]};

    assign reset4040 = c4081[1][2] | por;


    //
    // MINUTE PULSE
    //

    wire count_clk = FAST ? q4040[0] : (SLOW ? q4040[5] : c4081[1][2]);


    //
    // COUNTERS WIRING
    //

    assign clk4029[0] = count_clk;
    assign clk4029[1] = count_clk;
    assign clk4029[2] = c4081[0][0];
    assign clk4029[3] = c4081[0][0];

    assign carry_in_4029[0] = 1'b1;
    assign carry_in_4029[1] = carry_out_4029[0];
    assign carry_in_4029[2] = 1'b1;
    assign carry_in_4029[3] = carry_out_4029[2];

    assign preset_data_4029[0] = 4'd0;
    assign preset_data_4029[1] = 4'd0;
    assign preset_data_4029[2] = 4'd1;
    assign preset_data_4029[3] = 4'd0;

    assign preset_enable_4029[0] = por;
    assign preset_enable_4029[1] = por | c4081[0][0];
    assign preset_enable_4029[2] = por | c4081[0][2];
    assign preset_enable_4029[3] = por | c4081[0][2];


    //
    // AM/PM INDICATOR (CD4017)
    //

    wire [9:0] q4017;

    cd4017 u_cd4017 (
        .clock        (c4081[0][3]),
        .reset        (q4017[2] | por),
        .clock_enable (1'b1),
        .q            (q4017)
    );

    assign meridiem = q4017[1];
endmodule