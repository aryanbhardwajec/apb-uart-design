module apb_slave_if (
    input  wire        PCLK,
    input  wire        PRESETn,
    input  wire        PSEL,
    input  wire        PENABLE,
    input  wire        PWRITE,
    input  wire [7:0]  PADDR,
    input  wire [31:0] PWDATA,
    output reg  [31:0] PRDATA,
    output wire        PREADY,

    // UART interface
    output reg  [7:0]  tx_data,
    output reg         tx_start,
    input  wire        tx_busy,
    input  wire        tx_done,
    input  wire [7:0]  rx_data,
    input  wire        rx_done
);

    // Address Map
    localparam ADDR_TX_DATA = 8'h00;
    localparam ADDR_RX_DATA = 8'h04;
    localparam ADDR_STATUS  = 8'h08;
    localparam ADDR_CONTROL = 8'h0C;

    reg [31:0] control_reg;
    reg [31:0] status_reg;
    reg [7:0]  rx_data_reg;

    assign PREADY = 1'b1;   // Always ready (simple version)

    // Write logic
    always @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            tx_data     <= 8'd0;
            tx_start    <= 1'b0;
            control_reg <= 32'd0;
        end else begin
            tx_start <= 1'b0;  // default (pulse)

            if (PSEL && PENABLE && PWRITE) begin
                case (PADDR)

                    ADDR_TX_DATA: begin
                        tx_data  <= PWDATA[7:0];
                    end

                    ADDR_CONTROL: begin
                        control_reg <= PWDATA;
                        tx_start    <= PWDATA[0];  // bit0 = TX_START
                    end

                endcase
            end
        end
    end

    // Status update logic
    always @(posedge PCLK or negedge PRESETn) begin
        if (!PRESETn) begin
            status_reg  <= 32'd0;
            rx_data_reg <= 8'd0;
        end else begin
            status_reg[0] <= tx_busy;
            status_reg[1] <= rx_done;
            status_reg[2] <= tx_done;

            if (rx_done) begin
                rx_data_reg <= rx_data;
            end
        end
    end

    // Read logic
    always @(*) begin
        PRDATA = 32'd0;

        if (PSEL && PENABLE && !PWRITE) begin
            case (PADDR)

                ADDR_RX_DATA: PRDATA = {24'd0, rx_data_reg};
                ADDR_STATUS:  PRDATA = status_reg;
                ADDR_CONTROL: PRDATA = control_reg;

                default:      PRDATA = 32'd0;

            endcase
        end
    end

endmodule