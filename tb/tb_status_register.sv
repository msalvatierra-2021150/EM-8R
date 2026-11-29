`timescale 1ns/1ps
module tb_status_register;
    logic clk = 1'b0;
    always #5 clk = ~clk;

    logic reset = 1'b0;
    logic flag_write = 1'b0;
    logic alu_zero = 1'b0;
    logic alu_carry = 1'b0;
    logic alu_negative = 1'b0;
    logic z_flag, c_flag, n_flag;
    integer passed = 0;

    status_register dut (
        .clk(clk), .reset(reset), .flag_write(flag_write),
        .alu_zero(alu_zero), .alu_carry(alu_carry),
        .alu_negative(alu_negative),
        .z_flag(z_flag), .c_flag(c_flag), .n_flag(n_flag)
    );

    task automatic check_flags(input string label_text,
                               input logic [2:0] expected);
        if ({z_flag, c_flag, n_flag} !== expected) begin
            $display("FAIL: %s: actual ZCN=%b, expected=%b",
                     label_text, {z_flag,c_flag,n_flag}, expected);
            $fatal(1, "Status register mismatch");
        end
        passed++;
        $display("PASS %02d: %-46s ZCN=%b", passed,
                 label_text, {z_flag,c_flag,n_flag});
    endtask

    // Apply stimulus on the falling edge; status updates on the NEXT rising edge.
    task automatic tick(input string label_text,
                        input logic rst,
                        input logic we,
                        input logic az, ac, an,
                        input logic [2:0] expected);
        @(negedge clk);
        reset = rst;
        flag_write = we;
        alu_zero = az;
        alu_carry = ac;
        alu_negative = an;
        @(posedge clk);
        #1;  // allow nonblocking assignments to update
        check_flags(label_text, expected);
    endtask

    initial begin
        // ZCN ordering: {Z, C, N}.
        tick("reset clears ZCN",                 1,0, 0,0,0, 3'b000);
        tick("write 101",                       0,1, 1,0,1, 3'b101);
        tick("hold despite changed ALU inputs",0,0, 0,1,0, 3'b101);
        tick("hold while ALU inputs are 111",  0,0, 1,1,1, 3'b101);
        tick("replace with 010",               0,1, 0,1,0, 3'b010);
        tick("hold across another clock",      0,0, 1,0,1, 3'b010);
        tick("write all ones",                 0,1, 1,1,1, 3'b111);
        tick("write all zeros",                0,1, 0,0,0, 3'b000);
        tick("write 110",                      0,1, 1,1,0, 3'b110);

        // Synchronous reset: asserting reset between edges does NOT change ZCN.
        @(negedge clk);
        reset = 1'b1;
        flag_write = 1'b1;
        alu_zero = 1'b1;
        alu_carry = 1'b1;
        alu_negative = 1'b1;
        #1;
        check_flags("reset not applied before posedge", 3'b110);
        @(posedge clk);
        #1;
        check_flags("reset applied at posedge", 3'b000);

        tick("write after reset",              0,1, 0,0,1, 3'b001);
        tick("reset overrides flag_write",     1,1, 1,1,1, 3'b000);
        tick("write 100",                      0,1, 1,0,0, 3'b100);
        tick("hold the last written flags",    0,0, 0,1,1, 3'b100);
        tick("replace with 011",               0,1, 0,1,1, 3'b011);

        $display("ALL %0d STATUS REGISTER CHECKS PASSED", passed);
        $finish;
    end
endmodule
