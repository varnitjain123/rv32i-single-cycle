module dff_tb;
    reg clk, rst_n, d;
    wire q;

    dff uut(.clk(clk), .rst_n(rst_n), .d(d), .q(q));

    // Clock generation: toggles every 5 time units (10-unit period)
    always #5 clk = ~clk;

    initial begin
        $dumpfile("dff.vcd");
        $dumpvars(0, dff_tb);

        // Initialize
        clk = 0; rst_n = 0; d = 0;
        #12; // Wait a bit
        
        $display("Test 1: Reset state");
        if (q !== 1'b0) $display("FAIL: q=%b", q); else $display("PASS: q=%b", q);

        // Release reset, set d=1
        rst_n = 1; d = 1;
        #10; // Wait for a rising clock edge
        $display("Test 2: d=1 captured on clock edge");
        if (q !== 1'b1) $display("FAIL: q=%b", q); else $display("PASS: q=%b", q);

        // Change d to 0, but check q doesn't change until the NEXT clock edge
        d = 0;
        #2; // Small delay, before the next clock edge
        $display("Test 3: d changed to 0, but q should still be 1 (holding)");
        if (q !== 1'b1) $display("FAIL: q=%b", q); else $display("PASS: q=%b", q);

        // Wait for the next clock edge
        #10;
        $display("Test 4: d=0 captured on next clock edge");
        if (q !== 1'b0) $display("FAIL: q=%b", q); else $display("PASS: q=%b", q);

        // Test asynchronous reset (trigger in the middle of a clock cycle)
        d = 1;
        #10; // q becomes 1
        rst_n = 0; // Trigger reset immediately
        #2;
        $display("Test 5: Asynchronous reset");
        if (q !== 1'b0) $display("FAIL: q=%b", q); else $display("PASS: q=%b", q);

        $finish;
    end
endmodule