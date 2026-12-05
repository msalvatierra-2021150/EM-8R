// ============================================================================
// EM-8R v0.1: Execution Datapath (decoder + register file + ALU + writeback MUX)
// ============================================================================
// - This block EXECUTES one instruction when execute_enable=1 at a rising edge.
// - Register writes are synchronous; reads, ALU, and writeback MUX are combinational.
// - ALU flags are exposed but are NOT stored here (status register is next stage).
// - Branch type/address are decoded only; there is NO PC/branch execution here.
// - Keep instruction stable before the committing rising edge.
module execution_datapath (
    input  logic        clk,
    input  logic        reset,
    input  logic        execute_enable,
    input  logic [15:0] instruction,

    // Observe datapath behavior from the testbench / next CPU integration.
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
    input logic [7:0] io_in,
    output logic [7:0] io_out,
    output logic halt_request,
	
	output logic [7:0] debug_r0,
	output logic [7:0] debug_r1,
	output logic [7:0] debug_r2,
	output logic [7:0] debug_r3
);
    import em8r_isa_pkg::*;

    logic [4:0] opcode;
    logic [7:0] immediate;
    logic       decode_reg_write;
    logic       decode_flag_write;

    logic use_immediate, mem_write, io_write, input_select, match_result;
    logic [7:0] memory_read_data;
    logic commit;
    assign commit = execute_enable && !reset && valid;
    // RAM is intentionally not reset; software must store before loading.
    data_memory u_data_memory (
        .clk          (clk),
        .write_enable (commit && mem_write),
        .address      (immediate),
        .data_in      (read_data_a),
        .data_out     (memory_read_data)
    );

    always_ff @(posedge clk) begin
        if (reset) io_out <= 8'h00;
        else if (commit && io_write) io_out <= read_data_a;
    end

    instruction_decoder u_decoder (
        .instruction   (instruction),
        .opcode        (opcode),
        .rd_addr       (rd_addr),
        .rs_addr       (rs_addr),
        .immediate     (immediate),
        .branch_addr   (branch_addr),
        .valid         (valid),
        .reg_write     (decode_reg_write),
        .flag_write    (decode_flag_write),
        .alu_op        (alu_op),
        .writeback_sel (writeback_sel),
        .branch_type   (branch_type),
        .use_immediate(use_immediate), .mem_write(mem_write), .io_write(io_write),
        .input_select(input_select), .match_result(match_result), .halt_request(halt_request)
    );

    // Only the selected instruction may modify architectural state.
    // Reset is synchronous inside register_file, and also masks write strobes.
    assign reg_write  = execute_enable && !reset && valid && decode_reg_write;
    assign flag_write = execute_enable && !reset && valid && decode_flag_write;

    register_file u_regs (
        .clk          (clk),
        .reset        (reset),
        .write_enable (reg_write),
        .read_addr_a  (rd_addr),
        .read_addr_b  (rs_addr),
        .write_addr   (rd_addr),
        .write_data   (writeback_data),
        .read_data_a  (read_data_a),
        .read_data_b  (read_data_b),
		  
		   // Register observation
		 .debug_r0     (debug_r0),
		 .debug_r1     (debug_r1),
		 .debug_r2     (debug_r2),
		 .debug_r3     (debug_r3)
    );

    // R-type ISA: operand A = old Rd; operand B = old Rs.
    alu u_alu (
        .a        (read_data_a),
        .b        (use_immediate ? immediate : read_data_b),
        .alu_op   (alu_op),
        .result   (alu_result),
        .zero     (alu_zero),
        .carry    (alu_carry),
        .negative (alu_negative)
    );

    // Choose the value that will reach the one register-file write port.
    always_comb begin
        case (writeback_sel)
            WB_ALU:  writeback_data = match_result ? {7'b0, alu_zero} : alu_result;
            WB_EXT:  writeback_data = input_select ? io_in : memory_read_data;
            WB_RS:   writeback_data = read_data_b;
            WB_IMM:  writeback_data = immediate;
            default: writeback_data = 8'h00;
        endcase
    end
endmodule
