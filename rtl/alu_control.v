module alu_control (
    input wire [1:0] alu_op,    // From Main Decoder
    input wire [2:0] funct3,    // From Instruction
    input wire [6:0] funct7,    // From Instruction
    output reg [3:0] alu_ctrl_out // To ALU
);

    // ALU Operation Codes (must match your alu.v localparams)
    localparam ALU_ADD  = 4'b0000;
    localparam ALU_SUB  = 4'b0001;
    localparam ALU_AND  = 4'b0010;
    localparam ALU_OR   = 4'b0011;
    localparam ALU_XOR  = 4'b0100;
    localparam ALU_SLL  = 4'b0101;
    localparam ALU_SRL  = 4'b0110;
    localparam ALU_SRA  = 4'b0111;
    localparam ALU_SLT  = 4'b1000;
    localparam ALU_SLTU = 4'b1001;

    always @(*) begin
        case (alu_op)
            // 00: Load/Store (always ADD for address calculation)
            2'b00: alu_ctrl_out = ALU_ADD;
            
            // 01: Branch (always SUB to check equality)
            2'b01: alu_ctrl_out = ALU_SUB;
            
            // 10: R-Type (look at funct3 and funct7)
            2'b10: begin
                case (funct3)
                    3'b000: alu_ctrl_out = (funct7[5]) ? ALU_SUB : ALU_ADD; // sub vs add
                    3'b001: alu_ctrl_out = ALU_SLL;
                    3'b010: alu_ctrl_out = ALU_SLT;
                    3'b011: alu_ctrl_out = ALU_SLTU;
                    3'b100: alu_ctrl_out = ALU_XOR;
                    3'b101: alu_ctrl_out = (funct7[5]) ? ALU_SRA : ALU_SRL; // sra vs srl
                    3'b110: alu_ctrl_out = ALU_OR;
                    3'b111: alu_ctrl_out = ALU_AND;
                    default: alu_ctrl_out = ALU_ADD;
                endcase
            end
            
            // 11: I-Type (look at funct3 only, except for shifts)
            2'b11: begin
                case (funct3)
                    3'b000: alu_ctrl_out = ALU_ADD;  // addi
                    3'b001: alu_ctrl_out = ALU_SLL;  // slli
                    3'b010: alu_ctrl_out = ALU_SLT;  // slti
                    3'b011: alu_ctrl_out = ALU_SLTU; // sltiu
                    3'b100: alu_ctrl_out = ALU_XOR;  // xori
                    3'b101: alu_ctrl_out = (funct7[5]) ? ALU_SRA : ALU_SRL; // srai vs srli
                    3'b110: alu_ctrl_out = ALU_OR;   // ori
                    3'b111: alu_ctrl_out = ALU_AND;  // andi
                    default: alu_ctrl_out = ALU_ADD;
                endcase
            end
            
            default: alu_ctrl_out = ALU_ADD;
        endcase
    end
endmodule