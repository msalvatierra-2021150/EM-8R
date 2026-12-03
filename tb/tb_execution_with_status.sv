`timescale 1ns/1ps
module tb_execution_with_status;
    import em8r_isa_pkg::*;
    logic clk = 1'b0;
    always #5 clk = ~clk;

    logic reset = 1'b0;
    logic execute_enable = 1'b0;
    logic [15:0] instruction = 16'h0000;
    logic [1:0] rd_addr, rs_addr;
    logic [7:0] read_data_a, read_data_b, alu_result, writeback_data;
    logic alu_zero, alu_carry, alu_negative;
    logic valid, reg_write, flag_write;
    logic [2:0] alu_op, branch_type;
    logic [1:0] writeback_sel;
    logic [7:0] branch_addr;
    logic z_flag, c_flag, n_flag;
    integer passed = 0;

    execution_with_status dut (
        .clk(clk), .reset(reset), .execute_enable(execute_enable),
        .instruction(instruction),
        .rd_addr(rd_addr), .rs_addr(rs_addr),
        .read_data_a(read_data_a), .read_data_b(read_data_b),
        .alu_result(alu_result), .writeback_data(writeback_data),
        .alu_zero(alu_zero), .alu_carry(alu_carry),
        .alu_negative(alu_negative), .valid(valid),
        .reg_write(reg_write), .flag_write(flag_write),
        .alu_op(alu_op), .writeback_sel(writeback_sel),
        .branch_type(branch_type), .branch_addr(branch_addr), .io_in(8'h00), .io_out(), .halt_request(),
        .z_flag(z_flag), .c_flag(c_flag), .n_flag(n_flag)
    );

    // Align stimulus away from the active clock edge to avoid races.
    // Check combinational decoder controls BEFORE committing the instruction.
    task automatic drive(input logic rst,
                         input logic [15:0] word,
                         input logic en,
                         input logic expected_valid,
                         input logic expected_reg_write,
                         input logic expected_flag_write,
                         input logic [2:0] expected_branch);
        @(negedge clk);
        reset = rst;
        instruction = word;
        execute_enable = en;
        #1;
        if ({valid,reg_write,flag_write,branch_type} !==
            {expected_valid,expected_reg_write,expected_flag_write,expected_branch}) begin
            $display("FAIL: controls for %04h: V,RW,FW,BR=%b%b%b,%b",
                word, valid,reg_write,flag_write,branch_type);
            $fatal(1,"Unexpected decoder controls");
        end
    endtask

    task automatic check_pre_alu(input string label_text,
                                 input logic [7:0] expected_result,
                                 input logic [2:0] expected_alu_flags);
        if ({alu_result,alu_zero,alu_carry,alu_negative} !==
            {expected_result,expected_alu_flags}) begin
            $display("FAIL: pre-edge %s: result=%h ZCN=%b, expected=%h %b",
                label_text, alu_result, {alu_zero,alu_carry,alu_negative},
                expected_result,expected_alu_flags);
            $fatal(1,"Pre-edge ALU mismatch");
        end
    endtask

    // Pass expected register contents as {R3,R2,R1,R0}; flag order {Z,C,N}.
    task automatic commit_check(input string label_text,
                                input logic [31:0] expected_regs,
                                input logic [2:0] expected_zcn);
        @(posedge clk);
        #1;
        if ({dut.u_datapath.u_regs.regs[3],
             dut.u_datapath.u_regs.regs[2],
             dut.u_datapath.u_regs.regs[1],
             dut.u_datapath.u_regs.regs[0]} !== expected_regs ||
            {z_flag,c_flag,n_flag} !== expected_zcn) begin
            $display("FAIL: %s",label_text);
            $display("  R3:R2:R1:R0 actual %h %h %h %h; expected %h",
                dut.u_datapath.u_regs.regs[3],
                dut.u_datapath.u_regs.regs[2],
                dut.u_datapath.u_regs.regs[1],
                dut.u_datapath.u_regs.regs[0], expected_regs);
            $display("  saved ZCN actual %b expected %b",
                {z_flag,c_flag,n_flag}, expected_zcn);
            $fatal(1,"Architectural state mismatch");
        end
        passed++;
        $display("PASS %02d: %-37s regs=%h saved_ZCN=%b",
                 passed,label_text, expected_regs, expected_zcn);
        // Prevent accidental repeated commits if the testbench later waits.
        execute_enable = 1'b0;
    endtask

    task automatic issue(input string label_text,
                         input logic rst,
                         input logic [15:0] word,
                         input logic en,
                         input logic expected_valid,
                         input logic expected_reg_write,
                         input logic expected_flag_write,
                         input logic [2:0] expected_branch,
                         input logic [31:0] expected_regs,
                         input logic [2:0] expected_zcn);
        drive(rst,word,en,expected_valid,expected_reg_write,
              expected_flag_write,expected_branch);
        commit_check(label_text,expected_regs,expected_zcn);
    endtask

    initial begin
        // Every instruction is held stable before its commit rising edge.
        // Hex register vector is R3:R2:R1:R0, each byte in that order.
        issue("reset",                  1,16'h0000,0, 1,0,0,BR_NONE, 32'h00000000,3'b000);
        issue("MOVI R0,#05",            0,16'hB005,1, 1,1,0,BR_NONE, 32'h00000005,3'b000);
        issue("MOVI R1,#05",            0,16'hB205,1, 1,1,0,BR_NONE, 32'h00000505,3'b000);

        drive(0,16'h5080,1, 1,0,1,BR_NONE);  // CMP R0,R1
        check_pre_alu("CMP 05-05",8'h00,3'b110);
        commit_check("CMP equal: write FLAGS only",32'h00000505,3'b110);

        issue("MOVI R2,#A0 keeps flags", 0,16'hB4A0,1, 1,1,0,BR_NONE, 32'h00A00505,3'b110);
        issue("JZ is decoded, no PC yet",0,16'h6008,1, 1,0,0,BR_Z,    32'h00A00505,3'b110);

        drive(0,16'h3080,1, 1,1,1,BR_NONE); // SUB R0,R1
        check_pre_alu("SUB 05-05",8'h00,3'b110);
        commit_check("SUB stores R0=00",32'h00A00500,3'b110);

        issue("MOVI R1,#01",            0,16'hB201,1, 1,1,0,BR_NONE, 32'h00A00100,3'b110);
        drive(0,16'h2880,1, 1,1,1,BR_NONE); // ADD R0,R1
        check_pre_alu("ADD 00+01",8'h01,3'b000);
        commit_check("ADD R0=01; flags update",32'h00A00101,3'b000);

        issue("MOVI R3,#FF",            0,16'hB6FF,1, 1,1,0,BR_NONE, 32'hFFA00101,3'b000);
        drive(0,16'h2E80,1, 1,1,1,BR_NONE); // ADD R3,R1 (FF + 01)
        check_pre_alu("ADD FF+01 before writeback",8'h00,3'b110);
        commit_check("ADD wraps; Z=1,C=1 saved",32'h00A00101,3'b110);

        issue("MOVI R0,#03 preserves flags",0,16'hB003,1,1,1,0,BR_NONE,32'h00A00103,3'b110);
        issue("MOVI R1,#05 preserves flags",0,16'hB205,1,1,1,0,BR_NONE,32'h00A00503,3'b110);
        drive(0,16'h5080,1, 1,0,1,BR_NONE); // CMP R0,R1 (03 - 05 = FE)
        check_pre_alu("CMP 03-05",8'hFE,3'b001);
        commit_check("CMP less-than: Z0 C0 N1",32'h00A00503,3'b001);

        issue("JNC sees stored borrow status",0,16'hA808,1,1,0,0,BR_NC,32'h00A00503,3'b001);
        issue("execute_enable=0 holds state",0,16'h2880,0,1,0,0,BR_NONE,32'h00A00503,3'b001);
        issue("illegal ADD encoding holds",0,16'h2881,1,0,0,0,BR_NONE,32'h00A00503,3'b001);
        issue("reset overrides active ADD",1,16'h2880,1,1,0,0,BR_NONE,32'h00000000,3'b000);
        issue("write after reset",0,16'hB442,1,1,1,0,BR_NONE,32'h00420000,3'b000);

        $display("ALL %0d EXECUTION+STATUS CHECKS PASSED",passed);
        $finish;
    end
endmodule
