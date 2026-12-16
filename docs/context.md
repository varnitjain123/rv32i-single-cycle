# PROJECT CONTEXT: RV32I Single-Cycle Processor

## 1. Project Overview & Goals
- **Goal:** Build a working RV32I single-cycle processor from scratch in Verilog, along with several verified digital IP blocks, and a professional GitHub repository.
- **Timeline:** Winter break (Dec 7, 2026 – Jan 1, 2027) targeting 150–170 focused hours. College resumes Jan 2, 2027 (shifting to 6–8 hrs/week).
- **Environment:** Windows 11 host, Intel Core Ultra 9, 32GB RAM, RTX 5070, 1TB SSD. 
- **Toolchain:** WSL2 (Ubuntu 26.04), VS Code (with WSL extension), Git, Icarus Verilog (12.0), GTKWave (3.3.126), Verilator (5.032), Python (3.14.4).
- **Repository Structure:** `~/projects/rv32i-single-cycle` (github.com/varnitjain123/rv32i-single-cycle) containing `rtl/`, `tb/`, `docs/`, `scripts/`, `sw/`.

## 2. Rules for AI Assistant
1. **Do not give massive walls of code.** Give one module at a time.
2. **Wait for verification.** Do not move to the next task until the user confirms the self-checking testbench PASSes.
3. **Enforce verification.** Every RTL module must have a self-checking testbench (using `$display("PASS")` / `$display("FAIL")`).
4. **Enforce Git and Saving.** Remind the user to `Ctrl+S` (save) and run `git add / git commit` after every verified module.
5. **Accurate Status.** Never mark unverified or incomplete work as complete in project updates.

## 3. Master Schedule (Dec 7 – Jan 1)
- **Dec 7:** Environment & Repo setup.
- **Dec 8:** Combinational (Mux, Decoder, Adder) & Sequential (DFF) basics. 
- **Dec 9–10:** Counters, Shift Registers.
- **Dec 11:** ALU (Mandatory Milestone).
- **Dec 12:** Register File.
- **Dec 13:** Buffer / Debug Day.
- **Dec 14:** RV32I Instruction Set & Encoding.
- **Dec 15–17:** Instruction Memory, PC, Immediate Gen, Main Decoder, Data Memory, ALU Control.
- **Dec 18–19:** Single-Cycle Datapath Integration & Debugging (Mandatory Milestone).
- **Dec 20:** Buffer / Debug Day.
- **Dec 21–22:** Branch/Jump logic (Mandatory Milestone).
- **Dec 23:** U-Type Instructions.
- **Dec 24:** Comprehensive test program & regression (Mandatory Milestone).
- **Dec 25–26:** Repository professionalization (README, docs), code linting.
- **Dec 27:** Buffer / Debug Day.
- **Dec 28–30:** Stretch goals (riscv-tests, etc.).
- **Dec 31–Jan 1:** Wrap up, write break summary.
- **Post-Jan 2:** 6-8 hrs/week continuing toward pipeline and hazard handling.

## 4. Verified Completed Work
*Strictly only what has been actually executed and verified with PASS outputs.*
- **Environment:** Smoke-tested with a basic AND gate. All tools functional.
- **Repo:** Initialized, `.gitignore` created, first commit pushed to GitHub.
- **`mux4`, `decoder3to8`, `full_adder`:** Verified via self-checking TBs.
- **`dff`, `counter4`, `shift_reg8`:** Verified sequential logic blocks.
- **`alu` (32-bit ALU):** Verified via TB (13 PASS lines covering arithmetic, logic, shifts, signed/unsigned).
- **`regfile` (32x32 Register File):** Verified via TB (4 PASS lines covering dual read, write, hardwired x0).
- **`pc` (32-bit Program Counter):** Verified via TB (4 PASS lines covering reset, increment, jump).
- **`imem` (Instruction Memory):** Verified via TB (3 PASS lines reading from a pre-defined `sw/program.hex`).
- **`imm_gen` (Immediate Generator):** Verified via TB (5 PASS lines for I/S/B/U/J types).
- **`main_decoder` (Control Decoder):** Verified via TB (7 PASS lines for control signals).
- **`alu_control` (ALU Decoder):** Verified via TB (10 PASS lines for ALU op mapping).
- **`dmem` (Data Memory):** Verified via TB (PASS lines for sync write & comb read).
- **`rv32i_top` (Single-Cycle Datapath):** Integrated and verified with a 5-instruction test program. Output confirmed `SUCCESS: Processor executed instructions correctly!` with x1=5, x2=3, x3=8.
- **`branch_logic` (Branch/Jump Logic):** Integrated into top-level; regression test passed after fixing duplicate driver and ALU zero flag connection.

## 5. Current Task / Next Steps
- **In Progress:** Python Assembler Script (`scripts/assembler.py`).
- **Pending verification:** Real branching/looping program using assembled hex.
- **Next Milestone:** Comprehensive test program & regression (Dec 24).

## 6. Important Architecture Decisions
- **Testbenches:** Self-checking, using `!==` for strict logical equality.
- **Reset:** Active-low asynchronous reset (`rst_n`) used for all sequential logic.
- **Verilator:** Used for linting (`verilator --lint-only -Wall <file>`).
- **ALU Codes:** Localparams defined in `alu.v` (ALU_ADD=0, ALU_SUB=1, etc.).
- **Register File:** `x0` is hardwired to 0; writes to `x0` are ignored.
- **Instruction Memory:** Combinational read. Word-aligned addressing using `ram[addr[31:2]]`. Loads from `sw/program.hex` using `$readmemh`.
- **Branch/Jump:** Centralized in `branch_logic.v`; handles `beq`, `bne`, `blt`, `bge`, `bltu`/`bgeu` (simplified), `jal`, `jalr`.
- **Writeback MUX:** Selects `dmem_data` (load), `pc_current+4` (jump), or `alu_result` (default).

## 7. Known Issues / Outstanding Bugs
- **Harmless Warning:** `$readmemh(sw/program.hex)` warns "Not enough words in file for requested range [0:63]". File has 5 instructions, memory allocates 64. Can fix later by reducing RAM size or padding.
- **Memory Test Discrepancy:** Testbench printed `Memory[5] (expect 8) = 3`; the SUCCESS check did not include memory, so this needs verification in a future test (check dmem addressing and sw write data).
- **Simplified Unsigned Branches:** `bltu`/`bgeu` in `branch_logic.v` use simplified logic (not yet true unsigned comparison).

## 8. Reference RTL (Completed Modules - Key Excerpts)

### `rtl/alu.v`
```verilog
module alu (
    input wire [31:0] a, input wire [31:0] b, input wire [3:0] alu_op,
    output reg [31:0] result, output wire zero
);
    localparam ALU_ADD=0, ALU_SUB=1, ALU_AND=2, ALU_OR=3, ALU_XOR=4, ALU_SLL=5, ALU_SRL=6, ALU_SRA=7, ALU_SLT=8, ALU_SLTU=9;
    always @(*) begin
        case (alu_op)
            ALU_ADD: result = a + b;
            ALU_SUB: result = a - b;
            ALU_SRA: result = $signed(a) >>> b[4:0];
            ALU_SLT: result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;
            ALU_SLTU: result = (a < b) ? 32'd1 : 32'd0;
            default: result = 32'b0;
        endcase
    end
    assign zero = (result == 32'b0);
endmodule

module pc (
    input wire clk, input wire rst_n,
    input wire [31:0] next_pc, output reg [31:0] current_pc
);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) current_pc <= 32'b0;
        else        current_pc <= next_pc;
    end
endmodule

module imem (
    input wire [31:0] addr, output wire [31:0] instr
);
    reg [31:0] ram [0:63];
    initial begin
        $readmemh("sw/program.hex", ram);
    end
    assign instr = ram[addr[31:2]];
endmodule

module branch_logic (
    input wire [2:0] funct3, input wire alu_zero,
    input wire [31:0] alu_result, input wire branch, input wire jump,
    input wire [6:0] opcode, input wire [31:0] pc_current,
    input wire [31:0] imm_value, input wire [31:0] reg_data1,
    output wire branch_taken, output reg [31:0] pc_next
);
    reg take_branch;
    wire [31:0] pc_plus_4, branch_target, jalr_target;
    always @(*) begin
        take_branch = 1'b0;
        if (branch) begin
            case (funct3)
                3'b000: take_branch = alu_zero;                   // beq
                3'b001: take_branch = ~alu_zero;                  // bne
                3'b100: take_branch = alu_result[31];             // blt
                3'b101: take_branch = ~alu_result[31] | alu_zero; // bge
                3'b110: take_branch = ~alu_zero;                  // bltu (simplified)
                3'b111: take_branch = alu_zero;                   // bgeu (simplified)
                default: take_branch = 1'b0;
            endcase
        end
    end
    assign branch_taken = take_branch | jump;
    assign pc_plus_4 = pc_current + 32'd4;
    assign branch_target = pc_current + imm_value;
    assign jalr_target = (reg_data1 + imm_value) & 32'hFFFFFFFE;
    always @(*) begin
        if (opcode == 7'b1100111) pc_next = jalr_target;
        else if (jump || take_branch) pc_next = branch_target;
        else pc_next = pc_plus_4;
    end
endmodule