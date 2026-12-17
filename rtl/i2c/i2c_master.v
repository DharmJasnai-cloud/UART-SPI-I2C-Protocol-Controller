`timescale 1ns/1ps
module i2c_master #(
    parameter CLK_FREQ = 50_000_000,
    parameter I2C_FREQ = 100_000
)(
    input  wire       clk,
    input  wire       rst,
    input  wire       start,
    input  wire [6:0] slave_addr,
    input  wire       rw,          // 0 = Write, 1 = Read
    input  wire [7:0] write_data,
    input  wire       sda_in,

    output reg        scl,
    output reg        sda_drive_low,
    output reg  [7:0] read_data,
    output reg        busy,
    output reg        done,
    output reg        ack_error
);

    localparam [15:0] HALF_PERIOD_COUNT = 16'(CLK_FREQ / (2 * I2C_FREQ));

    localparam IDLE       = 4'd0,
               START_A    = 4'd1,
               START_B    = 4'd2,
               START_C    = 4'd3,
               ADDRESS    = 4'd4,
               ADDR_ACK   = 4'd5,
               WRITE_BYTE = 4'd6,
               WRITE_ACK  = 4'd7,
               READ_BYTE  = 4'd8,
               READ_NACK  = 4'd9,
               STOP_A     = 4'd10,
               STOP_B     = 4'd11,
               STOP_C     = 4'd12,
               DONE_STATE = 4'd13;

    reg [3:0] state;
    reg [15:0] divider;
    reg [7:0] shift_reg;
    reg [3:0] bit_count;
    reg phase;
    reg [7:0] tx_data;
    reg rw_reg;

    wire half_tick = (divider == HALF_PERIOD_COUNT - 16'd1);

    always @(posedge clk) begin
        if (rst) begin
            divider <= 0;
        end else if (busy) begin
            if (half_tick)
                divider <= 0;
            else
                divider <= divider + 1'b1;
        end else begin
            divider <= 0;
        end
    end

    always @(posedge clk) begin
        if (rst) begin
            state          <= IDLE;
            scl            <= 1'b1;
            sda_drive_low  <= 1'b0;
            read_data      <= 8'h00;
            shift_reg      <= 8'h00;
            bit_count      <= 0;
            phase          <= 0;
            tx_data        <= 0;
            rw_reg         <= 0;
            busy           <= 0;
            done           <= 0;
            ack_error      <= 0;
        end else begin
            done <= 1'b0;

            if (state == IDLE) begin
                scl <= 1'b1;
                sda_drive_low <= 1'b0;
                busy <= 1'b0;

                if (start) begin
                    busy <= 1'b1;
                    ack_error <= 1'b0;
                    tx_data <= write_data;
                    rw_reg <= rw;
                    shift_reg <= {slave_addr, rw};
                    bit_count <= 0;
                    phase <= 0;
                    state <= START_A;
                end
            end else if (half_tick) begin
                case (state)

                    START_A: begin
                        scl <= 1'b1;
                        sda_drive_low <= 1'b0;
                        state <= START_B;
                    end

                    START_B: begin
                        scl <= 1'b1;
                        sda_drive_low <= 1'b1;
                        state <= START_C;
                    end

                    START_C: begin
                        scl <= 1'b0;
                        sda_drive_low <= 1'b1;
                        phase <= 0;
                        state <= ADDRESS;
                    end

                    ADDRESS: begin
                        if (!phase) begin
                            scl <= 1'b0;
                            sda_drive_low <= ~shift_reg[7];
                            phase <= 1'b1;
                        end else begin
                            scl <= 1'b1;
                            shift_reg <= {shift_reg[6:0], 1'b0};
                            phase <= 0;

                            if (bit_count == 7) begin
                                bit_count <= 0;
                                state <= ADDR_ACK;
                            end else begin
                                bit_count <= bit_count + 1'b1;
                            end
                        end
                    end

                    ADDR_ACK: begin
                        if (!phase) begin
                            scl <= 1'b0;
                            sda_drive_low <= 1'b0;
                            phase <= 1'b1;
                        end else begin
                            scl <= 1'b1;
                            phase <= 0;
                            if (sda_in) begin
                                ack_error <= 1'b1;
                                state <= STOP_A;
                            end else if (rw_reg) begin
                                bit_count <= 0;
                                read_data <= 0;
                                state <= READ_BYTE;
                            end else begin
                                shift_reg <= tx_data;
                                bit_count <= 0;
                                state <= WRITE_BYTE;
                            end
                        end
                    end

                    WRITE_BYTE: begin
                        if (!phase) begin
                            scl <= 1'b0;
                            sda_drive_low <= ~shift_reg[7];
                            phase <= 1'b1;
                        end else begin
                            scl <= 1'b1;
                            shift_reg <= {shift_reg[6:0], 1'b0};
                            phase <= 0;

                            if (bit_count == 7) begin
                                bit_count <= 0;
                                state <= WRITE_ACK;
                            end else begin
                                bit_count <= bit_count + 1'b1;
                            end
                        end
                    end

                    WRITE_ACK: begin
                        if (!phase) begin
                            scl <= 1'b0;
                            sda_drive_low <= 1'b0;
                            phase <= 1'b1;
                        end else begin
                            scl <= 1'b1;
                            phase <= 0;
                            if (sda_in)
                                ack_error <= 1'b1;
                            state <= STOP_A;
                        end
                    end

                    READ_BYTE: begin
                        if (!phase) begin
                            scl <= 1'b0;
                            sda_drive_low <= 1'b0;
                            phase <= 1'b1;
                        end else begin
                            scl <= 1'b1;
                            read_data <= {read_data[6:0], sda_in};
                            phase <= 0;

                            if (bit_count == 7) begin
                                bit_count <= 0;
                                state <= READ_NACK;
                            end else begin
                                bit_count <= bit_count + 1'b1;
                            end
                        end
                    end

                    READ_NACK: begin
                        if (!phase) begin
                            scl <= 1'b0;
                            sda_drive_low <= 1'b0;
                            phase <= 1'b1;
                        end else begin
                            scl <= 1'b1;
                            phase <= 0;
                            state <= STOP_A;
                        end
                    end

                    STOP_A: begin
                        scl <= 1'b0;
                        sda_drive_low <= 1'b1;
                        state <= STOP_B;
                    end

                    STOP_B: begin
                        scl <= 1'b1;
                        sda_drive_low <= 1'b1;
                        state <= STOP_C;
                    end

                    STOP_C: begin
                        scl <= 1'b1;
                        sda_drive_low <= 1'b0;
                        state <= DONE_STATE;
                    end

                    DONE_STATE: begin
                        busy <= 1'b0;
                        done <= 1'b1;
                        state <= IDLE;
                    end

                    default: state <= IDLE;

                endcase
            end
        end
    end

endmodule
