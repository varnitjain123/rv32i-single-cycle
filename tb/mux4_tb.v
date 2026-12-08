module mux4_tb;
    reg [1:0] sel;
    reg [31:0] a, b, c, d;
    wire [31:0] y;

    mux4 uut (
        .sel(sel), .a(a), .b(b), .c(c), .d(d), .y(y)
    );

    initial begin
        $dumpfile("mux4.vcd");
        $dumpvars(0, mux4_tb);

        // Initialize inputs
        a = 32'h11111111;
        b = 32'h22222222;
        c = 32'h33333333;
        d = 32'h44444444;

        // Test sel = 0
        sel = 2'b00; #10;
        if (y !== a) $display("FAIL: sel=00, y=%h expected=%h", y, a);
        else         $display("PASS: sel=00, y=%h", y);

        // Test sel = 1
        sel = 2'b01; #10;
        if (y !== b) $display("FAIL: sel=01, y=%h expected=%h", y, b);
        else         $display("PASS: sel=01, y=%h", y);

        // Test sel = 2
        sel = 2'b10; #10;
        if (y !== c) $display("FAIL: sel=10, y=%h expected=%h", y, c);
        else         $display("PASS: sel=10, y=%h", y);

        // Test sel = 3
        sel = 2'b11; #10;
        if (y !== d) $display("FAIL: sel=11, y=%h expected=%h", y, d);
        else         $display("PASS: sel=11, y=%h", y);

        $finish;
    end
endmodule