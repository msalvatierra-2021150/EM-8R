// EM-8R single-cycle CPU integration
module em8r_cpu #(parameter INIT_FILE = "mem/program_isa.hex") (
    input logic clk, reset, execute_enable,
    output logic [7:0] pc,
    output logic [15:0] instruction,
    output logic [1:0] rd_addr,
    output logic [1:0] rs_addr,
    output logic [7:0] read_data_a,
    output logic [7:0] read_data_b,
    output logic [7:0] alu_result,
    output logic [7:0] writeback_data,
    output logic  alu_zero,
    output logic  alu_carry,
    output logic  alu_negative,
    output logic  valid,
    output logic  reg_write,
    output logic  flag_write,
    output logic [2:0] alu_op,
    output logic [1:0] writeback_sel,
    output logic [2:0] branch_type,
    output logic [7:0] branch_addr,
    output logic  z_flag,
    output logic  c_flag,
    output logic  n_flag,
    output logic  pc_enable,
    output logic  pc_load,
    output logic [7:0] pc_jump_addr,
    input logic [7:0] io_in,
    output logic [7:0] io_out,
    output logic halted,

	output logic [7:0] debug_r0,
	output logic [7:0] debug_r1,
	output logic [7:0] debug_r2,
	output logic [7:0] debug_r3
);
    logic halt_request, running;
    assign running = execute_enable && !halted;
    always_ff @(posedge clk) begin
        if (reset) halted <= 1'b0;
        else if (running && valid && halt_request) halted <= 1'b1;
    end
    instruction_fetch #(.INIT_FILE(INIT_FILE)) u_fetch (
        .clk(clk),
        .reset(reset),
        .load(pc_load),
        .enable(pc_enable),
        .jump_addr(pc_jump_addr),
        .pc(pc),
        .instruction(instruction)
    );
    execution_with_status  u_execute (
        .clk(clk),
        .reset(reset),
        .execute_enable(running),
        .instruction(instruction),
        .rd_addr(rd_addr),
        .rs_addr(rs_addr),
        .read_data_a(read_data_a),
        .read_data_b(read_data_b),
        .alu_result(alu_result),
        .writeback_data(writeback_data),
        .alu_zero(alu_zero),
        .alu_carry(alu_carry),
        .alu_negative(alu_negative),
        .valid(valid),
        .reg_write(reg_write),
        .flag_write(flag_write),
        .alu_op(alu_op),
        .writeback_sel(writeback_sel),
        .branch_type(branch_type),
        .branch_addr(branch_addr),
        .z_flag(z_flag),
        .c_flag(c_flag),
        .n_flag(n_flag),
        .io_in(io_in), 
		  .io_out(io_out), 
		  .halt_request(halt_request),
		  
		  // Register observation
			.debug_r0     (debug_r0),
			.debug_r1     (debug_r1),
			.debug_r2     (debug_r2),
			.debug_r3     (debug_r3)
    );
    branch_control  u_branch (
        .reset(reset),
        .execute_enable(running && !halt_request),
        .valid(valid),
        .branch_type(branch_type),
        .branch_addr(branch_addr),
        .z_flag(z_flag),
        .c_flag(c_flag),
        .pc_enable(pc_enable),
        .pc_load(pc_load),
        .pc_jump_addr(pc_jump_addr)
    );
endmodule
