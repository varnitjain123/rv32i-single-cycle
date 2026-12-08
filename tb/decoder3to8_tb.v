module decoder3to8_tb;
    reg [2:0] in;
    wire [7:0] out;
    integer i;

    decoder3to8 uut (
        .in(in), .out(out)
    );

    initial begin
        $dumpfile("decoder3to8.vcd");
        $dumpvars(0, decoder3to8_tb);

        // Loop through all 8 combinations automatically
        for (i = 0; i < 8; i = i + 1) begin
            in = i[2:0];
            #10;
            // Expected output is 1 shifted left by 'i' positions
            if (out !== (8'b1 << in)) begin
                $display("FAIL: in=%b, out=%b", in, out);
            end else begin
                $display("PASS: in=%b, out=%b", in, out);
            end
        end
        $finish;
    end
endmodule
