module cd4017 (
    input wire        clock,         // Clock input
    input wire        reset,         // Reset (asynchronous)
    input wire        clock_enable,  // HIGH = counts
    output reg [9:0]  q              // Output: 3, 2, 4, 7, 10, 1, 5, 6, 9, 11
);

    always @(posedge clock or posedge reset) begin
        if (reset) begin
            q <= 10'b0000000001;
        end else if (clock_enable) begin
            if (q == 10'b1000000000) begin
                q <= 10'b0000000001;
            end else begin
                q <= q << 1;
            end
        end
    end

endmodule