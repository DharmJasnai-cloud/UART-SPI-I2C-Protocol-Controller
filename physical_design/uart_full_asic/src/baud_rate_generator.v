`timescale 1ns/1ps

module baud_rate_generator #(
    parameter integer CLK_FREQ = 50_000_000,
    parameter integer BAUD_RATE = 9600
)(
    input wire clk,
    input wire rst,
    output reg baud_tick
);

    // Number of clock cycles per UART bit
    localparam integer CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;

    // Counter width
    localparam integer COUNTER_WIDTH = $clog2(CLKS_PER_BIT);

    reg [COUNTER_WIDTH-1:0] counter;

    always @(posedge clk) begin

        if (rst) begin
            counter   <= 0;
            baud_tick <= 0;
        end

        else if (counter == COUNTER_WIDTH' (CLKS_PER_BIT - 1)) begin
            counter   <= 0;
            baud_tick <= 1;
        end

        else begin
            counter   <= counter + 1'b1;
            baud_tick <= 0;
        end

    end

endmodule
