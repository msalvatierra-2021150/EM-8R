// EM-8R CPU v0.1 - execution datapath + saved status flags.
// Reuses execution_datapath unmodified. Does not yet integrate PC/ROM/branches.
module execution_with_status (
    input  logic        clk,
    input  logic        reset,
    input  logic        execute_enable,
    input  logic [15:0] instruction,

    output logic [1:0]  rd_addr,
    output logic [1:0]  rs_addr,
    output logic [7:0]  read_data_a,
    output logic [7:0]  read_data_b,
    output logic [7:0]  alu_result,
    output logic [7:0]  writeback_data,
    output logic        alu_zero,
    output logic        alu_carry,
    output logic        alu_negative,
    output logic        valid,
    output logic        reg_write,
    output logic        flag_write,
    output logic [2:0]  alu_op,
    output logic [1:0]  writeback_sel,
    output logic [2:0]  branch_type,
    output logic [7:0]  branch_addr,

    output logic        z_flag,
    output logic        c_flag,
    output logic        n_flag,
    input logic [7:0] io_in,
    output logic [7:0] io_out,
    output logic halt_request,

		output logic [7:0] debug_r0,
		output logic [7:0] debug_r1,
		output logic [7:0] debug_r2,
		output logic [7:0] debug_r3
);
    execution_datapath u_datapath (
        .clk           (clk),
        .reset         (reset),
        .execute_enable(execute_enable),
        .instruction   (instruction),
        .rd_addr       (rd_addr),
        .rs_addr       (rs_addr),
        .read_data_a   (read_data_a),
        .read_data_b   (read_data_b),
        .alu_result    (alu_result),
        .writeback_data(writeback_data),
        .alu_zero      (alu_zero),
        .alu_carry     (alu_carry),
        .alu_negative  (alu_negative),
        .valid         (valid),
        .reg_write     (reg_write),
        .flag_write    (flag_write),
        .alu_op        (alu_op),
        .writeback_sel (writeback_sel),
        .branch_type   (branch_type),
        .branch_addr   (branch_addr),
        .io_in(io_in), 
		  .io_out(io_out), 
		  .halt_request(halt_request),

			// Register observation
			.debug_r0     (debug_r0),
			.debug_r1     (debug_r1),
			.debug_r2     (debug_r2),
			.debug_r3     (debug_r3)
    );

    // The datapath's flag_write is already gated by:
    // execute_enable && !reset && valid && decode_flag_write.
    // Both the register file and status register sample BEFORE the clock edge.
    status_register u_status (
        .clk         (clk),
        .reset       (reset),
        .flag_write  (flag_write),
        .alu_zero    (alu_zero),
        .alu_carry   (alu_carry),
        .alu_negative(alu_negative),
        .z_flag      (z_flag),
        .c_flag      (c_flag),
        .n_flag      (n_flag)
    );
endmodule
