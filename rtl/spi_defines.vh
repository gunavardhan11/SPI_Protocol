// =============================================================================
// SPI Configuration and Constants
// =============================================================================
// This file contains useful configuration parameters and constants
// for SPI protocol implementation
// =============================================================================

// Clock frequency definitions (in Hz)
`define CLK_100MHZ      100_000_000
`define CLK_50MHZ       50_000_000
`define CLK_25MHZ       25_000_000
`define CLK_10MHZ       10_000_000

// Clock divider values for common SPI frequencies
// Calculate: SPI_CLK = SYSTEM_CLK / (2 * CLOCK_DIVIDER)
`define SPI_CLK_DIV_1MHZ      50   // From 100MHz system clock
`define SPI_CLK_DIV_5MHZ      10   // From 100MHz system clock
`define SPI_CLK_DIV_10MHZ     5    // From 100MHz system clock
`define SPI_CLK_DIV_12_5MHZ   4    // From 100MHz system clock
`define SPI_CLK_DIV_25MHZ     2    // From 100MHz system clock
`define SPI_CLK_DIV_50MHZ     1    // From 100MHz system clock (max)

// SPI Mode definitions
`define SPI_MODE_0      {1'b0, 1'b0}  // CPOL=0, CPHA=0
`define SPI_MODE_1      {1'b0, 1'b1}  // CPOL=0, CPHA=1
`define SPI_MODE_2      {1'b1, 1'b0}  // CPOL=1, CPHA=0
`define SPI_MODE_3      {1'b1, 1'b1}  // CPOL=1, CPHA=1

// CPOL/CPHA individual bits
`define CPOL_0          1'b0           // Clock idles low
`define CPOL_1          1'b1           // Clock idles high
`define CPHA_0          1'b0           // Sample on leading edge
`define CPHA_1          1'b1           // Sample on trailing edge

// Data width
`define SPI_DATA_WIDTH  8              // Standard SPI data width (bits)

// CS polarity
`define CS_ACTIVE_LOW   1'b0           // Standard CS behavior
`define CS_INACTIVE_HIGH 1'b1

// Common data patterns for testing
`define TEST_PATTERN_ALL_ZEROS      8'h00
`define TEST_PATTERN_ALL_ONES       8'hFF
`define TEST_PATTERN_ALTERNATING_0  8'hAA  // 10101010
`define TEST_PATTERN_ALTERNATING_1  8'h55  // 01010101
`define TEST_PATTERN_RISING          8'h01  // 00000001
`define TEST_PATTERN_FALLING         8'h80  // 10000000

// Timing constants (in nanoseconds)
`define TSETUP          1              // Setup time
`define THOLD           1              // Hold time
`define TPROPDELAY      2              // Propagation delay
`define TSYNCHRONIZER   3              // Synchronizer delay (3 clock cycles)

// State machine states
`define STATE_IDLE      2'b00
`define STATE_TRANSFER  2'b01
`define STATE_CLEANUP   2'b10

// Useful macros
`define RESET_ACTIVE    1'b0
`define RESET_INACTIVE  1'b1
`define ENABLE          1'b1
`define DISABLE         1'b0
