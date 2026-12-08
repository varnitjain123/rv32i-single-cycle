module regfile_tb;
    reg clk;
    reg we;
    reg [4:0] w_addr, r_addr1, r_addr2;
    reg [31:0] w_data;
    wire [31:0] r_data1, r_data2;

    regfile uut(
        .clk(clk), .we(we), .w_addr(w_addr), .w_data(w_data),
        .r_addr1(r_addr1), .r_data1(r_data1),
        .r_addr2(r_addr2), .r_data2(r_data2)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("regfile.vcd");
        $dumpvars(0, regfile_tb);

        clk = 0; we = 0; w_addr = 0; w_data = 0; r_addr1 = 0; r_addr2 = 0;
        #12;

        $display("Test 1: Initial state (all zeros)");
        if (r_data1 !== 32'd0 || r_data2 !== 32'd0) $display("FAIL");
        else $display("PASS");

        // Write to x1
        we = 1; w_addr = 5'd1; w_data = 32'hDEADBEEF;
        #10; // Wait for clock edge
        we = 0;
        
        r_addr1 = 5'd1;
        #5;
        $display("Test 2: Write and Read x1");
        if (r_data1 !== 32'hDEADBEEF) $display("FAIL: x1=%h", r_data1);
        else $display("PASS: x1=%h", r_data1);

        // Test reading two different registers at once
        we = 1; w_addr = 5'd2; w_data = 32'hCAFEBABE;
        #10; we = 0;
        
        r_addr1 = 5'd1; r_addr2 = 5'd2;
        #5;
        $display("Test 3: Dual-port read");
        if (r_data1 !== 32'hDEADBEEF || r_data2 !== 32'hCAFEBABE) $display("FAIL");
        else $display("PASS");

        // Test writing to x0 (should be ignored)
        we = 1; w_addr = 5'd0; w_data = 32'hFFFFFFFF;
        #10; we = 0;
        
        r_addr1 = 5'd0;
        #5;
        $display("Test 4: Write to x0 (should remain 0)");
        if (r_data1 !== 32'd0) $display("FAIL: x0=%h", r_data1);
        else $display("PASS: x0=%h", r_data1);

        $finish;
    end
endmodule