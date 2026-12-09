module pc_tb;
    reg clk, rst_n;
    reg [31:0] next_pc;
    wire [31:0] current_pc;

    pc uut(.clk(clk), .rst_n(rst_n), .next_pc(next_pc), .current_pc(current_pc));

    always #5 clk = ~clk;

    initial begin
        $dumpfile("pc.vcd");
        $dumpvars(0, pc_tb);

        clk = 0; rst_n = 0; next_pc = 32'b0;
        #12;
        
        $display("Test 1: Reset");
        if (current_pc !== 32'h00000000) $display("FAIL: pc=%h", current_pc); 
        else $display("PASS: pc=%h", current_pc);

        rst_n = 1;
        // Simulate fetching instructions: PC + 4 each cycle
        next_pc = current_pc + 4; #10;
        $display("Test 2: PC increments to 4");
        if (current_pc !== 32'h00000004) $display("FAIL: pc=%h", current_pc); 
        else $display("PASS: pc=%h", current_pc);

        next_pc = current_pc + 4; #10;
        $display("Test 3: PC increments to 8");
        if (current_pc !== 32'h00000008) $display("FAIL: pc=%h", current_pc); 
        else $display("PASS: pc=%h", current_pc);

        // Simulate a jump (branch to address 0x100)
        next_pc = 32'h00000100; #10;
        $display("Test 4: PC jumps to 0x100");
        if (current_pc !== 32'h00000100) $display("FAIL: pc=%h", current_pc); 
        else $display("PASS: pc=%h", current_pc);

        $finish;
    end
endmodule