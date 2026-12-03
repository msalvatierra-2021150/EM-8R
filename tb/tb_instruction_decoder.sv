`timescale 1ns/1ps
// Standalone combinational decoder test: no clock required.
module tb_instruction_decoder;
    import em8r_isa_pkg::*;

    logic [15:0] instruction;
    logic [4:0] opcode;
    logic [1:0] rd_addr, rs_addr;
    logic [7:0] immediate, branch_addr;
    logic valid, reg_write, flag_write;
    logic [2:0] alu_op, branch_type;
    logic [1:0] writeback_sel;
    logic use_immediate, mem_write, io_write, input_select, match_result, halt_request;
    integer passed = 0;

    instruction_decoder dut (
        .instruction(instruction), .opcode(opcode),
        .rd_addr(rd_addr), .rs_addr(rs_addr),
        .immediate(immediate), .branch_addr(branch_addr),
        .valid(valid), .reg_write(reg_write),
        .flag_write(flag_write), .alu_op(alu_op),
        .writeback_sel(writeback_sel), .branch_type(branch_type),
        .use_immediate(use_immediate), .mem_write(mem_write), .io_write(io_write),
        .input_select(input_select), .match_result(match_result), .halt_request(halt_request)
    );

    // Check every decoder output, including raw fields and safety controls.
    task automatic expect_decode(
        input string label_text,
        input logic [15:0] word,
        input logic exp_valid,
        input logic exp_reg_write,
        input logic exp_flag_write,
        input logic [2:0] exp_alu,
        input logic [1:0] exp_wb,
        input logic [2:0] exp_branch,
        input logic [5:0] exp_extra = 6'b0
    );
        instruction = word;
        #1; // Allow combinational logic to settle.

        if ({opcode, rd_addr, rs_addr, immediate, branch_addr} !==
            {word[15:11], word[10:9], word[8:7], word[7:0], word[7:0]} ||
            {valid, reg_write, flag_write, alu_op, writeback_sel, branch_type} !==
            {exp_valid, exp_reg_write, exp_flag_write, exp_alu, exp_wb, exp_branch} ||
            {use_immediate, mem_write, io_write, input_select, match_result, halt_request} !== exp_extra) begin
            $display("FAIL %-36s instruction=%04h", label_text, word);
            $display("  raw: opcode=%h rd=%0d rs=%0d imm=%02h target=%02h",
                     opcode, rd_addr, rs_addr, immediate, branch_addr);
            $display("  control GOT: valid=%b reg_wr=%b flag_wr=%b alu=%b wb=%b branch=%b",
                     valid, reg_write, flag_write, alu_op, writeback_sel, branch_type);
            $display("  control EXP: valid=%b reg_wr=%b flag_wr=%b alu=%b wb=%b branch=%b",
                     exp_valid, exp_reg_write, exp_flag_write, exp_alu, exp_wb, exp_branch);
            $display("  extra GOT=%b EXP=%b",
                     {use_immediate, mem_write, io_write, input_select, match_result, halt_request}, exp_extra);
            $fatal(1, "Decoder mismatch");
        end
        passed++;
        $display("PASS %-36s word=%04h", label_text, word);
    endtask

    initial begin
        // Legal ISA encodings. All numbers are hexadecimal.
        expect_decode("NOP",             16'h0000, 1,0,0, ALU_ADD,WB_ALU,BR_NONE);
        expect_decode("MOVI R0, #05",    16'hB005, 1,1,0, ALU_ADD,WB_IMM,BR_NONE);
        expect_decode("MOVI R1, #03",    16'hB203, 1,1,0, ALU_ADD,WB_IMM,BR_NONE);
        expect_decode("MOVI R2, #80",    16'hB480, 1,1,0, ALU_ADD,WB_IMM,BR_NONE);
        expect_decode("MOVI R3, #FF",    16'hB6FF, 1,1,0, ALU_ADD,WB_IMM,BR_NONE);
        expect_decode("MOV R0, R1",      16'h2080, 1,1,0, ALU_ADD,WB_RS, BR_NONE);
        expect_decode("MOV R2, R3",      16'h2580, 1,1,0, ALU_ADD,WB_RS, BR_NONE);
        expect_decode("ADD R0, R1",      16'h2880, 1,1,1, ALU_ADD,WB_ALU,BR_NONE);
        expect_decode("SUB R0, R1",      16'h3080, 1,1,1, ALU_SUB,WB_ALU,BR_NONE);
        expect_decode("AND R0, R1",      16'h3880, 1,1,1, ALU_AND,WB_ALU,BR_NONE);
        expect_decode("OR R3, R1",       16'h4680, 1,1,1, ALU_OR, WB_ALU,BR_NONE);
        expect_decode("XOR R0, R1",      16'h4880, 1,1,1, ALU_XOR,WB_ALU,BR_NONE);
        expect_decode("CMP R0, R1",      16'h5080, 1,0,1, ALU_SUB,WB_ALU,BR_NONE);
        expect_decode("JMP 02",          16'h5802, 1,0,0, ALU_ADD,WB_ALU,BR_ALWAYS);
        expect_decode("JZ 08",           16'h6008, 1,0,0, ALU_ADD,WB_ALU,BR_Z);
        expect_decode("JNZ 03",          16'h6803, 1,0,0, ALU_ADD,WB_ALU,BR_NZ);
        expect_decode("JC 0C",           16'h700C, 1,0,0, ALU_ADD,WB_ALU,BR_C);
        expect_decode("JNC 0D",          16'hA80D, 1,0,0, ALU_ADD,WB_ALU,BR_NC);

        // Direct five-bit opcodes, including every formerly extended operation.
        expect_decode("LDI R1,#FF",     16'h0AFF, 1,1,0, ALU_ADD,WB_IMM,BR_NONE);
        expect_decode("ADDI R3,#FF",    16'h96FF, 1,1,1, ALU_ADD,WB_ALU,BR_NONE,6'b100000);
        expect_decode("CMPI R2,#80",    16'h9C80, 1,0,1, ALU_SUB,WB_ALU,BR_NONE,6'b100000);
        expect_decode("LD R1,[FF]",     16'h12FF, 1,1,0, ALU_ADD,WB_EXT,BR_NONE);
        expect_decode("ST R3,[80]",     16'h1E80, 1,0,0, ALU_ADD,WB_ALU,BR_NONE,6'b010000);
        expect_decode("MATCHI R2,#FF",  16'hA4FF, 1,1,0, ALU_XOR,WB_ALU,BR_NONE,6'b100010);
        expect_decode("IN R3",          16'h7E00, 1,1,0, ALU_ADD,WB_EXT,BR_NONE,6'b000100);
        expect_decode("OUT R2",         16'h8400, 1,0,0, ALU_ADD,WB_ALU,BR_NONE,6'b001000);
        expect_decode("HLT",            16'h8800, 1,0,0, ALU_ADD,WB_ALU,BR_NONE,6'b000001);
        expect_decode("Invalid LDI bit 8",16'h0900,0,0,0, ALU_ADD,WB_ALU,BR_NONE);
        expect_decode("Invalid LD bit 8", 16'h1100,0,0,0, ALU_ADD,WB_ALU,BR_NONE);
        expect_decode("Invalid ST bit 8", 16'h1900,0,0,0, ALU_ADD,WB_ALU,BR_NONE);
        expect_decode("Invalid ADDI bit 8",16'h9100,0,0,0,ALU_ADD,WB_ALU,BR_NONE);
        expect_decode("Invalid CMPI bit 8",16'h9900,0,0,0,ALU_ADD,WB_ALU,BR_NONE);
        expect_decode("Invalid MATCHI bit 8",16'hA100,0,0,0,ALU_ADD,WB_ALU,BR_NONE);
        expect_decode("Invalid OUT payload",16'h8001,0,0,0,ALU_ADD,WB_ALU,BR_NONE);
        for (int op=23; op<32; op++) begin
            expect_decode($sformatf("Reserved opcode %0d",op), 16'(op << 11),
                          0,0,0,ALU_ADD,WB_ALU,BR_NONE);
        end

        // Invalid/unused bits must not produce any writes or branch requests.
        expect_decode("Invalid NOP payload",   16'h0001, 0,0,0, ALU_ADD,WB_ALU,BR_NONE);
        expect_decode("Invalid MOVI Rs bits",  16'hB105, 0,0,0, ALU_ADD,WB_ALU,BR_NONE);
        expect_decode("Invalid MOV immediate", 16'h2081, 0,0,0, ALU_ADD,WB_ALU,BR_NONE);
        expect_decode("Invalid ADD immediate", 16'h2881, 0,0,0, ALU_ADD,WB_ALU,BR_NONE);
        expect_decode("Invalid CMP immediate", 16'h5081, 0,0,0, ALU_ADD,WB_ALU,BR_NONE);
        expect_decode("Invalid JMP Rd/Rs bits",16'h5902, 0,0,0, ALU_ADD,WB_ALU,BR_NONE);
        expect_decode("Invalid JZ Rd/Rs bits", 16'h6108, 0,0,0, ALU_ADD,WB_ALU,BR_NONE);
        expect_decode("Invalid JNZ fields",    16'h6903, 0,0,0, ALU_ADD,WB_ALU,BR_NONE);
        expect_decode("Invalid JC fields",     16'h710C, 0,0,0, ALU_ADD,WB_ALU,BR_NONE);
        expect_decode("Invalid JNC fields",    16'hA90D, 0,0,0, ALU_ADD,WB_ALU,BR_NONE);
        expect_decode("Invalid IN payload",   16'h7801, 0,0,0, ALU_ADD,WB_ALU,BR_NONE);
        expect_decode("Invalid HLT payload",  16'h8801, 0,0,0, ALU_ADD,WB_ALU,BR_NONE);

        // Exhaustively test the 4 x 4 register selections for two R-type ops.
        for (int rd=0; rd<4; rd++) begin
            for (int rs=0; rs<4; rs++) begin
                expect_decode($sformatf("ADD Rd=%0d Rs=%0d",rd,rs),
                    16'h2800 | (rd << 9) | (rs << 7),
                    1,1,1, ALU_ADD,WB_ALU,BR_NONE);
                expect_decode($sformatf("CMP Rd=%0d Rs=%0d",rd,rs),
                    16'h5000 | (rd << 9) | (rs << 7),
                    1,0,1, ALU_SUB,WB_ALU,BR_NONE);
            end
        end

        $display("ALL %0d INSTRUCTION DECODER TESTS PASSED", passed);
        $finish;
    end
endmodule
