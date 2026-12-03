`timescale 1ns/1ps
module tb_em8r_extended;
    logic clk=0, reset=1, execute_enable=0;
    logic [7:0] io_in=8'hA5, io_out, pc;
    logic halted, z_flag,c_flag,n_flag;
    em8r_cpu #(.INIT_FILE("mem/program_extended.hex")) dut (
        .clk(clk), .reset(reset), .execute_enable(execute_enable), .io_in(io_in),
        .io_out(io_out), .halted(halted), .pc(pc), .z_flag(z_flag), .c_flag(c_flag), .n_flag(n_flag));
    always #5 clk=~clk;
    task automatic check_state(input logic [7:0] p,a,b,c,d,o, input logic [2:0] flags, input logic h);
        @(posedge clk); #1;
        if ({pc,dut.u_execute.u_datapath.u_regs.regs[0],dut.u_execute.u_datapath.u_regs.regs[1],
             dut.u_execute.u_datapath.u_regs.regs[2],dut.u_execute.u_datapath.u_regs.regs[3],io_out,z_flag,c_flag,n_flag,halted}
             !== {p,a,b,c,d,o,flags,h}) $fatal(1,"State mismatch at expected PC %h actual %h",p,pc);
    endtask
    initial begin
        check_state(0,0,0,0,0,0,0,0);
        @(negedge clk); reset=0; execute_enable=1;
        check_state(1,255,0,0,0,0,0,0);
        check_state(2,1,0,0,0,0,3'b010,0);
        check_state(3,1,0,0,0,0,3'b110,0);
        check_state(5,1,0,0,0,0,3'b110,0);
        @(negedge clk); execute_enable=0;
        check_state(5,1,0,0,0,0,3'b110,0);
        @(negedge clk); execute_enable=1;
        check_state(6,1,0,0,0,0,3'b110,0);
        check_state(7,1,1,0,0,0,3'b110,0);
        check_state(8,1,1,0,0,0,3'b110,0);
        check_state(9,0,1,0,0,0,3'b110,0);
        check_state(10,0,1,8'hA5,0,0,3'b110,0);
        check_state(11,0,1,8'hA5,0,8'hA5,3'b110,0);
        check_state(12,0,1,8'hA5,3,8'hA5,3'b110,0); // MOVI
        check_state(13,0,1,8'hA5,3,8'hA5,3'b001,0); // CMPI borrow
        check_state(15,0,1,8'hA5,3,8'hA5,3'b001,0); // JNC taken
        check_state(15,0,1,8'hA5,3,8'hA5,3'b001,1);
        check_state(15,0,1,8'hA5,3,8'hA5,3'b001,1);
        @(negedge clk); execute_enable=0;
        check_state(15,0,1,8'hA5,3,8'hA5,3'b001,1);
        @(negedge clk); execute_enable=1;
        check_state(15,0,1,8'hA5,3,8'hA5,3'b001,1);
        @(negedge clk); reset=1;
        check_state(0,0,0,0,0,0,0,0);
        $display("ALL EXTENDED CPU CHECKS PASSED"); $finish;
    end
endmodule
