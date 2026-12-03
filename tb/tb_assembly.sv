`timescale 1ns/1ps
module tb_assembly;
    logic clk = 0, reset = 1, execute_enable = 0;
    logic [7:0] pc, io_out;
    logic [7:0] io_in = 8'h00;
    logic [15:0] instruction;
    logic valid, halted, z_flag, c_flag, n_flag;
    logic [7:0] old_pc;
    logic [15:0] old_instruction;
    logic [7:0] expected_out;
    integer cycles;
    bit check_output;

    em8r_cpu #(.INIT_FILE("mem/program_user.hex")) dut (
        .clk(clk), .reset(reset), .execute_enable(execute_enable),
        .pc(pc), .instruction(instruction), .valid(valid),
        .z_flag(z_flag), .c_flag(c_flag), .n_flag(n_flag),
        .io_in(io_in), .io_out(io_out), .halted(halted)
    );
    always #5 clk = ~clk;

    initial begin
        check_output = $value$plusargs("EXPECT_OUT=%h", expected_out);
        if ($value$plusargs("INPUT=%h", io_in))
            $display("External input = %02h", io_in);
        repeat (2) @(posedge clk);
        @(negedge clk); reset = 0; execute_enable = 1;
        for (cycles = 0; cycles < 1000; cycles++) begin
            // Capture the instruction BEFORE its committing clock edge.
            old_pc = pc;
            old_instruction = instruction;
            if (valid !== 1'b1)
                $fatal(1,"Invalid instruction: PC=%02h WORD=%04h",pc,instruction);
            @(posedge clk); #1;
            $display("PC=%02h WORD=%04h NEXT=%02h R0=%02h R1=%02h R2=%02h R3=%02h ZCN=%b%b%b OUT=%02h HALTED=%b",
                old_pc, old_instruction, pc,
                dut.u_execute.u_datapath.u_regs.regs[0],
                dut.u_execute.u_datapath.u_regs.regs[1],
                dut.u_execute.u_datapath.u_regs.regs[2],
                dut.u_execute.u_datapath.u_regs.regs[3],
                z_flag,c_flag,n_flag,io_out,halted);
            if (halted === 1'b1) begin
                if (check_output && io_out !== expected_out)
                    $fatal(1,"Output mismatch: got %02h expected %02h",io_out,expected_out);
                if (check_output) $display("PASS: OUT=%02h",io_out);
                else $display("HALTED: OUT=%02h (no expected output specified)",io_out);
                $finish;
            end
            @(negedge clk);
        end
        $fatal(1,"Timeout: CPU did not halt within 1000 instructions");
    end
endmodule
