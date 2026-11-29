// EM-8R v0.1 - Branch decision and Program Counter control
// Combinational logic only; uses SAVED status flags from status_register.
// An illegal instruction acts like NOP for PC flow: advance if enabled.
module branch_control (
    input  logic       reset,
    input  logic       execute_enable,
    input  logic       valid,
    input  logic [2:0] branch_type,
    input  logic [7:0] branch_addr,
    input  logic       z_flag,
    input  logic       c_flag,
    output logic       pc_enable,
    output logic       pc_load,
    output logic [7:0] pc_jump_addr
);
    import em8r_isa_pkg::*;

    logic condition_met;

    always_comb begin
        condition_met = 1'b0;
        case (branch_type)
            BR_ALWAYS: condition_met = 1'b1;
            BR_Z:      condition_met = z_flag;
            BR_NZ:     condition_met = !z_flag;
            BR_C:      condition_met = c_flag;
            BR_NC:     condition_met = !c_flag;
            default:   condition_met = 1'b0;
        endcase
    end

    // PC reset is handled by program_counter and has priority over load.
    assign pc_enable    = execute_enable && !reset;
    assign pc_load      = pc_enable && valid && condition_met;
    assign pc_jump_addr = branch_addr;
endmodule
