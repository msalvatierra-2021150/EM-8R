
 // EM-8R ISA
 // Instruction encoding follows the Python assembler.
 //
 // [15:11] Opcode
 // [10:9]  Destination / operand register
 // [8:7]   Source register (register instructions)
 // [7:0]   Immediate / memory address / branch target
 //
 // Unused fields must be zero.

package em8r_isa_pkg;

    // =========================================
    // INSTRUCTION OPCODES (5 bits)
    // =========================================

    localparam logic [4:0] OP_NOP    = 5'b00000;
    localparam logic [4:0] OP_LDI    = 5'b00001;
    localparam logic [4:0] OP_LD     = 5'b00010;
    localparam logic [4:0] OP_ST     = 5'b00011;
    localparam logic [4:0] OP_MOV    = 5'b00100;

    // Arithmetic and logical instructions
    localparam logic [4:0] OP_ADD    = 5'b00101;
    localparam logic [4:0] OP_SUB    = 5'b00110;
    localparam logic [4:0] OP_AND    = 5'b00111;
    localparam logic [4:0] OP_OR     = 5'b01000;
    localparam logic [4:0] OP_XOR    = 5'b01001;
    localparam logic [4:0] OP_CMP    = 5'b01010;

    // Branch instructions
    localparam logic [4:0] OP_JMP    = 5'b01011;
    localparam logic [4:0] OP_JZ     = 5'b01100;
    localparam logic [4:0] OP_JNZ    = 5'b01101;
    localparam logic [4:0] OP_JC     = 5'b01110;
    localparam logic [4:0] OP_JNC    = 5'b10101;

    // Input / Output and processor control
    localparam logic [4:0] OP_IN     = 5'b01111;
    localparam logic [4:0] OP_OUT    = 5'b10000;
    localparam logic [4:0] OP_HLT    = 5'b10001;

    // Immediate operations
    localparam logic [4:0] OP_ADDI   = 5'b10010;
    localparam logic [4:0] OP_CMPI   = 5'b10011;
    localparam logic [4:0] OP_MATCHI = 5'b10100;
    localparam logic [4:0] OP_MOVI   = 5'b10110;

    // =========================================
    // ALU CONTROL SIGNALS (3 bits)
    // =========================================

    localparam logic [2:0] ALU_ADD    = 3'b000;
    localparam logic [2:0] ALU_SUB    = 3'b001;
    localparam logic [2:0] ALU_AND    = 3'b010;
    localparam logic [2:0] ALU_OR     = 3'b011;
    localparam logic [2:0] ALU_XOR    = 3'b100;
    localparam logic [2:0] ALU_MATCHI = 3'b101;

    // =========================================
    // WRITEBACK SELECTOR (2 bits)
    // =========================================

    localparam logic [1:0] WB_ALU = 2'b00;
    localparam logic [1:0] WB_RS  = 2'b01;
    localparam logic [1:0] WB_IMM = 2'b10;
    localparam logic [1:0] WB_EXT = 2'b11;

    // =========================================
    // BRANCH CONTROL SIGNALS (3 bits)
    // =========================================

    localparam logic [2:0] BR_NONE   = 3'b000;
    localparam logic [2:0] BR_ALWAYS = 3'b001;
    localparam logic [2:0] BR_Z      = 3'b010;
    localparam logic [2:0] BR_NZ     = 3'b011;
    localparam logic [2:0] BR_C      = 3'b100;
    localparam logic [2:0] BR_NC     = 3'b101;

endpackage
