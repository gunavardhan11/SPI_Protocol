// =============================================================================
// SPI Controller - Top Level Module
// =============================================================================
// Description: Top-level SPI controller that instantiates master and slave
// =============================================================================

module spi_controller #(
    parameter CLOCK_DIVIDER = 4,  // Clock divider for master SPI clock
    parameter CPOL = 0,            // Clock polarity
    parameter CPHA = 0             // Clock phase
) (
    input  wire         clk,                 // System clock
    input  wire         rst_n,               // Active-low reset
    
    // Master Data Interface
    input  wire [7:0]   master_data_to_send,
    output wire [7:0]   master_data_received,
    input  wire         master_start,
    output wire         master_done,
    
    // Slave Data Interface
    input  wire [7:0]   slave_data_to_send,
    output wire [7:0]   slave_data_received,
    output wire         slave_done,
    
    // Debug Signals (optional)
    output wire         spi_clk_out,
    output wire         mosi_out,
    output wire         miso_out,
    output wire         cs_out
);

    // Internal SPI signals
    wire        sclk;
    wire        mosi;
    wire        miso;
    wire        cs_n;
    
    // Instantiate SPI Master
    spi_master #(
        .CLOCK_DIVIDER(CLOCK_DIVIDER),
        .CPOL(CPOL),
        .CPHA(CPHA)
    ) master_inst (
        .clk(clk),
        .rst_n(rst_n),
        .sclk(sclk),
        .mosi(mosi),
        .miso(miso),
        .cs_n(cs_n),
        .data_to_send(master_data_to_send),
        .data_received(master_data_received),
        .start_transfer(master_start),
        .transfer_done(master_done)
    );
    
    // Instantiate SPI Slave
    spi_slave #(
        .CPOL(CPOL),
        .CPHA(CPHA)
    ) slave_inst (
        .clk(clk),
        .rst_n(rst_n),
        .sclk(sclk),
        .mosi(mosi),
        .miso(miso),
        .cs_n(cs_n),
        .data_to_send(slave_data_to_send),
        .data_received(slave_data_received),
        .transfer_done(slave_done)
    );
    
    // Debug output assignments
    assign spi_clk_out = sclk;
    assign mosi_out = mosi;
    assign miso_out = miso;
    assign cs_out = cs_n;

endmodule
