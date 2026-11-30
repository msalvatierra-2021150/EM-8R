module data_memory (
    input  logic       clk,
    input  logic       write_enable,
    input  logic [7:0] address,
    input  logic [7:0] data_in,
    output logic [7:0] data_out
);

    logic [7:0] ram [0:255];

    // Synchronous write
    always_ff @(posedge clk) begin
        if (write_enable)
            ram[address] <= data_in;
    end

    // Asynchronous read
    assign data_out = ram[address];

endmodule