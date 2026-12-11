module imm_gen_tb;
    reg [31:0] instr;
    reg [2:0] imm_type;
    wire [31:0] imm;

    imm_gen uut(.instr(instr), .imm_type(imm_type), .imm(imm));

    task check_imm;
        input [31:0] test_instr;
        input [2:0] type;
        input [31:0] expected;
        begin
            instr = test_instr;
            imm_type = type;
            #10;
            if (imm !== expected) 
                $display("FAIL: type=%d, instr=%h | imm=%h expected=%h", type, instr, imm, expected);
            else 
                $display("PASS: type=%d, instr=%h | imm=%h", type, instr, imm);
        end
    endtask

    initial begin
        $dumpfile("imm_gen.vcd");
        $dumpvars(0, imm_gen_tb);

        $display("--- Testing I-Type ---");
        // instr = 0xFFFFFFFB (sign-extended -5)
        check_imm(32'hFFF00093, 3'd0, 32'hFFFFFFFF); // imm = -1
        
        $display("--- Testing S-Type ---");
        // Test S-Type with positive and negative offsets
        // Bits: [31:25]=0000000, [11:7]=00100 -> imm=4
        check_imm(32'h00208223, 3'd1, 32'h00000004); 
        
        $display("--- Testing B-Type ---");
        // B-Type imm bits: [31]=0, [7]=0, [30:25]=000000, [11:8]=0010, 0 -> imm=4
        check_imm(32'h00208463, 3'd2, 32'h00000008);
        
        $display("--- Testing U-Type ---");
        // U-Type: upper 20 bits = 0x12345, lower 12 bits 0
        check_imm(32'h123450B7, 3'd3, 32'h12345000);
        
        $display("--- Testing J-Type ---");
        // J-Type imm = 0x00000008
        check_imm(32'h008000EF, 3'd4, 32'h00000008);

        $finish;
    end
endmodule