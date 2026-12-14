
`timescale 1ns/1ps

module uart_receiver #(
    parameter integer CLK_FREQ = 50_000_000,
    parameter integer BAUD_RATE = 9600
)(
    input wire clk,
    input wire rst,
    input wire rx,

    output reg [7:0] data_out,
    output reg data_valid
);

    localparam integer CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;

    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;
    localparam STOP  = 2'b11;

    reg [1:0] state;
    reg [15:0] clk_count;
    reg [2:0] bit_index;
    reg [7:0] rx_data;

    // Synchronize asynchronous RX input
    reg rx_sync1, rx_sync2;

    always @(posedge clk) begin
        if (rst) begin
            rx_sync1 <= 1'b1;
            rx_sync2 <= 1'b1;
        end else begin
            rx_sync1 <= rx;
            rx_sync2 <= rx_sync1;
        end
    end

    always @(posedge clk) begin
        if (rst) begin
            state      <= IDLE;
            clk_count  <= 0;
            bit_index  <= 0;
            rx_data    <= 0;
            data_out   <= 0;
            data_valid <= 0;
        end else begin

            data_valid <= 0;

            case (state)

                IDLE: begin
                    clk_count <= 0;

                    if (rx_sync2 == 1'b0)
                        state <= START;
                end

                START: begin
                    if (clk_count == 16'(CLKS_PER_BIT/2 - 1)) begin
                        clk_count <= 0;

                        if (rx_sync2 == 1'b0) begin
                            state <= DATA;
                            bit_index <= 0;
                        end else begin
                            state <= IDLE;
                        end
                    end else begin
                        clk_count <= clk_count + 1'b1;
                    end
                end

                DATA: begin
                    if (clk_count == 16'(CLKS_PER_BIT - 1)) begin
                        clk_count <= 0;

                        rx_data[bit_index] <= rx_sync2;

                        if (bit_index == 7)
                            state <= STOP;
                        else
                            bit_index <= bit_index + 1'b1;

                    end else begin
                        clk_count <= clk_count + 1'b1;
                    end
                end

                STOP: begin
                    if (clk_count == 16'(CLKS_PER_BIT - 1)) begin
                        clk_count <= 0;
                        state <= IDLE;

                        if (rx_sync2 == 1'b1) begin
                            data_out <= rx_data;
                            data_valid <= 1'b1;
                        end
                    end else begin
                        clk_count <= clk_count + 1'b1;
                    end
                end

                default: begin
                    state <= IDLE;
                    clk_count <= 0;
                end

            endcase
        end
    end

endmodule
