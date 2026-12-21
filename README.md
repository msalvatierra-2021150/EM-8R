# EM-8R — 8-Bit Processor

**Digital Systems Final Project | John Brown University | Fall 2026**

EM-8R is a custom 8-bit programmable processor designed in SystemVerilog and implemented on the Terasic DE2-115 FPGA. The project combines an original instruction set architecture (ISA), a register-based datapath, separate instruction and data memories, control logic, and a Python two-pass assembler.

EM-8R also introduces a custom instruction, `MATCHI`, that measures the bitwise similarity between two 8-bit patterns directly in hardware.

## Features

- 8-bit datapath with four general-purpose registers.
- Fixed-length 16-bit instructions.
- Harvard architecture with separate instruction ROM and data RAM.
- Arithmetic, logical, memory, comparison, branching, and input/output operations.
- Zero, Carry, and Negative condition flags.
- Python assembler with symbolic labels, operand validation, and error checking.
- HEX and Quartus Memory Initialization File (MIF) generation.
- Custom hardware-based binary pattern matching instruction.
- FPGA implementation with switch inputs, output register, and register debugging.

## Architecture

| Component | Specification |
| --- | --- |
| Data width | 8 bits |
| Instruction width | 16 bits |
| General-purpose registers | 4 × 8 bits (`R0`–`R3`) |
| Program counter (PC) | 8 bits |
| Instruction register (IR) | 16 bits |
| Instruction memory | 256 × 16 bits |
| Data memory | 256 × 8 bits |
| Condition flags | Zero (Z), Carry (C), Negative (N) |
| Memory organization | Harvard architecture |
| Control | Multicycle finite-state control |
| Target hardware | Terasic DE2-115, Cyclone IV E EP4CE115 |
| RTL language | SystemVerilog |
| Assembler | Python |

### System overview

```mermaid
flowchart TD
    ASM["Assembly source"] --> AS["Python two-pass assembler"]
    AS --> HEX["HEX / MIF program image"]
    HEX --> ROM["Instruction ROM · 256 × 16"]
    PC["Program counter · 8 bits"] --> ROM
    ROM --> DEC["Instruction fetch and decode"]
    DEC --> CTRL["Control logic"]
    DEC --> REG["Register file · R0–R3"]
    CTRL --> ALU["8-bit ALU"]
    REG --> ALU
    REG --> RAM["Data RAM · 256 × 8"]
    ALU --> WB["Writeback"]
    RAM --> WB
    IN["8-bit input"] --> WB
    WB --> REG
    ALU --> FLAGS["Z / C / N flags"]
    CTRL --> BR["Branch control"]
    FLAGS --> BR
    BR --> PC
    REG --> OUT["8-bit output register"]
```

The instruction fetch unit retrieves the instruction addressed by the PC. The decoder and control logic determine the operation, operand sources, and writeback destination. The execution datapath performs the operation, while the branch control unit determines whether execution continues sequentially or jumps to a new address.

### Status flags

| Flag | Meaning |
| --- | --- |
| Z | Set when the ALU result is zero. |
| C | Carry-out for addition; no-borrow for subtraction. |
| N | Most significant bit of the ALU result. |

## Instruction Set Architecture

All instructions are 16 bits long. The five most significant bits, `[15:11]`, contain the opcode. The remaining bits encode operands according to the instruction format.

| Format | Purpose |
| --- | --- |
| R | Register-to-register operations |
| I | Immediate and memory operations |
| J | Jump and conditional branch operations |
| P | Input/output operations |
| N | Instructions without operands |

### Principal instructions

The following opcode values are hexadecimal and correspond to the instructions documented in the final project report.

| Opcode | Mnemonic | Operation |
| --- | --- | --- |
| `00` | NOP | No operation |
| `01` | LDI | Load an immediate value |
| `02` | LD | Read from data memory |
| `03` | ST | Write to data memory |
| `04` | MOV | Copy a register value |
| `05` | ADD | Add registers |
| `06` | SUB | Subtract registers |
| `07` | AND | Bitwise AND |
| `08` | OR | Bitwise OR |
| `09` | XOR | Bitwise XOR |
| `0A` | CMP | Compare registers |
| `0B` | JMP | Unconditional jump |
| `0C` | JZ | Jump if zero |
| `0D` | JNZ | Jump if not zero |
| `0E` | JC | Jump if carry |
| `0F` | IN | Read input switches |
| `10` | OUT | Write to the output register |
| `11` | HLT | Halt the processor |
| `14` | MATCHI | Calculate binary pattern similarity |

The FPGA tests also include `CMPI` (compare immediate). This table lists the principal instructions from the report rather than an exhaustive opcode reference.

## Custom Instruction: MATCHI

`MATCHI` compares the contents of a destination register with an 8-bit immediate pattern. It performs a bitwise XNOR followed by a population count, returning the number of matching bits.

```text
MATCHI(Rd, pattern) = popcount(XNOR(Rd, pattern))
```

The score ranges from 0 (no matching bits) to 8 (identical patterns) and is written back to the destination register. The instruction updates Z and N from the result and clears C.

For example:

```text
Register:   10110010
Pattern:    10100011
XNOR:       11101110
Score:      6
```

This operation demonstrates how application-specific functionality can be integrated directly into a custom processor ISA and execution datapath.

## Python Two-Pass Assembler

The assembler translates human-readable assembly programs into 16-bit machine instructions.

1. **Pass 1 — Symbol resolution:** Reads the source program, removes comments, identifies labels, and builds a symbol table.
2. **Pass 2 — Instruction encoding:** Validates instructions and operands, resolves label addresses, encodes machine instructions, and generates memory initialization files.

Supported operands include the registers `R0`–`R3`, immediate values, data memory addresses, and symbolic labels.

The assembler generates:

- **HEX:** Machine instructions for simulation and instruction memory initialization.
- **MIF:** Memory Initialization File for use in Intel Quartus.

## Example Program

The following assembly program adds 5 and 3, stores the result in RAM, sends the result to the output register, and halts.

```asm
START:
    LDI R0, #5
    LDI R1, #3
    ADD R0, R1
    ST R0, [0x20]
    OUT R0
    HLT
```

Expected machine code:

```text
0805
0A03
2880
1820
8000
8800
```

Expected results after execution:

| Location | Expected value |
| --- | --- |
| R0 | `0x08` (8) |
| R1 | `0x03` (3) |
| RAM address `0x20` | `0x08` |
| Output register | `0x08` |
| Halted | `1` |

## Getting Started

### Requirements

- Python 3 for the assembler.
- Questa/ModelSim or another compatible SystemVerilog simulator for RTL verification.
- Intel Quartus Prime with Cyclone IV E device support for FPGA synthesis and programming.
- Terasic DE2-115 FPGA development board for hardware testing.

### Assemble and simulate

1. Write an assembly program using the EM-8R ISA.
2. Run the project's Python assembler to produce the HEX and MIF memory images.
3. Place the generated HEX in `mem/program_isa.hex` relative to the simulation working directory, or configure the top-level CPU's `INIT_FILE` parameter to point to the generated file.
4. Compile the SystemVerilog source files and CPU testbench in the simulator.
5. Reset the processor, enable execution, and observe the PC, general-purpose registers, status flags, output register, and halt signal.

### Deploy to the FPGA

1. Open the Quartus project and confirm that the target device is the Cyclone IV E EP4CE115.
2. Update the instruction memory initialization image with your assembled program.
3. Verify the board-level pin assignments for the clock, reset, execution control, input switches, and output interface.
4. Compile the design in Quartus.
5. Program the DE2-115 FPGA using the Quartus Programmer.
6. Reset the processor, enable execution, and compare the observed hardware outputs with the expected results.

> The top-level CPU module is `em8r_cpu`. Its default program initialization file is `mem/program_isa.hex`.

## Verification

The final project implementation tested the following processor capabilities on the DE2-115:

| Test | Expected behavior |
| --- | --- |
| Arithmetic | Adding 10 and 20 produces 30 at the output. |
| Register and immediate comparison | CMP and CMPI update comparison flags correctly. |
| Data memory | Stored values can be read back into registers. |
| MATCHI | The output reflects the number of matching bits in two patterns. |

The CPU exposes debug outputs for all four registers, the current instruction, the program counter, and status flags to facilitate simulation and hardware verification.

## Future Work

- Expand the processor verification suite and edge-case coverage.
- Document FPGA resource utilization and timing performance.
- Compare MATCHI hardware results against a Python reference model.
- Extend the instruction set and explore additional application-specific operations.

## Authors

- **Michael Salvatierra**
- **Elias Sabillon**

Developed as the Digital Systems final project at John Brown University, Fall 2026.
