module rv32i_top_tb;
    reg clk, rst_n;

    rv32i_top uut(.clk(clk), .rst_n(rst_n));

    always #5 clk = ~clk;

    initial begin
        $dumpfile("rv32i_top.vcd");
        $dumpvars(0, rv32i_top_tb);

        // Reset sequence
        clk = 0; rst_n = 0;
        #12;
        rst_n = 1;

        // Let the processor run for 50 time units (5 clock cycles)
        #50;
        
        // Check the results (we peek inside the processor)
        $display("--- Processor State ---");
        $display("x1 (expect 5) = %d", uut.my_regfile.registers[1]);
        $display("x2 (expect 3) = %d", uut.my_regfile.registers[2]);
        $display("x3 (expect 8) = %d", uut.my_regfile.registers[3]);
        $display("Memory[5] (expect 8) = %d", uut.my_dmem.ram[1]); // 5/4 = 1 (word aligned)

        if (uut.my_regfile.registers[1] === 32'd5 && 
            uut.my_regfile.registers[2] === 32'd3 && 
            uut.my_regfile.registers[3] === 32'd8) begin
            $display("SUCCESS: Processor executed instructions correctly!");
        end else begin
            $display("FAIL: Processor state is incorrect.");
        end

        $finish;
    end
endmodule