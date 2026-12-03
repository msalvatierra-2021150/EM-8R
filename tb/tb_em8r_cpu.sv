`timescale 1ns/1ps
module tb_em8r_cpu;
    logic clk=0, reset=1, execute_enable=0;
    logic [7:0] pc;
    logic [15:0] instruction;
    logic z_flag,c_flag,n_flag,pc_load,pc_enable,valid,reg_write,flag_write;
    logic [7:0] pc_jump_addr;
    em8r_cpu dut (.clk(clk), .reset(reset), .execute_enable(execute_enable),
        .pc(pc), .instruction(instruction), .z_flag(z_flag), .c_flag(c_flag), .n_flag(n_flag),
        .pc_load(pc_load), .pc_enable(pc_enable), .pc_jump_addr(pc_jump_addr),
        .valid(valid), .reg_write(reg_write), .flag_write(flag_write),
        .io_in(8'h00), .io_out(), .halted());
    always #5 clk=~clk;
    integer checks=0;
    task automatic step_check(input logic [7:0] exp_pc,r0,r1,r2,r3,
                              input logic z,c,n);
        @(posedge clk); #1;
        if ({pc,dut.u_execute.u_datapath.u_regs.regs[0],
             dut.u_execute.u_datapath.u_regs.regs[1],
             dut.u_execute.u_datapath.u_regs.regs[2],
             dut.u_execute.u_datapath.u_regs.regs[3],z_flag,c_flag,n_flag}
             !== {exp_pc,r0,r1,r2,r3,z,c,n})
            $fatal(1,"State mismatch: expected PC=%h R=%h %h %h %h ZCN=%b%b%b; actual PC=%h R=%h %h %h %h ZCN=%b%b%b",
                exp_pc,r0,r1,r2,r3,z,c,n,pc,dut.u_execute.u_datapath.u_regs.regs[0],
                dut.u_execute.u_datapath.u_regs.regs[1],dut.u_execute.u_datapath.u_regs.regs[2],
                dut.u_execute.u_datapath.u_regs.regs[3],z_flag,c_flag,n_flag);
        checks++;
    endtask
    initial begin
        step_check(0,0,0,0,0,0,0,0);
        @(negedge clk); reset=0;
        step_check(0,0,0,0,0,0,0,0); // disabled before MOVI
        @(negedge clk); execute_enable=1;
        step_check(1,5,0,0,0,0,0,0);
        step_check(2,5,5,0,0,0,0,0);
        step_check(3,5,5,0,0,1,1,0);
        @(negedge clk); execute_enable=0;
        step_check(3,5,5,0,0,1,1,0); // pause on taken branch
        @(negedge clk); execute_enable=1;
        step_check(5,5,5,0,0,1,1,0);
        step_check(6,5,5,0,0,1,1,0);
        step_check(7,5,5,1,0,1,1,0);
        step_check(8,5,5,1,3,1,1,0);
        step_check(9,5,5,1,2,0,1,0);
        step_check(8,5,5,1,2,0,1,0);
        step_check(9,5,5,1,1,0,1,0);
        step_check(8,5,5,1,1,0,1,0);
        step_check(9,5,5,1,0,1,1,0);
        step_check(10,5,5,1,0,1,1,0);
        step_check(11,5,5,1,0,1,1,0);
        step_check(13,5,5,1,0,1,1,0);
        step_check(14,5,5,1,0,1,1,0);
        step_check(14,5,5,1,0,1,1,0);
        @(negedge clk); reset=1;
        step_check(0,0,0,0,0,0,0,0);
        $display("ALL %0d CPU STATE CHECKS PASSED",checks);
        $finish;
    end
endmodule