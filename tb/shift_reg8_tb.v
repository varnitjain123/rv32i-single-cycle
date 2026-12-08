module shift_reg8_tb;
    reg clk, rst_n, en, dir;
    reg [7:0] d;
    wire [7:0] q;

    shift_reg8 uut(.clk(clk), .rst_n(rst_n), .en(en), .dir(dir), .d(d), .q(q));

    always #5 clk = ~clk;

    initial begin
        $dumpfile("shift_reg8.vcd");
        $dumpvars(0, shift_reg8_tb);

        // Initialize
        clk = 0; rst_n = 0; en = 0; dir = 0; d = 8'h00;
        #12;
        
        $display("Test 1: Reset");
        if (q !== 8'h00) $display("FAIL: q=%h", q); else $display("PASS: q=%h", q);

        // Test Synchronous Load (en = 0)
        rst_n = 1; d = 8'hA5; en = 0;
        #10; // Wait for clock edge
        $display("Test 2: Load 0xA5");
        if (q !== 8'hA5) $display("FAIL: q=%h", q); else $display("PASS: q=%h", q);

        // Test Shift Left (en = 1, dir = 1)
        en = 1; dir = 1;
        #10;
        $display("Test 3: Shift Left (0xA5 -> 0x4A)");
        if (q !== 8'h4A) $display("FAIL: q=%h", q); else $display("PASS: q=%h", q);

        // Test Shift Right (en = 1, dir = 0)
        dir = 0;
        #10;
        $display("Test 4: Shift Right (0x4A -> 0x25)");
        if (q !== 8'h25) $display("FAIL: q=%h", q); else $display("PASS: q=%h", q);

        $finish;
    end
endmodule