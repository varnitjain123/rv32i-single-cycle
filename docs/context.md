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
- **Dec 8:** Combinational (Mux, Decoder, Adder) & Sequential (DFF) basics. *(Current Day)*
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
- **Environment:** Smoke-tested with a basic AND gate (iverilog -> vvp -> gtkwave). All tools functional.
- **Repo:** Initialized, `.gitignore` created, first commit pushed to GitHub.
- **`mux4` (32-bit 4-to-1 Mux):** Verified via self-checking TB (4 PASS lines).
- **`decoder3to8` (3-to-8 Decoder):** Verified via self-checking TB (8 PASS lines).
- **`full_adder` (1-bit Full Adder):** Verified via self-checking TB (8 PASS lines).
- **`dff` (1-bit D Flip-Flop with active-low async reset):** Verified via self-checking TB (5 PASS lines testing clock edge, hold, and async reset).

## 5. Current Task / Next Steps
- **In Progress:** 4-bit Counter (`counter4`) with enable and async reset. User is about to run the testbench.
- **Pending verification:** 8-bit Shift Register.
- **Next Milestone:** 32-bit RV32I ALU.

## 6. Important Architecture Decisions
- **Testbenches:** Self-checking, using `!==` for strict logical equality.
- **Reset:** Active-low asynchronous reset (`rst_n`) used for all sequential logic.
- **Verilator:** Used for linting (`verilator --lint-only -Wall <file>`).

## 7. Known Issues / Outstanding Bugs
- `.gitignore` ignores `build/` (directory), but compiled binaries are currently named `build_mux4`, `build_decoder` in the root directory, so they are being tracked. *(Fix: output to a `build/` folder or add `build_*` to `.gitignore`).*

## 8. Reference RTL (Completed Modules)

### `rtl/mux4.v`
```verilog
module mux4 (
    input wire [1:0] sel,
    input wire [31:0] a, b, c, d,
    output reg [31:0] y
);
    always @(*) begin
        case (sel)
            2'b00: y = a;
            2'b01: y = b;
            2'b10: y = c;
            2'b11: y = d;
            default: y = 32'b0;
        endcase
    end
endmodule
module decoder3to8 (
    input wire [2:0] in,
    output reg [7:0] out
);
    always @(*) begin
        case (in)
            3'b000: out = 8'b00000001;
            3'b001: out = 8'b00000010;
            3'b010: out = 8'b00000100;
            3'b011: out = 8'b00001000;
            3'b100: out = 8'b00010000;
            3'b101: out = 8'b00100000;
            3'b110: out = 8'b01000000;
            3'b111: out = 8'b10000000;
            default: out = 8'b00000000;
        endcase
    end
endmodule
module full_adder (
    input wire a, b, cin,
    output wire sum, cout
);
    assign sum  = a ^ b ^ cin;
    assign cout = (a & b) | (cin & (a ^ b));
endmodule
module dff (
    input wire clk,
    input wire rst_n, // Active low reset
    input wire d,
    output reg q
);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            q <= 1'b0;
        end else begin
            q <= d;
        end
    end
endmodule

***

**Next Action:** Let me know when you are ready to continue with the `counter4` testbench. (I have the instructions from my previous message ready, so just say "Ready for counter" or "Update the file").