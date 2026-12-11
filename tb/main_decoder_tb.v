module main_decoder_tb;
    reg [6:0] opcode, funct7;
    reg [2:0] funct3;
    wire reg_write, mem_write, mem_read, alu_src, mem_to_reg, branch, jump;
    wire [1:0] alu_op;
    wire [2:0] imm_type;

    main_decoder uut(
        .opcode(opcode), .funct3(funct3), .funct7(funct7),
        .reg_write(reg_write), .mem_write(mem_write), .mem_read(mem_read),
        .alu_src(alu_src), .mem_to_reg(mem_to_reg), .branch(branch), .jump(jump),
        .alu_op(alu_op), .imm_type(imm_type)
    );

    task check_ctrl;
        input [6:0] op;
        input exp_reg_write, exp_mem_write, exp_mem_read, exp_alu_src, exp_mem_to_reg, exp_branch, exp_jump;
        input [1:0] exp_alu_op;
        input [2:0] exp_imm_type;
        begin
            opcode = op; funct3 = 3'b0; funct7 = 7'b0; #10;
            if ({reg_write, mem_write, mem_read, alu_src, mem_to_reg, branch, jump} !== 
                {exp_reg_write, exp_mem_write, exp_mem_read, exp_alu_src, exp_mem_to_reg, exp_branch, exp_jump} ||
                alu_op !== exp_alu_op || imm_type !== exp_imm_type) begin
                $display("FAIL: opcode=%b", opcode);
                $display("  Got: reg_wr=%b mem_wr=%b mem_rd=%b alu_src=%b mem_to_reg=%b br=%b jmp=%b alu_op=%b imm=%d", 
                          reg_write, mem_write, mem_read, alu_src, mem_to_reg, branch, jump, alu_op, imm_type);
            end else begin
                $display("PASS: opcode=%b", opcode);
            end
        end
    endtask

    initial begin
        $dumpfile("main_decoder.vcd");
        $dumpvars(0, main_decoder_tb);

        $display("--- Testing Main Decoder ---");
        // R-Type (0110011)
        check_ctrl(7'b0110011, 1, 0, 0, 0, 0, 0, 0, 2'b10, 3'd0);
        // I-Type ALU (0010011)
        check_ctrl(7'b0010011, 1, 0, 0, 1, 0, 0, 0, 2'b11, 3'd0);
        // I-Type Load (0000011)
        check_ctrl(7'b0000011, 1, 0, 1, 1, 1, 0, 0, 2'b00, 3'd0);
        // S-Type Store (0100011)
        check_ctrl(7'b0100011, 0, 1, 0, 1, 0, 0, 0, 2'b00, 3'd1);
        // B-Type Branch (1100011)
        check_ctrl(7'b1100011, 0, 0, 0, 0, 0, 1, 0, 2'b01, 3'd2);
        // U-Type (0110111)
        check_ctrl(7'b0110111, 1, 0, 0, 1, 0, 0, 0, 2'b00, 3'd3);
        // J-Type Jump (1101111)
        check_ctrl(7'b1101111, 1, 0, 0, 0, 0, 0, 1, 2'b00, 3'd4);

        $finish;
    end
endmodule