module rv32i_top_tb;
    reg clk, rst_n;

    rv32i_top uut(.clk(clk), .rst_n(rst_n));

    always #5 clk = ~clk;

    initial begin
        $dumpfile("rv32i_top.vcd");
        $dumpvars(0, rv32i_top_tb);

        clk = 0; rst_n = 0;
        #12;
        rst_n = 1;

        // Wait enough cycles for load/store to settle
        #150;

        $display("--- Processor State ---");
        $display("x1 (expect 10) = %d", uut.my_regfile.registers[1]);
        $display("x2 (expect 4)  = %d", uut.my_regfile.registers[2]);
        $display("x3 (expect 10) = %d", uut.my_regfile.registers[3]);

        if (uut.my_regfile.registers[1] === 32'd10 &&
            uut.my_regfile.registers[2] === 32'd4  &&
            uut.my_regfile.registers[3] === 32'd10) begin
            $display("SUCCESS: Memory store/load executed correctly!");
        end else begin
            $display("FAIL: Processor state is incorrect.");
        end

        $finish;
    end
endmodule