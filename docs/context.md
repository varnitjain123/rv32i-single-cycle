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

## 5. Current Task / Next Steps
- **In Progress:** Immediate Generator (`imm_gen`) for I, S, B, U, J types.
- **Pending verification:** Main Decoder, ALU Control, Data Memory.
- **Next Milestone:** Single-Cycle Datapath Integration (Dec 18-19).

## 6. Important Architecture Decisions
- **Testbenches:** Self-checking, using `!==` for strict logical equality.
- **Reset:** Active-low asynchronous reset (`rst_n`) used for all sequential logic.
- **Verilator:** Used for linting (`verilator --lint-only -Wall <file>`).
- **ALU Codes:** Localparams defined in `alu.v` (ALU_ADD=0, ALU_SUB=1, etc.).
- **Register File:** `x0` is hardwired to 0; writes to `x0` are ignored.
- **Instruction Memory:** Combinational read. Word-aligned addressing using `ram[addr[31:2]]`. Loads from `sw/program.hex` using `$readmemh`.

## 7. Known Issues / Outstanding Bugs
- None currently. `.gitignore` updated to ignore `build_*` compiled binaries.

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
            // ... (logic and shifts) ...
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