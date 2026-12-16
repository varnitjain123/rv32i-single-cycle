module imem (
    input wire [31:0] addr,
    output wire [31:0] instr
);
    // 64 words of 32-bit memory (enough for a small test program)
    reg [31:0] ram [0:15];

    // Initialize memory from a hex file. If the file doesn't exist, it will be 'x' in simulation.
    initial begin
        $readmemh("sw/program.hex", ram);
    end

    // Word-aligned addressing: we ignore the bottom 2 bits (addr[1:0])
    // because every instruction is exactly 4 bytes.
    assign instr = ram[addr[31:2]];

endmodule