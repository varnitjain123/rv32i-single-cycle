module regfile (
    input wire clk,
    // Write Port
    input wire we,               // Write Enable
    input wire [4:0] w_addr,     // Write Address (0-31)
    input wire [31:0] w_data,    // Write Data
    // Read Port 1
    input wire [4:0] r_addr1,    // Read Address 1
    output wire [31:0] r_data1,  // Read Data 1
    // Read Port 2
    input wire [4:0] r_addr2,    // Read Address 2
    output wire [31:0] r_data2   // Read Data 2
);

    // 32 registers, each 32 bits wide
    reg [31:0] registers [0:31];
    integer i;

    // Initialize all registers to 0 (mostly for simulation)
    initial begin
        for (i = 0; i < 32; i = i + 1) begin
            registers[i] = 32'b0;
        end
    end

    // Write logic: Synchronous, happens on clock edge
    always @(posedge clk) begin
        // If write enable is high, AND we are not writing to x0
        if (we && (w_addr != 5'b0)) begin
            registers[w_addr] <= w_data;
        end
    end

    // Read logic: Combinational (asynchronous), happens immediately
    // Also, x0 is hardwired to 0
    assign r_data1 = (r_addr1 == 5'b0) ? 32'b0 : registers[r_addr1];
    assign r_data2 = (r_addr2 == 5'b0) ? 32'b0 : registers[r_addr2];

endmodule