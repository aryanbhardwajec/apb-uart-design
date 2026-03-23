module uart_rx (
    input  wire       clk,
    input  wire       reset_n,
    input  wire       baud_tick,
    input  wire       rx,
    output reg [7:0]  rx_data,
    output reg        rx_done
);

    // FSM states
    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;
    localparam STOP  = 2'b11;

    reg [1:0] state;
    reg [7:0] shift_reg;
    reg [2:0] bit_count;

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            state      <= IDLE;
            shift_reg  <= 8'd0;
            bit_count  <= 3'd0;
            rx_data    <= 8'd0;
            rx_done    <= 1'b0;
        end else begin
            rx_done <= 1'b0;   // default

            case (state)

                IDLE: begin
                    if (rx == 1'b0) begin   // detect start bit
                        state <= START;
                    end
                end

                START: begin
                    if (baud_tick) begin
                        if (rx == 1'b0) begin
                            state <= DATA;
                            bit_count <= 3'd0;
                        end else begin
                            state <= IDLE; // false start
                        end
                    end
                end

                DATA: begin
                    if (baud_tick) begin
                        shift_reg <= {rx, shift_reg[7:1]}; // shift right
                        bit_count <= bit_count + 1;

                        if (bit_count == 3'd7) begin
                            state <= STOP;
                        end
                    end
                end

                STOP: begin
                    if (baud_tick) begin
                        if (rx == 1'b1) begin
                            rx_data <= shift_reg;
                            rx_done <= 1'b1;
                        end
                        state <= IDLE;
                    end
                end

            endcase
        end
    end

endmodule