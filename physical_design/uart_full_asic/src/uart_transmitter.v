
`timescale 1ns/1ps

module uart_transmitter (
    input wire clk,
    input wire wr_en,
    input wire en,
    input wire rst,
    input wire [7:0] data_in,

    output wire busy,
    output reg tx
);

    // FSM state definitions
    localparam idle_state  = 2'b00;
    localparam start_state = 2'b01;
    localparam data_state  = 2'b10;
    localparam stop_state  = 2'b11;

    // Internal registers
    reg [7:0] data;
    reg [2:0] index;
    reg [1:0] state;

    // FSM operation
    always @(posedge clk) begin

        // Synchronous active-high reset
        if (rst) begin
            state <= idle_state;
            tx    <= 1'b1;
            index <= 3'b000;
            data  <= 8'b0;
        end

        else begin

            case (state)

                // IDLE STATE
                idle_state: begin
                    tx <= 1'b1;

                    if (wr_en) begin
                        data  <= data_in;
                        index <= 3'b000;
                        state <= start_state;
                    end
                end

                // START BIT
                start_state: begin
                    if (en) begin
                        tx    <= 1'b0;
                        state <= data_state;
                    end
                end

                // DATA BITS (LSB first)
                data_state: begin
                    if (en) begin
                        tx <= data[index];

                        if (index == 3'd7) begin
                            state <= stop_state;
                        end
                        else begin
                            index <= index + 1'b1;
                        end
                    end
                end

                // STOP BIT
                stop_state: begin
                    if (en) begin
                        tx    <= 1'b1;
                        state <= idle_state;
                    end
                end

                // DEFAULT STATE
                default: begin
                    state <= idle_state;
                    tx    <= 1'b1;
                end

            endcase
        end
    end

    // Busy signal
    assign busy = (state != idle_state);

endmodule
