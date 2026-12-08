module alu_tb;
    reg [31:0] a, b;
    reg [3:0] alu_op;
    wire [31:0] result;
    wire zero;

    alu uut(.a(a), .b(b), .alu_op(alu_op), .result(result), .zero(zero));

    // Task to make testing faster
    task check;
        input [3:0] op;
        input [31:0] val_a, val_b;
        input [31:0] expected;
        begin
            a = val_a; b = val_b; alu_op = op;
            #10;
            if (result !== expected) begin
                $display("FAIL: op=%d, a=%h, b=%h | result=%h expected=%h", op, a, b, result, expected);
            end else begin
                $display("PASS: op=%d, a=%h, b=%h | result=%h", op, a, b, result);
            end
        end
    endtask

    initial begin
        $dumpfile("alu.vcd");
        $dumpvars(0, alu_tb);

        $display("--- Testing Arithmetic ---");
        check(4'b0000, 32'd10, 32'd5, 32'd15);                   // ADD
        check(4'b0001, 32'd10, 32'd25, -32'd15);                 // SUB (negative result)
        check(4'b0000, 32'hFFFFFFFF, 32'd1, 32'h00000000);       // ADD with overflow/wrap

        $display("--- Testing Logic ---");
        check(4'b0010, 32'hFF00FF00, 32'h0F0F0F0F, 32'h0F000F00); // AND
        check(4'b0011, 32'hFF00FF00, 32'h0F0F0F0F, 32'hFF0FFF0F); // OR
        check(4'b0100, 32'hFF00FF00, 32'h0F0F0F0F, 32'hF00FF00F); // XOR

        $display("--- Testing Shifts ---");
        check(4'b0101, 32'h00000001, 32'd4, 32'h00000010);       // SLL (1 << 4)
        check(4'b0110, 32'h80000000, 32'd4, 32'h08000000);       // SRL (logical)
        check(4'b0111, 32'h80000000, 32'd4, 32'hF8000000);       // SRA (arithmetic, sign-extended)

        $display("--- Testing Comparisons ---");
        // 0xFFFFFFFF is -1 in signed, but 4294967295 in unsigned
        check(4'b1000, 32'hFFFFFFFF, 32'd1, 32'd1);              // SLT (-1 < 1 is TRUE)
        check(4'b1001, 32'hFFFFFFFF, 32'd1, 32'd0);              // SLTU (4294967295 < 1 is FALSE)

        $display("--- Testing Zero Flag ---");
        a = 32'd5; b = 32'd5; alu_op = 4'b0001; #10;             // 5 - 5 = 0
        if (zero !== 1'b1) $display("FAIL: Zero flag not set");
        else               $display("PASS: Zero flag is 1");

        $finish;
    end
endmodule