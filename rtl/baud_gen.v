module baud_gen #(
    parameter CLK_FREQ = 50_000_000,   // 50 MHz
    parameter BAUD_RATE = 115200
)(
    input  wire clk,
    input  wire reset_n,
    output reg  baud_tick
);

    // Calculate divider value
    localparam integer DIVISOR = CLK_FREQ / BAUD_RATE;

    reg [15:0] counter;

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            counter   <= 0;
            baud_tick <= 0;
        end else begin
            if (counter == DIVISOR-1) begin
                counter   <= 0;
                baud_tick <= 1;
            end else begin
                counter   <= counter + 1;
                baud_tick <= 0;
            end
        end
    end

endmodule