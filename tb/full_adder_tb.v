module full_adder_tb;
    reg a, b, cin;
    wire sum, cout;
    integer i;

    full_adder uut(.a(a), .b(b), .cin(cin), .sum(sum), .cout(cout));

    initial begin
        $dumpfile("full_adder.vcd");
        $dumpvars(0, full_adder_tb);
        
        // Test all 8 combinations using a loop
        for (i = 0; i < 8; i = i + 1) begin
            {a, b, cin} = i[2:0];
            #10;
            $display("a=%b b=%b cin=%b | sum=%b cout=%b", a, b, cin, sum, cout);
            // Simple hardcoded checks based on inputs
            if ((a+b+cin) !== {cout, sum}) 
                $display("  --> FAIL");
            else 
                $display("  --> PASS");
        end
        $finish;
    end
endmodule