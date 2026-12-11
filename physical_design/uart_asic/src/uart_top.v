`timescale 1ns/1ps

module uart_top #(
    parameter integer CLK_FREQ = 50_000_000,
    parameter integer BAUD_RATE = 9600
)(
    input wire clk,
    input wire rst,
    input wire wr_en,
    input wire [7:0] data_in,

    output wire busy,
    output wire tx
);

    // Internal baud tick signal
    wire baud_tick;

    // Baud rate generator
    baud_rate_generator #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) baud_gen (
        .clk(clk),
        .rst(rst),
        .baud_tick(baud_tick)
    );

    // UART transmitter
    uart_transmitter uart_tx (
        .clk(clk),
        .wr_en(wr_en),
        .en(baud_tick),
        .rst(rst),
        .data_in(data_in),
        .busy(busy),
        .tx(tx)
    );

endmodule
