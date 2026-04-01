// =============================================================================
// SPI Slave Module
// =============================================================================
// Description: SPI Slave controller that responds to master communication
// Features:
//   - Configurable clock polarity (CPOL) and clock phase (CPHA)
//   - 8-bit data transmission
//   - Responds to master-generated clock
// =============================================================================

module spi_slave #(
    parameter CPOL = 0,  // Clock polarity (0 or 1)
    parameter CPHA = 0   // Clock phase (0 or 1)
) (
    input  wire         clk,           // System clock
    input  wire         rst_n,         // Active-low reset
    
    // SPI Interface
    input  wire         sclk,          // SPI Clock (from master)
    input  wire         mosi,          // Master Out Slave In
    output reg          miso,          // Master In Slave Out
    input  wire         cs_n,          // Chip Select (active-low)
    
    // Data Interface
    input  wire [7:0]   data_to_send,  // Data to transmit
    output reg  [7:0]   data_received, // Data received
    output reg          transfer_done   // Transfer complete flag
);

    // Synchronization and edge detection
    reg         sclk_r1, sclk_r2;      // Clock synchronization registers
    reg         cs_n_r1, cs_n_r2;      // CS synchronization registers
    reg         mosi_r1, mosi_r2;      // MOSI synchronization registers
    wire        sclk_rising_edge;      // Rising edge detect
    wire        sclk_falling_edge;     // Falling edge detect
    wire        cs_n_falling_edge;     // CS falling edge (activate)
    wire        cs_n_rising_edge;      // CS rising edge (deactivate)
    
    reg [7:0]   shift_reg_tx;          // Transmit shift register
    reg [7:0]   shift_reg_rx;          // Receive shift register
    reg [2:0]   bit_counter;           // Bit counter (0-7)
    reg         transfer_active;       // Transfer in progress
    
    // Edge detection
    assign sclk_rising_edge = (sclk_r2 == 1'b0) && (sclk_r1 == 1'b1);
    assign sclk_falling_edge = (sclk_r2 == 1'b1) && (sclk_r1 == 1'b0);
    assign cs_n_falling_edge = (cs_n_r2 == 1'b1) && (cs_n_r1 == 1'b0);
    assign cs_n_rising_edge = (cs_n_r2 == 1'b0) && (cs_n_r1 == 1'b1);
    
    // Synchronize inputs
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            sclk_r1 <= 1'b0;
            sclk_r2 <= 1'b0;
            cs_n_r1 <= 1'b1;
            cs_n_r2 <= 1'b1;
            mosi_r1 <= 1'b0;
            mosi_r2 <= 1'b0;
        end else begin
            sclk_r1 <= sclk;
            sclk_r2 <= sclk_r1;
            cs_n_r1 <= cs_n;
            cs_n_r2 <= cs_n_r1;
            mosi_r1 <= mosi;
            mosi_r2 <= mosi_r1;
        end
    end
    
    // Main slave logic
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            shift_reg_tx <= 8'b0;
            shift_reg_rx <= 8'b0;
            bit_counter <= 3'b0;
            miso <= 1'b0;
            transfer_active <= 1'b0;
            transfer_done <= 1'b0;
            data_received <= 8'b0;
        end else begin
            transfer_done <= 1'b0;
            
            // Chip Select handling
            if (cs_n_falling_edge) begin
                // Start of transfer
                shift_reg_tx <= data_to_send;
                shift_reg_rx <= 8'b0;
                bit_counter <= 3'b0;
                transfer_active <= 1'b1;
                if (CPHA == 0)
                    miso <= data_to_send[7];  // Setup MSB for output
            end
            
            if (cs_n_rising_edge) begin
                // End of transfer
                transfer_active <= 1'b0;
                miso <= 1'b0;
                data_received <= shift_reg_rx;
                transfer_done <= 1'b1;
            end
            
            // Data shifting on sclk edges
            if (transfer_active && !cs_n_r2) begin
                if (CPHA == 0) begin
                    // CPHA = 0: Sample on leading edge, shift on trailing edge
                    if (sclk_rising_edge) begin
                        shift_reg_rx <= {shift_reg_rx[6:0], mosi_r2};
                    end
                    if (sclk_falling_edge) begin
                        if (bit_counter < 8) begin
                            shift_reg_tx <= {shift_reg_tx[6:0], 1'b0};
                            miso <= shift_reg_tx[6];
                            bit_counter <= bit_counter + 1;
                        end
                    end
                end else begin
                    // CPHA = 1: Shift on leading edge, sample on trailing edge
                    if (sclk_falling_edge) begin
                        shift_reg_rx <= {shift_reg_rx[6:0], mosi_r2};
                        if (bit_counter < 8) begin
                            shift_reg_tx <= {shift_reg_tx[6:0], 1'b0};
                            miso <= shift_reg_tx[6];
                            bit_counter <= bit_counter + 1;
                        end
                    end
                end
            end
        end
    end

endmodule
