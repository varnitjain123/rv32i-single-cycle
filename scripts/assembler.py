#!/usr/bin/env python3
"""
Simple RV32I Assembler
Supports: addi, add, sub, and, or, xor, sll, srl, sra, slt, sltu,
          lw, sw, beq, bne, blt, bge, jal, jalr, lui, auipc, nop
Labels supported for branches/jumps.
Outputs hex file compatible with $readmemh.
"""

import sys
import re

OPCODES = {
    'OP':     0b0110011,
    'OP-IMM': 0b0010011,
    'LOAD':   0b0000011,
    'STORE':  0b0100011,
    'BRANCH': 0b1100011,
    'JAL':    0b1101111,
    'JALR':   0b1100111,
    'LUI':    0b0110111,
    'AUIPC':  0b0010111,
}

FUNCT3 = {
    'add': 0, 'sub': 0, 'and': 7, 'or': 6, 'xor': 4,
    'sll': 1, 'srl': 5, 'sra': 5, 'slt': 2, 'sltu': 3,
    'addi': 0, 'andi': 7, 'ori': 6, 'xori': 4, 'slli': 1,
    'srli': 5, 'srai': 5, 'slti': 2, 'sltiu': 3,
    'lw': 2, 'sw': 2,
    'beq': 0, 'bne': 1, 'blt': 4, 'bge': 5,
    'jalr': 0,
}

FUNCT7 = {
    'add': 0b0000000, 'sub': 0b0100000, 'and': 0b0000000, 'or': 0b0000000,
    'xor': 0b0000000, 'sll': 0b0000000, 'srl': 0b0000000, 'sra': 0b0100000,
    'slt': 0b0000000, 'sltu': 0b0000000,
}

def reg(x):
    return int(x.lstrip('x'))

def parse_imm(s):
    return int(s, 0)

def encode_r_type(op, rd, rs1, rs2):
    f3 = FUNCT3[op]
    f7 = FUNCT7[op]
    return (f7 << 25) | (rs2 << 20) | (rs1 << 15) | (f3 << 12) | (rd << 7) | OPCODES['OP']

def encode_i_type(op, rd, rs1, imm):
    f3 = FUNCT3[op]
    imm &= 0xFFF
    if op in ('srai',):
        imm = (0b0100000 << 5) | (imm & 0x1F)
    return ((imm & 0xFFF) << 20) | (rs1 << 15) | (f3 << 12) | (rd << 7) | OPCODES['OP-IMM']

def encode_load(rd, rs1, imm):
    return ((imm & 0xFFF) << 20) | (rs1 << 15) | (2 << 12) | (rd << 7) | OPCODES['LOAD']

def encode_store(rs1, rs2, imm):
    imm &= 0xFFF
    imm_hi = (imm >> 5) & 0x7F
    imm_lo = imm & 0x1F
    return (imm_hi << 25) | (rs2 << 20) | (rs1 << 15) | (2 << 12) | (imm_lo << 7) | OPCODES['STORE']

def encode_branch(op, rs1, rs2, imm):
    f3 = FUNCT3[op]
    imm &= 0x1FFF
    bit12 = (imm >> 12) & 1
    bit11 = (imm >> 11) & 1
    bits10_5 = (imm >> 5) & 0x3F
    bits4_1 = (imm >> 1) & 0xF
    return (bit12 << 31) | (bits10_5 << 25) | (rs2 << 20) | (rs1 << 15) | (f3 << 12) | (bits4_1 << 8) | (bit11 << 7) | OPCODES['BRANCH']

def encode_jal(rd, imm):
    imm &= 0x1FFFFF
    bit20 = (imm >> 20) & 1
    bits10_1 = (imm >> 1) & 0x3FF
    bit11 = (imm >> 11) & 1
    bits19_12 = (imm >> 12) & 0xFF
    return (bit20 << 31) | (bits10_1 << 21) | (bit11 << 20) | (bits19_12 << 12) | (rd << 7) | OPCODES['JAL']

def encode_jalr(rd, rs1, imm):
    return ((imm & 0xFFF) << 20) | (rs1 << 15) | (0 << 12) | (rd << 7) | OPCODES['JALR']

def encode_u_type(op, rd, imm):
    return ((imm & 0xFFFFF000) | (rd << 7) | OPCODES[op])

def assemble(lines):
    labels = {}
    pc = 0
    instructions = []
    
    # First pass: labels
    for line in lines:
        line = line.split('#')[0].strip()
        if not line:
            continue
        if line.endswith(':'):
            labels[line[:-1]] = pc
            continue
        instructions.append((line, pc))
        pc += 4
    
    # Second pass: encode
    hex_words = []
    for line, pc in instructions:
        parts = re.split(r'[,\s]+', line.strip())
        op = parts[0]
        
        if op == 'nop':
            hex_words.append(0x00000013)
            continue
        
        if op in ('add', 'sub', 'and', 'or', 'xor', 'sll', 'srl', 'sra', 'slt', 'sltu'):
            rd, rs1, rs2 = reg(parts[1]), reg(parts[2]), reg(parts[3])
            word = encode_r_type(op, rd, rs1, rs2)
        elif op in ('addi', 'andi', 'ori', 'xori', 'slti', 'sltiu'):
            rd, rs1, imm = reg(parts[1]), reg(parts[2]), parse_imm(parts[3])
            word = encode_i_type(op, rd, rs1, imm)
        elif op in ('slli', 'srli', 'srai'):
            rd, rs1, imm = reg(parts[1]), reg(parts[2]), parse_imm(parts[3])
            word = encode_i_type(op, rd, rs1, imm)
        elif op == 'lw':
            # lw rd, imm(rs1)
            rd = reg(parts[1])
            m = re.match(r'(-?\w+)\((x\d+)\)', parts[2])
            imm = parse_imm(m.group(1))
            rs1 = reg(m.group(2))
            word = encode_load(rd, rs1, imm)
        elif op == 'sw':
            # sw rs2, imm(rs1)
            rs2 = reg(parts[1])
            m = re.match(r'(-?\w+)\((x\d+)\)', parts[2])
            imm = parse_imm(m.group(1))
            rs1 = reg(m.group(2))
            word = encode_store(rs1, rs2, imm)
        elif op in ('beq', 'bne', 'blt', 'bge'):
            rs1, rs2 = reg(parts[1]), reg(parts[2])
            target = parts[3]
            if target in labels:
                imm = labels[target] - pc
            else:
                imm = parse_imm(target)
            word = encode_branch(op, rs1, rs2, imm)
        elif op == 'jal':
            if len(parts) == 2:
                rd = 1  # default ra
                target = parts[1]
            else:
                rd = reg(parts[1])
                target = parts[2]
            if target in labels:
                imm = labels[target] - pc
            else:
                imm = parse_imm(target)
            word = encode_jal(rd, imm)
        elif op == 'jalr':
            rd = reg(parts[1])
            rs1 = reg(parts[2])
            imm = parse_imm(parts[3]) if len(parts) > 3 else 0
            word = encode_jalr(rd, rs1, imm)
        elif op == 'lui':
            rd = reg(parts[1])
            imm = parse_imm(parts[2]) << 12
            word = encode_u_type('LUI', rd, imm)
        elif op == 'auipc':
            rd = reg(parts[1])
            imm = parse_imm(parts[2]) << 12
            word = encode_u_type('AUIPC', rd, imm)
        else:
            raise ValueError(f"Unknown instruction: {op}")
        
        hex_words.append(word)
    
    return hex_words

if __name__ == '__main__':
    if len(sys.argv) != 3:
        print("Usage: python3 scripts/assembler.py input.s output.hex")
        sys.exit(1)
    
    with open(sys.argv[1], 'r') as f:
        lines = f.readlines()
    
    hex_words = assemble(lines)
    
    with open(sys.argv[2], 'w') as f:
        for word in hex_words:
            f.write(f"{word:08X}\n")
    
    print(f"Assembled {len(hex_words)} instructions -> {sys.argv[2]}")