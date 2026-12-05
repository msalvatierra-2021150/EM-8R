
module lcd_register_display (
    input  logic       clk,       // 50 MHz clock
    input  logic       rst,       // Active-high reset

    // EM-8R register values
    input  logic [7:0] r0_value,
    input  logic [7:0] r1_value,
    input  logic [7:0] r2_value,
    input  logic [7:0] r3_value,

    // EM-8R additional outputs
    input  logic [7:0] io_out,
    input  logic [7:0] pc_value,

    // Physical LCD outputs
    output logic [7:0] LCD_DATA,
    output logic       LCD_EN,
    output logic       LCD_RS,
    output logic       LCD_RW,
    output logic       LCD_ON
);

    // Timing constants for a 50 MHz clock
    localparam POWER_DELAY = 5_000_000; // 100 ms
    localparam STEP_DELAY  = 50_000;    // 1 ms
    localparam CMD_DELAY   = 250_000;   // 5 ms

    // LCD always powered and in write mode
    assign LCD_ON = 1'b1;
    assign LCD_RW = 1'b0;

    // Convert a 4-bit value into one ASCII hex digit
    function automatic logic [7:0] hex_digit(
        input logic [3:0] value
    );
        begin
            if (value < 4'd10)
                hex_digit = 8'h30 + {4'b0000, value};
            else
                hex_digit = 8'h41 +
                            ({4'b0000, value} - 8'd10);
        end
    endfunction

    // Convert an 8-bit value into two ASCII hex digits
    function automatic logic [15:0] to_hex(
        input logic [7:0] value
    );
        begin
            to_hex = {
                hex_digit(value[7:4]),
                hex_digit(value[3:0])
            };
        end
    endfunction

    // Each LCD line contains 16 ASCII characters
    logic [127:0] line1;
    logic [127:0] line2;

    // State machine
    typedef enum logic [2:0] {
        POWER_WAIT,
        LOAD_BYTE,
        ENABLE_HIGH,
        ENABLE_LOW,
        WAIT_COMMAND
    } state_t;

    state_t state;

    logic [22:0] timer;
    logic [5:0]  index;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            state    <= POWER_WAIT;
            timer    <= 0;
            index    <= 0;

            LCD_DATA <= 8'h00;
            LCD_EN   <= 1'b0;
            LCD_RS   <= 1'b0;

            line1 <= "R0:00 R1:00 PC00";
            line2 <= "R2:00 R3:00 IO00";

        end else begin

            case (state)

                // Wait for LCD power stabilization
                POWER_WAIT: begin
                    if (timer == POWER_DELAY - 1) begin
                        timer <= 0;
                        state <= LOAD_BYTE;
                    end else
                        timer <= timer + 1'b1;
                end

                // Select command or character
                LOAD_BYTE: begin
                    LCD_EN <= 1'b0;
                    LCD_RS <= 1'b0;

                    case (index)

                        // LCD initialization
                        0: LCD_DATA <= 8'h30;
                        1: LCD_DATA <= 8'h30;
                        2: LCD_DATA <= 8'h30;

                        3: LCD_DATA <= 8'h38;
                        4: LCD_DATA <= 8'h08;
                        5: LCD_DATA <= 8'h01;
                        6: LCD_DATA <= 8'h06;
                        7: LCD_DATA <= 8'h0C;

                        // First row
                        8: begin
                            LCD_DATA <= 8'h80;

                            // Capture R0, R1 and PC
                            line1 <= {
                                "R0:",
                                to_hex(r0_value),
                                " R1:",
                                to_hex(r1_value),
                                " PC",
                                to_hex(pc_value)
                            };

                            // Capture R2, R3 and IO
                            line2 <= {
                                "R2:",
                                to_hex(r2_value),
                                " R3:",
                                to_hex(r3_value),
                                " IO",
                                to_hex(io_out)
                            };
                        end

                        // Second row
                        25: LCD_DATA <= 8'hC0;

                        default: begin
                            LCD_RS <= 1'b1;

                            if (index >= 9 &&
                                index <= 24)
                                LCD_DATA <= line1[
                                    127 - (index-9)*8 -: 8
                                ];

                            else if (index >= 26 &&
                                     index <= 41)
                                LCD_DATA <= line2[
                                    127 - (index-26)*8 -: 8
                                ];

                            else
                                LCD_DATA <= 8'h20;
                        end

                    endcase

                    timer <= 0;
                    state <= ENABLE_HIGH;
                end

                // Allow data to stabilize, then raise EN
                ENABLE_HIGH: begin
                    if (timer == STEP_DELAY - 1) begin
                        LCD_EN <= 1'b1;
                        timer  <= 0;
                        state  <= ENABLE_LOW;
                    end else
                        timer <= timer + 1'b1;
                end

                // Falling edge transfers data to LCD
                ENABLE_LOW: begin
                    if (timer == STEP_DELAY - 1) begin
                        LCD_EN <= 1'b0;
                        timer  <= 0;
                        state  <= WAIT_COMMAND;
                    end else
                        timer <= timer + 1'b1;
                end

                // Wait for LCD instruction execution
                WAIT_COMMAND: begin
                    if (timer == CMD_DELAY - 1) begin
                        timer <= 0;

                        // Refresh both rows continuously
                        if (index == 41)
                            index <= 8;
                        else
                            index <= index + 1'b1;

                        state <= LOAD_BYTE;

                    end else
                        timer <= timer + 1'b1;
                end

                default: begin
                    state  <= POWER_WAIT;
                    timer  <= 0;
                    index  <= 0;
                    LCD_EN <= 1'b0;
                end

            endcase
        end
    end

endmodule
