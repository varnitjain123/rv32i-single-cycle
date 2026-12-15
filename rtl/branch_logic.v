module branch_logic (
    input wire [2:0] funct3,
    input wire alu_zero,
    input wire [31:0] alu_result,
    input wire branch,
    input wire jump,
    input wire [6:0] opcode,
    input wire [31:0] pc_current,
    input wire [31:0] imm_value,
    input wire [31:0] reg_data1,
    output wire branch_taken,
    output reg [31:0] pc_next
);

    reg take_branch;
    wire [31:0] pc_plus_4;
    wire [31:0] branch_target;
    wire [31:0] jalr_target;

    always @(*) begin
        take_branch = 1'b0;
        if (branch) begin
            case (funct3)
                3'b000: take_branch = alu_zero;                   // beq
                3'b001: take_branch = ~alu_zero;                  // bne
                3'b100: take_branch = alu_result[31];             // blt (sign bit)
                3'b101: take_branch = ~alu_result[31] | alu_zero; // bge
                3'b110: take_branch = ~alu_zero;                  // bltu (simplified)
                3'b111: take_branch = alu_zero;                   // bgeu (simplified)
                default: take_branch = 1'b0;
            endcase
        end
    end

    assign branch_taken = take_branch | jump;

    assign pc_plus_4      = pc_current + 32'd4;
    assign branch_target  = pc_current + imm_value;
    assign jalr_target    = (reg_data1 + imm_value) & 32'hFFFFFFFE;

    always @(*) begin
        if (opcode == 7'b1100111) begin
            pc_next = jalr_target;                // jalr
        end else if (jump || take_branch) begin
            pc_next = branch_target;              // jal or taken branch
        end else begin
            pc_next = pc_plus_4;                  // default
        end
    end

endmodule