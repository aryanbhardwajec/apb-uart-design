module apb_uart_top (
    input  wire        PCLK,
    input  wire        PRESETn,
    input  wire        PSEL,
    input  wire        PENABLE,
    input  wire        PWRITE,
    input  wire [7:0]  PADDR,
    input  wire [31:0] PWDATA,
    output wire [31:0] PRDATA,
    output wire        PREADY,

    input  wire        rx,
    output wire        tx
);

    // Internal wires
    wire [7:0] tx_data;
    wire       tx_start;
    wire       tx_busy;
    wire       tx_done;

    wire [7:0] rx_data;
    wire       rx_done;

    wire       baud_tick;

    // -------------------------
    // Baud Generator
    // -------------------------
    baud_gen #(
        .CLK_FREQ(50_000_000),
        .BAUD_RATE(115200)
    ) u_baud_gen (
        .clk(PCLK),
        .reset_n(PRESETn),
        .baud_tick(baud_tick)
    );

    // -------------------------
    // UART Transmitter
    // -------------------------
    uart_tx u_uart_tx (
        .clk(PCLK),
        .reset_n(PRESETn),
        .baud_tick(baud_tick),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx(tx),
        .tx_busy(tx_busy),
        .tx_done(tx_done)
    );

    // -------------------------
    // UART Receiver
    // -------------------------
    uart_rx u_uart_rx (
        .clk(PCLK),
        .reset_n(PRESETn),
        .baud_tick(baud_tick),
        .rx(rx),
        .rx_data(rx_data),
        .rx_done(rx_done)
    );

    // -------------------------
    // APB Slave Interface
    // -------------------------
    apb_slave_if u_apb_slave (
        .PCLK(PCLK),
        .PRESETn(PRESETn),
        .PSEL(PSEL),
        .PENABLE(PENABLE),
        .PWRITE(PWRITE),
        .PADDR(PADDR),
        .PWDATA(PWDATA),
        .PRDATA(PRDATA),
        .PREADY(PREADY),

        .tx_data(tx_data),
        .tx_start(tx_start),
        .tx_busy(tx_busy),
        .tx_done(tx_done),
        .rx_data(rx_data),
        .rx_done(rx_done)
    );

endmodule