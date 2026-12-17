`timescale 1ns/1ps

module i2c_master_tb;

    reg clk = 0;
    reg rst = 1;
    reg start = 0;
    reg [6:0] slave_addr = 7'h50;
    reg rw = 0;
    reg [7:0] write_data = 8'hA5;

    wire scl;
    wire sda_drive_low;
    wire [7:0] read_data;
    wire busy, done, ack_error;

    reg slave_sda_low = 0;
    reg [7:0] slave_read_data = 8'h3C;

    wire sda_bus = (sda_drive_low || slave_sda_low) ? 1'b0 : 1'b1;

    i2c_master #(
        .CLK_FREQ(100_000),
        .I2C_FREQ(10_000)
    ) dut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .slave_addr(slave_addr),
        .rw(rw),
        .write_data(write_data),
        .sda_in(sda_bus),
        .scl(scl),
        .sda_drive_low(sda_drive_low),
        .read_data(read_data),
        .busy(busy),
        .done(done),
        .ack_error(ack_error)
    );

    always #5 clk = ~clk;

    // Behavioral slave: ACK address/write bytes and send 0x3C.
    // The slave changes SDA during SCL low, before the next rising edge.
    always @(negedge scl) begin
        if (rst || !busy) begin
            slave_sda_low = 0;
        end else begin
            case (dut.state)
                4'd5: slave_sda_low = 1'b1; // Address ACK
                4'd7: slave_sda_low = 1'b1; // Write-data ACK
                4'd8: slave_sda_low =
                    ~slave_read_data[7-dut.bit_count]; // Read data
                default: slave_sda_low = 1'b0;
            endcase
        end
    end

    initial begin
        $dumpfile("sim/waveforms/i2c_master.vcd");
        $dumpvars(0, i2c_master_tb);

        #20 rst = 0;

        // WRITE transaction
        @(negedge clk);
        rw = 0;
        write_data = 8'hA5;
        start = 1;
        @(negedge clk);
        start = 0;

        wait(done);
        #1;

        $display("WRITE: sent=%h ack_error=%b",
                 write_data, ack_error);

        if (ack_error) begin
            $display("I2C WRITE TEST FAILED");
            $finish;
        end

        // READ transaction
        @(negedge clk);
        rw = 1;
        start = 1;
        @(negedge clk);
        start = 0;

        wait(done);
        #1;

        $display("READ: received=%h expected=3c ack_error=%b",
                 read_data, ack_error);

        if (ack_error || read_data !== 8'h3C)
            $display("I2C READ TEST FAILED");
        else
            $display("I2C MASTER TEST PASSED");

        $finish;
    end

    initial begin
        #200000;
        $display("TIMEOUT: I2C test did not complete");
        $finish;
    end

endmodule
