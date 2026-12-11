
`timescale 1ns/1ps

module uart_transmitter_tb;

    reg clk;
    reg wr_en;
    reg en;
    reg rst;
    reg [7:0] data_in;

    wire busy;
    wire tx;

    integer i;
    reg [7:0] expected_data;

    // DUT: Device Under Test
    uart_transmitter dut (
        .clk(clk),
        .wr_en(wr_en),
        .en(en),
        .rst(rst),
        .data_in(data_in),
        .busy(busy),
        .tx(tx)
    );

    // 10 ns clock period
    always #5 clk = ~clk;

    // Generate one baud-enable pulse
    task baud_tick;
        begin
            @(negedge clk);
            en = 1'b1;

            @(posedge clk);
            #1;
            en = 1'b0;
        end
    endtask

    initial begin

        $dumpfile("sim/waveforms/uart_transmitter.vcd");
        $dumpvars(0, uart_transmitter_tb);

        clk = 0;
        rst = 1;
        wr_en = 0;
        en = 0;
        data_in = 8'hA5;
        expected_data = 8'hA5;

        // Apply reset
        #12;
        rst = 0;

        // Load data into transmitter
        @(negedge clk);
        wr_en = 1;

        @(posedge clk);
        #1;
        wr_en = 0;

        if (busy !== 1'b1)
            $display("FAIL: Busy signal did not become HIGH");
        else
            $display("PASS: Busy signal is HIGH");

        // Check start bit
        baud_tick();

        if (tx !== 1'b0)
            $display("FAIL: Start bit");
        else
            $display("PASS: Start bit");

        // Check 8 data bits (LSB first)
        for (i = 0; i < 8; i = i + 1) begin

            baud_tick();

            if (tx !== expected_data[i])
                $display("FAIL: Data bit %0d", i);
            else
                $display("PASS: Data bit %0d = %b",
                         i, tx);

        end

        // Check stop bit
        baud_tick();

        if (tx !== 1'b1)
            $display("FAIL: Stop bit");
        else
            $display("PASS: Stop bit");

        // Check busy after transmission
        if (busy !== 1'b0)
            $display("FAIL: Busy did not become LOW");
        else
            $display("PASS: Busy is LOW");

        $display("UART transmitter test completed");

        #20;
        $finish;

    end

endmodule
