// EM-8R CPU v0.1 - 3-bit architectural status register (Z, C, N).
// Synchronous, active-high reset; samples PRE-edge combinational ALU flags.
// These are architectural flags: they remain unchanged when flag_write=0.
module status_register (
    input  logic clk,
    input  logic reset,
    input  logic flag_write,
    input  logic alu_zero,
    input  logic alu_carry,
    input  logic alu_negative,
    output logic z_flag,
    output logic c_flag,
    output logic n_flag
);
    always_ff @(posedge clk) begin
        if (reset) begin
            z_flag <= 1'b0;
            c_flag <= 1'b0;
            n_flag <= 1'b0;
        end
        else if (flag_write) begin
            z_flag <= alu_zero;
            c_flag <= alu_carry;
            n_flag <= alu_negative;
        end
        // Otherwise hold Z, C, N (no else assignment required).
    end
endmodule
