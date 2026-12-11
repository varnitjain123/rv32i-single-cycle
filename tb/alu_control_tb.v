module alu_control_tb;
    reg [1:0] alu_op;
    reg [2:0] funct3;
    reg [6:0] funct7;
    wire [3:0] alu_ctrl_out;

    alu_control uut(
        .alu_op(alu_op), .funct3(funct3), .funct7(funct7), .alu_ctrl_out(alu_ctrl_out)
    );

    task check_alu_ctrl;
        input [1:0] op;
        input [2:0] f3;
        input [6:0] f7;
        input [3:0] expected;
        begin
            alu_op = op; funct3 = f3; funct7 = f7;
            #10;
            if (alu_ctrl_out !== expected)
                $display("FAIL: alu_op=%b, f3=%b, f7=%b | got=%b expected=%b", alu_op, funct3, funct7, alu_ctrl_out, expected);
            else
                $display("PASS: alu_op=%b, f3=%b, f7=%b | out=%b", alu_op, funct3, funct7, alu_ctrl_out);
        end
    endtask

    initial begin
        $dumpfile("alu_control.vcd");
        $dumpvars(0, alu_control_tb);

        $display("--- Testing Load/Store/Branch ---");
        check_alu_ctrl(2'b00, 3'b000, 7'b0000000, 4'b0000); // ADD
        check_alu_ctrl(2'b01, 3'b000, 7'b0000000, 4'b0001); // SUB

        $display("--- Testing R-Type ---");
        check_alu_ctrl(2'b10, 3'b000, 7'b0000000, 4'b0000); // add
        check_alu_ctrl(2'b10, 3'b000, 7'b0100000, 4'b0001); // sub
        check_alu_ctrl(2'b10, 3'b101, 7'b0000000, 4'b0110); // srl
        check_alu_ctrl(2'b10, 3'b101, 7'b0100000, 4'b0111); // sra
        check_alu_ctrl(2'b10, 3'b111, 7'b0000000, 4'b0010); // and

        $display("--- Testing I-Type ---");
        check_alu_ctrl(2'b11, 3'b000, 7'b0000000, 4'b0000); // addi
        check_alu_ctrl(2'b11, 3'b100, 7'b0000000, 4'b0100); // xori
        check_alu_ctrl(2'b11, 3'b101, 7'b0100000, 4'b0111); // srai

        $finish;
    end
endmodule