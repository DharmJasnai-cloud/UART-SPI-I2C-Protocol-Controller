
`timescale 1ns/1ps

module spi_master_tb;

    reg clk;
    reg rst;
    reg start;
    reg [7:0] tx_data;
    reg miso;

    wire [7:0] rx_data;
    wire mosi;
    wire sclk;
    wire cs_n;
    wire busy;
    wire done;

    reg [7:0] slave_data;
    reg [7:0] tx_received;

    integer rx_bit_count;
    integer tx_bit_count;

    // DUT instantiation
    spi_master uut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .tx_data(tx_data),
        .miso(miso),
        .rx_data(rx_data),
        .mosi(mosi),
        .sclk(sclk),
        .cs_n(cs_n),
        .busy(busy),
        .done(done)
    );

    // Clock generation
    always #5 clk = ~clk;

    // Slave sends next bit on falling SCLK edge
    always @(negedge sclk) begin
        if (!cs_n && rx_bit_count < 7) begin
            miso = slave_data[6-rx_bit_count];
            rx_bit_count = rx_bit_count + 1;
        end
    end

    // Monitor transmitted MOSI bits
    always @(posedge sclk) begin
        if (!cs_n) begin
            tx_received = {tx_received[6:0], mosi};
            tx_bit_count = tx_bit_count + 1;
        end
    end

    initial begin

        $dumpfile("sim/waveforms/spi_master.vcd");
        $dumpvars(0, spi_master_tb);

        clk = 0;
        rst = 1;
        start = 0;
        tx_data = 8'hA5;
        slave_data = 8'h3C;
        miso = 0;

        rx_bit_count = 0;
        tx_bit_count = 0;
        tx_received = 0;

        // Reset
        repeat(2) @(negedge clk);
        rst = 0;

        // Prepare first MISO bit
        miso = slave_data[7];

        // Start transaction
        @(negedge clk);
        start = 1;

        @(negedge clk);
        start = 0;

        // Wait for completion
        wait(done == 1'b1);
        #1;

        // Display results
        $display("--------------------------------");
        $display("SPI MASTER TEST RESULTS");
        $display("--------------------------------");
        $display("Transmitted data : %h", tx_received);
        $display("Expected TX      : A5");
        $display("Received data    : %h", rx_data);
        $display("Expected RX      : 3C");
        $display("TX bit count     : %0d", tx_bit_count);
        $display("RX bit count     : %0d", rx_bit_count);

        // Check results
        if (tx_received == 8'hA5 &&
            rx_data == 8'h3C &&
            tx_bit_count == 8 &&
            rx_bit_count == 7 &&
            cs_n == 1'b1 &&
            busy == 1'b0) begin

            $display("SPI MASTER TEST PASSED");

        end

        else begin

            $display("SPI MASTER TEST FAILED");

        end

        $display("--------------------------------");

        $finish;

    end

    // Timeout protection
    initial begin
        #2000;
        $display("ERROR: SPI TEST TIMEOUT");
        #20;
        $finish;
        
    end

endmodule
