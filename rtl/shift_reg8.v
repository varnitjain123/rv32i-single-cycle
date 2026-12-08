module shift_reg8 (
    input wire clk,
    input wire rst_n,     // Active low async reset
    input wire en,        // Shift enable
    input wire dir,       // Direction: 1 = Left, 0 = Right
    input wire [7:0] d,   // Data to load
    output reg [7:0] q
);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            q <= 8'b00000000;
        end else if (en) begin
            if (dir)
                q <= {q[6:0], 1'b0}; // Shift Left, fill with 0
            else
                q <= {1'b0, q[7:1]}; // Shift Right, fill with 0
        end else begin
            q <= d; // Synchronous Load (when en is 0)
        end
    end
endmodule