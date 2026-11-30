# EM-8R ISA v0.2
All legal v0.1 encodings remain unchanged. The 16-bit format remains `[15:12] opcode | [11:10] Rd | [9:8] subopcode or Rs | [7:0] operand`. See v0.1 for the original 14 instructions. New encodings below use the base word OR (Rd << 10) OR operand.

| Instruction | Base | Operand | Effect |
|---|---|---|---|
| ADDI Rd,#imm | E000 | imm8 | Rd += imm; Z,C,N updated |
| CMPI Rd,#imm | E100 | imm8 | flags from Rd - imm, no Rd write |
| LD Rd,[addr] | E200 | addr8 | Rd = RAM[addr] |
| ST Rd,[addr] | E300 | addr8 | RAM[addr] = Rd |
| MATCHI Rd,#imm | F000 | imm8 | Rd = 1 if equal, otherwise 0; flags unchanged (provisional definition) |
| IN Rd | F100 | zero | Rd = io_in |
| OUT Rd | F200 | zero | io_out = Rd |
| HLT | F300 | zero | only F300 legal; sticky halt, PC holds on HLT until reset |

LDI is an assembler alias of MOVI, not a separate encoding. RAM is 256 x 8, asynchronous read, synchronous write; contents are not initialized or reset. Store before loading. Reset clears registers, flags, PC, halt and output register. IN samples the external byte on execution; board inputs need suitable synchronization. All state writes are gated by execution enable, reset and valid. Invalid words advance PC without side effects. E000 is now legal; legacy invalid test words were replaced with malformed F encodings. The 2-bit writeback selector is preserved: 11 selects RAM or external input via input_select. MATCHI reuses XOR zero detection and produces a Boolean writeback. No changes to ALU, register file, PC or branch control are required.
