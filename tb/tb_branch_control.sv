`timescale 1ns/1ps
module tb_branch_control;
    import em8r_isa_pkg::*;

    logic clk = 1'b0;
    always #5 clk = ~clk;

    logic reset = 1'b0;
    logic execute_enable = 1'b0;
    logic valid = 1'b0;
    logic [2:0] branch_type = BR_NONE;
    logic [7:0] branch_addr = 8'h00;
    logic z_flag = 1'b0;
    logic c_flag = 1'b0;
    logic n_flag = 1'b0;  // Included to prove N has no effect on current branches.

    logic pc_enable, pc_load;
    logic [7:0] pc_jump_addr;
    logic [7:0] pc;
    logic [7:0] expected_pc = 8'h00;
    integer passed = 0;

    branch_control dut (
        .reset(reset), .execute_enable(execute_enable), .valid(valid),
        .branch_type(branch_type), .branch_addr(branch_addr),
        .z_flag(z_flag), .c_flag(c_flag),
        .pc_enable(pc_enable), .pc_load(pc_load),
        .pc_jump_addr(pc_jump_addr)
    );

    // Verify the controller against the EXISTING PC module too.
    program_counter u_pc (
        .clk(clk), .reset(reset), .load(pc_load),
        .enable(pc_enable), .jump_addr(pc_jump_addr), .pc(pc)
    );

    task automatic step_and_check(
        input logic rst, en, is_valid,
        input logic [2:0] br,
        input logic z, c, n,
        input logic [7:0] target
    );
        logic should_branch;
        logic expected_enable;
        logic expected_load;
        @(negedge clk);
        reset = rst;
        execute_enable = en;
        valid = is_valid;
        branch_type = br;
        branch_addr = target;
        z_flag = z;
        c_flag = c;
        n_flag = n;

        case (br)
            BR_ALWAYS: should_branch = 1'b1;
            BR_Z:      should_branch = z;
            BR_NZ:     should_branch = !z;
            BR_C:      should_branch = c;
            BR_NC:     should_branch = !c;
            default:   should_branch = 1'b0;
        endcase
        expected_enable = en && !rst;
        expected_load = expected_enable && is_valid && should_branch;
        #1;
        if ({pc_enable, pc_load, pc_jump_addr} !==
            {expected_enable, expected_load, target})
            $fatal(1, "Branch controls mismatch: rst=%b en=%b valid=%b br=%b ZCN=%b%b%b target=%h; got enable=%b load=%b addr=%h",
                   rst, en, is_valid, br, z, c, n, target,
                   pc_enable, pc_load, pc_jump_addr);

        if (rst)
            expected_pc = 8'h00;
        else if (expected_load)
            expected_pc = target;
        else if (expected_enable)
            expected_pc = expected_pc + 8'd1;

        @(posedge clk);
        #1;  // Wait for NBA update in program_counter.
        if (pc !== expected_pc)
            $fatal(1, "PC mismatch: expected %h got %h; br=%b ZCN=%b%b%b",
                   expected_pc, pc, br, z, c, n);
        passed++;
    endtask

    initial begin
        // Explicit reset initializes the PC before other checks.
        step_and_check(1, 0, 1, BR_NONE, 0,0,0, 8'h00);

        // Readable directed cases: increment, hold, jumps and gating.
        step_and_check(0, 1, 1, BR_NONE,   0,0,0, 8'h88); // PC 0 -> 1
        step_and_check(0, 1, 1, BR_ALWAYS, 0,0,0, 8'h0C); // JMP -> 12
        step_and_check(0, 1, 1, BR_Z,      0,0,0, 8'h22); // not taken -> 13
        step_and_check(0, 1, 1, BR_Z,      1,0,0, 8'h20); // taken -> 32
        step_and_check(0, 1, 1, BR_NZ,     1,0,0, 8'h55); // not taken -> 33
        step_and_check(0, 1, 1, BR_C,      0,1,0, 8'h40); // taken -> 64
        step_and_check(0, 1, 1, BR_NC,     0,1,0, 8'h50); // not taken -> 65
        step_and_check(0, 1, 1, BR_NC,     0,0,1, 8'h70); // taken -> 112
        step_and_check(0, 0, 1, BR_ALWAYS, 0,0,0, 8'h99); // hold
        step_and_check(0, 1, 0, BR_ALWAYS, 0,0,0, 8'h99); // illegal -> increment
        step_and_check(1, 1, 1, BR_ALWAYS, 1,1,1, 8'h77); // reset priority

        // Exhaustively test all 8 branch codes, all Z/C/N combinations,
        // and all reset/enable/valid combinations = 8*8*8 = 512 checks.
        for (int rst = 0; rst < 2; rst++) begin
            for (int en = 0; en < 2; en++) begin
                for (int v = 0; v < 2; v++) begin
                    for (int bt = 0; bt < 8; bt++) begin
                        for (int flags = 0; flags < 8; flags++) begin
                            step_and_check(rst[0], en[0], v[0], bt[2:0],
                                flags[2], flags[1], flags[0], 8'hA5);
                        end
                    end
                end
            end
        end
        $display("ALL %0d BRANCH CONTROL + PC CHECKS PASSED", passed);
        $finish;
    end
endmodule
