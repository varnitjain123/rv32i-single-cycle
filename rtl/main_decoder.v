module main_decoder (
    input wire [6:0] opcode,
    input wire [2:0] funct3,
    input wire [6:0] funct7,
    output reg reg_write,
    output reg mem_write,
    output reg mem_read,
    output reg alu_src,
    output reg mem_to_reg,
    output reg branch,
    output reg jump,
    output reg [1:0] alu_op,    // 00=ADD, 01=SUB, 10=R-Type, 11=I-Type
    output reg [2:0] imm_type   // 0=I, 1=S, 2=B, 3=U, 4=J
);

    always @(*) begin
        // Default values (safe state)
        reg_write  = 1'b0;
        mem_write  = 1'b0;
        mem_read   = 1'b0;
        alu_src    = 1'b0;
        mem_to_reg = 1'b0;
        branch     = 1'b0;
        jump       = 1'b0;
        alu_op     = 2'b00;
        imm_type   = 3'd0;

        case (opcode)
            // R-Type (add, sub, and, or, etc.)
            7'b0110011: begin
                reg_write = 1'b1;
                alu_src   = 1'b0;
                alu_op    = 2'b10; 
            end
            
            // I-Type ALU (addi, andi, etc.)
            7'b0010011: begin
                reg_write = 1'b1;
                alu_src   = 1'b1;
                alu_op    = 2'b11; 
                imm_type  = 3'd0;
            end
            
            // I-Type Load (lw)
            7'b0000011: begin
                reg_write  = 1'b1;
                mem_read   = 1'b1;
                alu_src    = 1'b1;
                mem_to_reg = 1'b1;
                alu_op     = 2'b00; 
                imm_type   = 3'd0;
            end
            
            // S-Type Store (sw)
            7'b0100011: begin
                mem_write = 1'b1;
                alu_src   = 1'b1;
                alu_op    = 2'b00; 
                imm_type  = 3'd1;
            end
            
            // B-Type Branch (beq, bne, etc.)
            7'b1100011: begin
                branch   = 1'b1;
                alu_op   = 2'b01; 
                imm_type = 3'd2;
            end
            
            // U-Type (lui, auipc)
            7'b0110111, 7'b0010111: begin
                reg_write = 1'b1;
                alu_src   = 1'b1;
                alu_op    = 2'b00;
                imm_type  = 3'd3;
            end
            
            // J-Type Jump (jal)
            7'b1101111: begin
                reg_write = 1'b1;
                jump      = 1'b1;
                imm_type  = 3'd4;
            end
            
            // I-Type Jump (jalr)
            7'b1100111: begin
                reg_write = 1'b1;
                jump      = 1'b1;
                alu_src   = 1'b1;
                alu_op    = 2'b00;
                imm_type  = 3'd0;
            end
            
            default: ; // Keep defaults
        endcase
    end
endmodule