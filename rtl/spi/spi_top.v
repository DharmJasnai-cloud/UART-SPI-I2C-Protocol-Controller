`timescale 1ns/1ps

module spi_top (
    input  wire       clk,
    input  wire       rst,
    input  wire       start,
    input  wire [7:0] master_tx,
    input  wire [7:0] slave_tx,

    output wire [7:0] master_rx,
    output wire [7:0] slave_rx,
    output wire       mosi,
    output wire       miso,
    output wire       sclk,
    output wire       cs_n,
    output wire       busy,
    output wire       done,
    output wire       slave_data_valid
);

    spi_master master (
        .clk(clk),
        .rst(rst),
        .start(start),
        .tx_data(master_tx),
        .miso(miso),
        .rx_data(master_rx),
        .mosi(mosi),
        .sclk(sclk),
        .cs_n(cs_n),
        .busy(busy),
        .done(done)
    );

    spi_slave slave (
        .rst(rst),
        .sclk(sclk),
        .cs_n(cs_n),
        .mosi(mosi),
        .tx_data(slave_tx),
        .miso(miso),
        .rx_data(slave_rx),
        .data_valid(slave_data_valid)
    );

endmodule
