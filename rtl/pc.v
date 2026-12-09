module pc (
    input wire clk,
    input wire rst_n,       // Active low reset
    input wire [31:0] next_pc, // The address to load on the next clock edge
    output reg [31:0] current_pc // The current address
);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            current_pc <= 32'b0; // Reset to address 0
        end else begin
            current_pc <= next_pc;
        end
    end
endmodule