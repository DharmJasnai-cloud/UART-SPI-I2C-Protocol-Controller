
`timescale 1ns/1ps

module uart_receiver_tb;

    parameter CLK_FREQ = 1_000_000;
    parameter BAUD_RATE = 10_000;
    parameter CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;

    reg clk;
    reg rst;
    reg rx;

    wire [7:0] data_out;
    wire data_valid;

    integer errors;
    reg valid_seen;
    integer i;

    uart_receiver #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) dut (
        .clk(clk),
        .rst(rst),
        .rx(rx),
        .data_out(data_out),
        .data_valid(data_valid)
    );

    always @(posedge clk) begin
	if (data_valid)
	valid_seen = 1'b1;
end

    // Generate 1 MHz clock (period = 1000 ns)
    initial begin
        clk = 0;
        forever #500 clk = ~clk;
    end

    // Send one UART bit
    task send_bit;
        input bit_value;
        begin
            rx = bit_value;
            repeat (CLKS_PER_BIT) @(posedge clk);
        end
    endtask

    // Send one complete UART frame
    task send_byte;
        input [7:0] value;
        begin
	    valid_seen = 0;
            send_bit(1'b0);  // Start bit

            for (i = 0; i < 8; i = i + 1)
                send_bit(value[i]);

            send_bit(1'b1);  // Stop bit

            // Wait for receiver to finish
            repeat (5) @(posedge clk);
            #1;

     
	    if (valid_seen && data_out == value) begin
		$display("PASS: Received %h", value);
	    end else begin
                 $display("FAIL: Expected %h, Got %h, valid_seen=%b",
                        value, data_out, valid_seen);
                 errors = errors + 1;
		end
        end
    endtask

    initial begin
        $dumpfile("sim/waveforms/uart_receiver.vcd");
        $dumpvars(0, uart_receiver_tb);

        clk = 0;
        rst = 1;
        rx = 1;
        errors = 0;

        repeat (5) @(posedge clk);
        rst = 0;

        repeat (5) @(posedge clk);

        send_byte(8'h00);
        send_byte(8'hFF);
        send_byte(8'h55);
        send_byte(8'hAA);
        send_byte(8'hA5);

        if (errors == 0)
            $display("ALL UART RECEIVER TESTS PASSED");
        else
            $display("UART RECEIVER TESTS FAILED: %0d errors", errors);

        $finish;
    end

endmodule
