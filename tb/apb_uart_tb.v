`timescale 1ns/1ps

module apb_uart_tb;

    reg PCLK;
    reg PRESETn;
    reg PSEL;
    reg PENABLE;
    reg PWRITE;
    reg [7:0]  PADDR;
    reg [31:0] PWDATA;
    wire [31:0] PRDATA;
    wire PREADY;

    reg rx;
    wire tx;

    // Instantiate DUT
    apb_uart_top DUT (
        .PCLK(PCLK),
        .PRESETn(PRESETn),
        .PSEL(PSEL),
        .PENABLE(PENABLE),
        .PWRITE(PWRITE),
        .PADDR(PADDR),
        .PWDATA(PWDATA),
        .PRDATA(PRDATA),
        .PREADY(PREADY),
        .rx(rx),
        .tx(tx)
    );

    // Clock generation (50 MHz)
    initial begin
        PCLK = 0;
        forever #10 PCLK = ~PCLK;  // 20ns period
    end

    // APB Write Task
    task apb_write;
        input [7:0] addr;
        input [31:0] data;
        begin
            @(posedge PCLK);
            PSEL   <= 1;
            PENABLE<= 0;
            PWRITE <= 1;
            PADDR  <= addr;
            PWDATA <= data;

            @(posedge PCLK);
            PENABLE <= 1;

            @(posedge PCLK);
            PSEL    <= 0;
            PENABLE <= 0;
        end
    endtask

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0,apb_uart_tb);
        // Reset
        PRESETn = 0;
        PSEL = 0;
        PENABLE = 0;
        PWRITE = 0;
        PADDR = 0;
        PWDATA = 0;
        rx = 1;   // idle line high

        #100;
        PRESETn = 1;

        #100;

        // Write TX data = 0x55
        apb_write(8'h00, 32'h00000055);

        // Trigger TX start (bit0=1)
        apb_write(8'h0C, 32'h00000001);

        #200000;   // wait for transmission

        $stop;

    end

endmodule