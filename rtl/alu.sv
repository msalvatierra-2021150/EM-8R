// EM-8R CPU — ALU, version 0.1
// Purely combinational: no clock and no registers here.
// Input a and b are unsigned 8-bit bit patterns.
// Subtraction wraps to 8 bits; carry = 1 means NO borrow.
// Zero flag = 1 when the result is zero

// Purely combinational: no clock and no registers here.
// Input a and b are unsigned 8-bit bit patterns.
// Subtraction wraps to 8 bits; carry = 1 means NO borrow.
// Zero flag = 1 when the result is zero


module alu (
    input  logic [7:0] a,
    input  logic [7:0] b,
    input  logic [2:0] alu_op,
    output logic [7:0] result,
    output logic       zero,
    output logic       carry,
    output logic       negative
);

    // ALU operation codes
    localparam logic [2:0] ALU_ADD    = 3'b000;
    localparam logic [2:0] ALU_SUB    = 3'b001;
    localparam logic [2:0] ALU_AND    = 3'b010;
    localparam logic [2:0] ALU_OR     = 3'b011;
    localparam logic [2:0] ALU_XOR    = 3'b100;
    localparam logic [2:0] ALU_MATCHI = 3'b101;
   
    logic [8:0] sum9;

    // MATCHI intermediate signals
    logic [7:0] xnor_result;
    logic [3:0] match_count;

    integer i;

    always_comb begin

        // Default values
        sum9        = 9'd0;
        result      = 8'd0;
        carry       = 1'b0;
        xnor_result = 8'd0;
        match_count = 4'd0;

        case (alu_op)

            ALU_ADD: begin
                sum9   = {1'b0, a} + {1'b0, b};
                result = sum9[7:0];
                carry  = sum9[8];
            end

            ALU_SUB: begin
                result = a - b;
                carry  = (a >= b);
            end

            ALU_AND: begin
                result = a & b;
            end

            ALU_OR: begin
                result = a | b;
            end

            ALU_XOR: begin
                result = a ^ b;
            end

            ALU_MATCHI: begin

                // Step 1: Calculate XNOR
                xnor_result = ~(a ^ b);

                // Step 2: Count matching bits
                for (i = 0; i < 8; i = i + 1) begin
                    match_count =
                        match_count + {3'b000, xnor_result[i]};
                end

                // Step 3: Return similarity score
                result = {4'b0000, match_count};

                // MATCHI carry is cleared
                carry = 1'b0;

            end

            default: begin
                result = 8'd0;
            end

        endcase

        // Flags derived from final result
        zero     = (result == 8'd0);
        negative = result[7];

    end

endmodule
