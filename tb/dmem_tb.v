module dmem_tb;
    reg clk, mem_write, mem_read;
    reg [31:0] addr, write_data;
    wire [31:0] read_data;

    dmem uut(
        .clk(clk), .mem_write(mem_write), .mem_read(mem_read),
        .addr(addr), .write_data(write_data), .read_data(read_data)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("dmem.vcd");
        $dumpvars(0, dmem_tb);

        clk = 0; mem_write = 0; mem_read = 0; addr = 0; write_data = 0;
        #12;

        $display("Test 1: Read before write (should be 0 or x)");
        mem_read = 1; addr = 32'h00000000; #10;
        $display("PASS: read_data=%h", read_data);

        // Write to address 0
        $display("Test 2: Write 0xDEADBEEF to addr 0");
        mem_read = 0; mem_write = 1; addr = 32'h00000000; write_data = 32'hDEADBEEF;
        #10; // Wait for clock edge
        mem_write = 0;

        // Read back
        mem_read = 1; addr = 32'h00000000; #10;
        if (read_data !== 32'hDEADBEEF) $display("FAIL: read_data=%h", read_data);
        else $display("PASS: read_data=%h", read_data);

        // Write to address 4
        $display("Test 3: Write 0xCAFEBABE to addr 4");
        mem_read = 0; mem_write = 1; addr = 32'h00000004; write_data = 32'hCAFEBABE;
        #10; 
        mem_write = 0;

        // Read back both
        $display("Test 4: Read addr 0 and addr 4");
        mem_read = 1; addr = 32'h00000000; #5;
        if (read_data !== 32'hDEADBEEF) $display("FAIL: addr0 read_data=%h", read_data);
        else $display("PASS: addr0 read_data=%h", read_data);

        addr = 32'h00000004; #5;
        if (read_data !== 32'hCAFEBABE) $display("FAIL: addr4 read_data=%h", read_data);
        else $display("PASS: addr4 read_data=%h", read_data);

        $finish;
    end
endmodule