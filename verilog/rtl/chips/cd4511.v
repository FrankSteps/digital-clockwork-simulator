module cd4511 (
    input wire [3:0]    bcd_in,         // 4-bit BCD input (D, C, B, A)
    input wire          latch_enable,   // Latch Enable (HIGH = holds)
    input wire          blank,          // Blanking Input (Active Low)
    input wire          lamp_test,      // Lamp Test (Active Low)
    output reg [6:0]    seg_out         // {g, f, e, d, c, b, a}: seg_out[0] = a
);

    reg [3:0] latched_bcd;

    // Latch
    always @* begin
        if (~latch_enable) begin
            latched_bcd = bcd_in;
        end
    end

    // Control logic and decoder (lamp test has priority over blanking)
    always @* begin
        if (~lamp_test) begin
            seg_out = 7'b1111111; // all segments on
        end else if (~blank) begin
            seg_out = 7'b0000000; // blank display
        end else begin
            case (latched_bcd)
                //                 g f e d c b a
                4'b0000: seg_out = 7'b0111111; // '0'
                4'b0001: seg_out = 7'b0000110; // '1'
                4'b0010: seg_out = 7'b1011011; // '2'
                4'b0011: seg_out = 7'b1001111; // '3'
                4'b0100: seg_out = 7'b1100110; // '4'
                4'b0101: seg_out = 7'b1101101; // '5'
                4'b0110: seg_out = 7'b1111101; // '6'
                4'b0111: seg_out = 7'b0000111; // '7'
                4'b1000: seg_out = 7'b1111111; // '8'
                4'b1001: seg_out = 7'b1101111; // '9'
                default: seg_out = 7'b0000000; // invalid BCD
            endcase
        end
    end
endmodule