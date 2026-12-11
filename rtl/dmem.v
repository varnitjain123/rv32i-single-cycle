module dmem (
    input wire clk,
    input wire mem_write,
    input wire mem_read,
    input wire [31:0] addr,
    input wire [31:0] write_data,
    output wire [31:0] read_data
);

    // 64 words of 32-bit memory (enough for testing)
    reg [31:0] ram [0:63];

    // Synchronous write (on clock edge)
    always @(posedge clk) begin
        if (mem_write) begin
            ram[addr[31:2]] <= write_data; // Word-aligned addressing
        end
    end

    // Combinational read
    assign read_data = (mem_read) ? ram[addr[31:2]] : 32'b0;

endmodule