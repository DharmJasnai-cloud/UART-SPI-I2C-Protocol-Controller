`timescale 1ns/1ps

module i2c_top #(
    parameter CLK_FREQ = 50_000_000,
    parameter I2C_FREQ = 100_000
)(
    input  wire       clk,
    input  wire       rst,
    input  wire       start,
    input  wire [6:0] slave_addr,
    input  wire       rw,
    input  wire [7:0] write_data,
    input  wire       sda_in,

    output wire       scl,
    output wire       sda_drive_low,
    output wire [7:0] read_data,
    output wire       busy,
    output wire       done,
    output wire       ack_error
);

    i2c_master #(
        .CLK_FREQ(CLK_FREQ),
        .I2C_FREQ(I2C_FREQ)
    ) master_inst (
        .clk(clk),
        .rst(rst),
        .start(start),
        .slave_addr(slave_addr),
        .rw(rw),
        .write_data(write_data),
        .sda_in(sda_in),
        .scl(scl),
        .sda_drive_low(sda_drive_low),
        .read_data(read_data),
        .busy(busy),
        .done(done),
        .ack_error(ack_error)
    );

endmodule
