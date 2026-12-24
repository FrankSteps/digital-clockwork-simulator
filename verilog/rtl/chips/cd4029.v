module cd4029 (
    input wire          clock,          // Clock input
    input wire          carry_in,       // HIGH = counts
    input wire          preset_enable,  // Preset Enable (asynchronous)
    input wire          up_down,        // HIGH = UP, LOW = DOWN
    input wire          binary_decade,  // HIGH = BINARY, LOW = DECADE (BCD)
    input wire [3:0]    preset_data,    // Preset data inputs (J, K, L, M)
    output reg [3:0]    q,              // Outputs (QA, QB, QC, QD)
    output wire         carry_out       // Carry Out to cascade ICs
);

    always @(posedge clock or posedge preset_enable) begin
        if (preset_enable) begin
            q <= preset_data;
        end 
        else if (carry_in) begin
            if (binary_decade) begin
                if (up_down) begin
                    if (q == 4'b1111) q <= 4'b0000;
                    else q <= q + 1;
                end else begin
                    if (q == 4'b0000) q <= 4'b1111;
                    else q <= q - 1;
                end
            end else begin
                if (up_down) begin
                    if (q == 4'b1001) q <= 4'b0000;
                    else q <= q + 1;
                end else begin
                    if (q == 4'b0000) q <= 4'b1001;
                    else q <= q - 1;
                end
            end
        end
    end

    assign carry_out = carry_in & ((binary_decade) ?
                       ((up_down) ? (q == 4'b1111) : (q == 4'b0000)) :
                       ((up_down) ? (q == 4'b1001) : (q == 4'b0000)));

endmodule