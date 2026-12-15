module imem_tb;
    reg [31:0] addr;
    wire [31:0] instr;

    imem uut(.addr(addr), .instr(instr));

    initial begin
        $dumpfile("imem.vcd");
        $dumpvars(0, imem_tb);

        addr = 32'h00000000;
        #10;
        $display("Test 1: Read addr 0");
        if (instr !== 32'h00500093) $display("FAIL: instr=%h", instr); 
        else $display("PASS: instr=%h", instr);

        addr = 32'h00000004;
        #10;
        $display("Test 2: Read addr 4");
        if (instr !== 32'h00200113) $display("FAIL: instr=%h", instr); 
        else $display("PASS: instr=%h", instr);

        addr = 32'h00000008;
        #10;
        $display("Test 3: Read addr 8");
        if (instr !== 32'h002081B3) $display("FAIL: instr=%h", instr); 
        else $display("PASS: instr=%h", instr);

        $finish;
    end
endmodule