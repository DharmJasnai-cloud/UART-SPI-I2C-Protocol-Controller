`timescale 1ns/1ps

module spi_master_slave_tb;

    reg clk = 0;
    reg rst = 0;
    reg start = 0;
    reg [7:0] master_tx = 8'hA5;
    reg [7:0] slave_tx = 8'h3C;

    wire [7:0] master_rx;
    wire [7:0] slave_rx;
    wire mosi, miso, sclk, cs_n;
    wire busy, done, data_valid;

    reg slave_valid_seen = 0;

    always #5 clk = ~clk;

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
        .data_valid(data_valid)
    );

    always @(posedge data_valid)
        slave_valid_seen = 1;

    initial begin
        $dumpfile("sim/waveforms/spi_master_slave.vcd");
        $dumpvars(0, spi_master_slave_tb);
        #1 rst = 1;

        repeat (3) @(posedge clk);
        @(negedge clk);
        rst = 0;

        repeat (2) @(negedge clk);
        start = 1;
        @(negedge clk);
        start = 0;

        wait(done);
        #1;

        $display("\n========== SPI MASTER-SLAVE RESULTS ==========");
        $display("Master transmitted : %02h", master_tx);
        $display("Slave received     : %02h", slave_rx);
        $display("Slave transmitted  : %02h", slave_tx);
        $display("Master received    : %02h", master_rx);
        $display("Slave data_valid   : %b", slave_valid_seen);

        if (slave_rx === master_tx &&
            master_rx === slave_tx &&
            slave_valid_seen) begin
            $display("\nSPI MASTER-SLAVE TEST PASSED");
        end else begin
            $display("\nSPI MASTER-SLAVE TEST FAILED");
            $fatal(1);
        end

        #20;
        $finish;
    end

    initial begin
        #2000;
        $display("ERROR: SPI transfer timeout");
        $fatal(1);
    end

endmodule
