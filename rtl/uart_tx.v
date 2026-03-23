module uart_tx (
    input  wire       clk,
    input  wire       reset_n,
    input  wire       baud_tick,
    input  wire       tx_start,
    input  wire [7:0] tx_data,
    output reg        tx,
    output reg        tx_busy,
    output reg        tx_done
);

    // FSM States
    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;
    localparam STOP  = 2'b11;

    reg [1:0] state;
    reg [7:0] shift_reg;
    reg [2:0] bit_count;

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            state     <= IDLE;
            tx        <= 1'b1;   // Idle line is high
            tx_busy   <= 1'b0;
            tx_done   <= 1'b0;
            shift_reg <= 8'd0;
            bit_count <= 3'd0;
        end else begin
            tx_done <= 1'b0;  // default

            case (state)

                IDLE: begin
                    tx <= 1'b1;
                    tx_busy <= 1'b0;
                    if (tx_start) begin
                        shift_reg <= tx_data;
                        state     <= START;
                        tx_busy   <= 1'b1;
                    end
                end

                START: begin
                    if (baud_tick) begin
                        tx    <= 1'b0;   // Start bit
                        state <= DATA;
                        bit_count <= 3'd0;
                    end
                end

                DATA: begin
                    if (baud_tick) begin
                        tx <= shift_reg[0];       // LSB first
                        shift_reg <= shift_reg >> 1;
                        bit_count <= bit_count + 1;

                        if (bit_count == 3'd7) begin
                            state <= STOP;
                        end
                    end
                end

                STOP: begin
                    if (baud_tick) begin
                        tx <= 1'b1;   // Stop bit
                        state <= IDLE;
                        tx_done <= 1'b1;
                        tx_busy <= 1'b0;
                    end
                end

            endcase
        end
    end

endmodule