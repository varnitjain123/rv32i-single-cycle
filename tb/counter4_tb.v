module counter4_tb;
    reg clk, rst_n, en;
    wire [3:0] count;

    counter4 uut(.clk(clk), .rst_n(rst_n), .en(en), .count(count));

    always #5 clk = ~clk; // Clock generation

    initial begin
        $dumpfile("counter4.vcd");
        $dumpvars(0, counter4_tb);

        // Initialize
        clk = 0; rst_n = 0; en = 0;
        #12;
        
        $display("Test 1: Reset state");
        if (count !== 4'b0000) $display("FAIL: count=%d", count); else $display("PASS: count=%d", count);

        // Enable counting
        rst_n = 1; en = 1;
        #30; // Wait for 3 clock edges
        $display("Test 2: Count to 3");
        if (count !== 4'd3) $display("FAIL: count=%d", count); else $display("PASS: count=%d", count);

        // Disable counting
        en = 0;
        #20; // Wait 2 clock edges
        $display("Test 3: Hold value when en=0");
        if (count !== 4'd3) $display("FAIL: count=%d", count); else $display("PASS: count=%d", count);

               // Re-enable and let it roll over
        en = 1;
        #120; // 12 clock cycles from 3 -> 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15 (Wait, 3+12=15, next edge is 0)
        #10;  // Wait one more clock edge to hit 0
        $display("Test 4: Rollover (expected wrap to 0)");
        if (count !== 4'd0) $display("FAIL: count=%d (expected wrap to 0)", count); 
        else                $display("PASS: count=%d", count);
        
        $finish;
    end
endmodule