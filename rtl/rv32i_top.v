module rv32i_top (
    input wire clk,
    input wire rst_n
);

    // ==========================================
    // 1. INTERNAL WIRES
    // ==========================================
    wire [31:0] pc_current, pc_next;
    wire [31:0] instruction;

    // Control signals
    wire reg_write, mem_write, mem_read, alu_src, mem_to_reg, branch, jump;
    wire [1:0] alu_op;
    wire [3:0] alu_ctrl_out;
    wire [2:0] imm_type;

    // Datapath wires
    wire [31:0] imm_value;
    wire [31:0] reg_data1, reg_data2;
    wire [31:0] alu_in_b, alu_result;
    wire [31:0] dmem_data;
    wire [31:0] reg_write_data;
    wire        alu_zero;
    wire        branch_taken;

    // ==========================================
    // 2. MODULE INSTANTIATIONS
    // ==========================================
    pc my_pc (
        .clk(clk), .rst_n(rst_n), .next_pc(pc_next), .current_pc(pc_current)
    );

    imem my_imem (
        .addr(pc_current), .instr(instruction)
    );

    main_decoder my_decoder (
        .opcode(instruction[6:0]),
        .funct3(instruction[14:12]),
        .funct7(instruction[31:25]),
        .reg_write(reg_write), .mem_write(mem_write), .mem_read(mem_read),
        .alu_src(alu_src), .mem_to_reg(mem_to_reg), .branch(branch), .jump(jump),
        .alu_op(alu_op), .imm_type(imm_type)
    );

    regfile my_regfile (
        .clk(clk), .we(reg_write),
        .w_addr(instruction[11:7]), .w_data(reg_write_data),
        .r_addr1(instruction[19:15]), .r_data1(reg_data1),
        .r_addr2(instruction[24:20]), .r_data2(reg_data2)
    );

    imm_gen my_imm_gen (
        .instr(instruction), .imm_type(imm_type), .imm(imm_value)
    );

    alu_control my_alu_ctrl (
        .alu_op(alu_op), .funct3(instruction[14:12]), .funct7(instruction[31:25]),
        .alu_ctrl_out(alu_ctrl_out)
    );

    // MUX: Register 2 or Immediate for ALU input B
    assign alu_in_b = (alu_src) ? imm_value : reg_data2;

    alu my_alu (
        .a(reg_data1), .b(alu_in_b), .alu_op(alu_ctrl_out),
        .result(alu_result), .zero(alu_zero)
    );

    dmem my_dmem (
        .clk(clk), .mem_write(mem_write), .mem_read(mem_read),
        .addr(alu_result), .write_data(reg_data2), .read_data(dmem_data)
    );

    // Writeback MUX: Data Memory, PC+4 (for jumps), or ALU result
    assign reg_write_data = (mem_to_reg) ? dmem_data :
                            (jump ? (pc_current + 32'd4) : alu_result);

    // ==========================================
    // 3. NEXT PC LOGIC (Branch/Jump)
    // ==========================================
    branch_logic my_branch_logic (
        .funct3(instruction[14:12]),
        .alu_zero(alu_zero),
        .alu_result(alu_result),
        .branch(branch),
        .jump(jump),
        .opcode(instruction[6:0]),
        .pc_current(pc_current),
        .imm_value(imm_value),
        .reg_data1(reg_data1),
        .branch_taken(branch_taken),
        .pc_next(pc_next)
    );

endmodule