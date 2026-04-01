// =============================================================================
// SPI Master Module
// =============================================================================
// Description: SPI Master controller that initiates communication with slave
// Features:
//   - Configurable clock polarity (CPOL) and clock phase (CPHA)
//   - Configurable SPI clock frequency
//   - 8-bit data transmission
//   - Independent read/write operations
// =============================================================================

module spi_master #(
    parameter CLOCK_DIVIDER = 4,  // Clock divider for SPI clock (divides system clock)
    parameter CPOL = 0,            // Clock polarity (0 or 1)
    parameter CPHA = 0             // Clock phase (0 or 1)
) (
    input  wire         clk,           // System clock
    input  wire         rst_n,         // Active-low reset
    
    // SPI Interface
    output reg          sclk,          // SPI Clock
    output reg          mosi,          // Master Out Slave In
    input  wire         miso,          // Master In Slave Out
    output reg          cs_n,          // Chip Select (active-low)
    
    // Data Interface
    input  wire [7:0]   data_to_send,  // Data to transmit
    output reg  [7:0]   data_received, // Data received
    input  wire         start_transfer,// Start SPI transfer
    output reg          transfer_done   // Transfer complete flag
);

    // State Machine
    localparam IDLE     = 2'b00;
    localparam TRANSFER = 2'b01;
    localparam CLEANUP  = 2'b10;
    
    reg [1:0]  state;
    reg [1:0]  next_state;
    reg [2:0]  bit_counter;      // Count bits 0-7
    reg [7:0]  shift_reg_tx;     // Transmit shift register
    reg [7:0]  shift_reg_rx;     // Receive shift register
    reg [15:0] clk_counter;      // Clock divider counter
    reg        spi_clk_enable;   // Enable SPI clock
    reg        spi_clk_internal; // Internal SPI clock
    reg        start_transfer_r1;// Synchronized start pulse
    reg        start_transfer_r2;// Synchronized start pulse
    
    // Clock divider for SPI clock generation
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            clk_counter <= 16'b0;
            spi_clk_internal <= 0;
        end else if (spi_clk_enable) begin
            if (clk_counter == (CLOCK_DIVIDER - 1)) begin
                clk_counter <= 16'b0;
                spi_clk_internal <= ~spi_clk_internal;
            end else begin
                clk_counter <= clk_counter + 1;
            end
        end else begin
            clk_counter <= 16'b0;
            spi_clk_internal <= CPOL; // Reset to idle state
        end
    end
    
    // Set SCLK based on CPOL and internal clock
    always @(*) begin
        if (CPOL == 0)
            sclk = spi_clk_internal;
        else
            sclk = ~spi_clk_internal;
    end
    
    // Synchronize start_transfer signal
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            start_transfer_r1 <= 1'b0;
            start_transfer_r2 <= 1'b0;
        end else begin
            start_transfer_r1 <= start_transfer;
            start_transfer_r2 <= start_transfer_r1;
        end
    end
    
    // State Machine Logic
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            state <= IDLE;
        else
            state <= next_state;
    end
    
    always @(*) begin
        next_state = state;
        case (state)
            IDLE: begin
                if (start_transfer_r2 && !start_transfer_r1) // Detect rising edge
                    next_state = TRANSFER;
            end
            TRANSFER: begin
                if (bit_counter == 3'b111 && spi_clk_internal != CPOL)
                    next_state = CLEANUP;
            end
            CLEANUP: begin
                next_state = IDLE;
            end
            default: next_state = IDLE;
        endcase
    end
    
    // Control signals and data shifting
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            cs_n <= 1'b1;
            shift_reg_tx <= 8'b0;
            shift_reg_rx <= 8'b0;
            bit_counter <= 3'b0;
            spi_clk_enable <= 1'b0;
            transfer_done <= 1'b0;
            mosi <= 1'b0;
        end else begin
            transfer_done <= 1'b0;
            
            case (state)
                IDLE: begin
                    cs_n <= 1'b1;
                    spi_clk_enable <= 1'b0;
                    bit_counter <= 3'b0;
                    if (start_transfer_r2 && !start_transfer_r1) begin
                        shift_reg_tx <= data_to_send;
                        shift_reg_rx <= 8'b0;
                        cs_n <= 1'b0;
                        spi_clk_enable <= 1'b1;
                    end
                end
                
                TRANSFER: begin
                    // CPHA = 0: Change data on trailing edge, sample on leading edge
                    // CPHA = 1: Sample on trailing edge, change data on leading edge
                    if (CPHA == 0) begin
                        // Leading edge: sample MISO
                        if (spi_clk_internal == 1'b1 && spi_clk_internal != CPOL) begin
                            shift_reg_rx <= {shift_reg_rx[6:0], miso};
                        end
                        // Trailing edge: shift out next bit
                        if (spi_clk_internal == 1'b0 && spi_clk_internal == CPOL) begin
                            if (bit_counter < 8) begin
                                mosi <= shift_reg_tx[7 - bit_counter];
                                bit_counter <= bit_counter + 1;
                            end
                        end
                    end else begin
                        // CPHA = 1
                        if (spi_clk_internal == 1'b0 && spi_clk_internal == CPOL) begin
                            shift_reg_rx <= {shift_reg_rx[6:0], miso};
                        end
                        if (spi_clk_internal == 1'b1 && spi_clk_internal != CPOL) begin
                            if (bit_counter < 8) begin
                                mosi <= shift_reg_tx[7 - bit_counter];
                                bit_counter <= bit_counter + 1;
                            end
                        end
                    end
                end
                
                CLEANUP: begin
                    mosi <= 1'b0;
                    cs_n <= 1'b1;
                    spi_clk_enable <= 1'b0;
                    data_received <= shift_reg_rx;
                    transfer_done <= 1'b1;
                end
            endcase
        end
    end

endmodule
