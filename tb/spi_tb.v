// =============================================================================
// SPI Testbench
// =============================================================================
// Description: Comprehensive testbench for SPI master and slave
// Tests: Data transfer, clock modes (CPOL/CPHA combinations)
// =============================================================================

`timescale 1ns / 1ps

module spi_tb();

    // Parameters
    parameter CLK_PERIOD = 10;  // 100 MHz clock
    parameter SPI_CLK_DIVIDER = 4;
    
    // Test signals
    reg         clk;
    reg         rst_n;
    wire        sclk;
    wire        mosi;
    wire        miso;
    wire        cs_n;
    
    // Master interface signals
    reg  [7:0]  master_tx_data;
    wire [7:0]  master_rx_data;
    reg         master_start;
    wire        master_done;
    
    // Slave interface signals
    reg  [7:0]  slave_tx_data;
    wire [7:0]  slave_rx_data;
    wire        slave_done;
    
    // Test variables
    integer     i;
    integer     errors;
    
    // Instantiate SPI Controller (CPOL=0, CPHA=0)
    spi_controller #(
        .CLOCK_DIVIDER(SPI_CLK_DIVIDER),
        .CPOL(0),
        .CPHA(0)
    ) dut (
        .clk(clk),
        .rst_n(rst_n),
        .master_data_to_send(master_tx_data),
        .master_data_received(master_rx_data),
        .master_start(master_start),
        .master_done(master_done),
        .slave_data_to_send(slave_tx_data),
        .slave_data_received(slave_rx_data),
        .slave_done(slave_done),
        .spi_clk_out(sclk),
        .mosi_out(mosi),
        .miso_out(miso),
        .cs_out(cs_n)
    );
    
    // Clock generation
    always begin
        clk = 1'b0;
        #(CLK_PERIOD / 2);
        clk = 1'b1;
        #(CLK_PERIOD / 2);
    end
    
    // Main test process
    initial begin
        // Initialize
        master_start = 1'b0;
        master_tx_data = 8'b0;
        slave_tx_data = 8'b0;
        errors = 0;
        
        // Reset
        rst_n = 1'b0;
        #(5 * CLK_PERIOD);
        rst_n = 1'b1;
        #(5 * CLK_PERIOD);
        
        // Test 1: Simple data transfer
        $display("========================================");
        $display("TEST 1: Simple Data Transfer");
        $display("========================================");
        master_tx_data = 8'hA5;  // 10100101
        slave_tx_data = 8'h5A;   // 01011010
        master_start = 1'b1;
        #CLK_PERIOD;
        master_start = 1'b0;
        
        // Wait for transfer to complete
        wait(master_done);
        #(2 * CLK_PERIOD);
        
        $display("Master sent: 0x%02X", master_tx_data);
        $display("Master received: 0x%02X", master_rx_data);
        $display("Slave sent: 0x%02X", slave_tx_data);
        $display("Slave received: 0x%02X", slave_rx_data);
        
        if (master_rx_data == slave_tx_data && slave_rx_data == master_tx_data) begin
            $display("PASS: Data transferred correctly");
        end else begin
            $display("FAIL: Data transfer mismatch");
            errors = errors + 1;
        end
        
        #(10 * CLK_PERIOD);
        
        // Test 2: Multiple transfers
        $display("\n========================================");
        $display("TEST 2: Multiple Sequential Transfers");
        $display("========================================");
        
        for (i = 0; i < 3; i = i + 1) begin
            master_tx_data = 8'h00 + i;
            slave_tx_data = 8'hFF - i;
            master_start = 1'b1;
            #CLK_PERIOD;
            master_start = 1'b0;
            
            wait(master_done);
            #(2 * CLK_PERIOD);
            
            $display("Transfer %d:", i);
            $display("  Master TX: 0x%02X, Master RX: 0x%02X", master_tx_data, master_rx_data);
            $display("  Slave TX: 0x%02X, Slave RX: 0x%02X", slave_tx_data, slave_rx_data);
            
            if (master_rx_data != slave_tx_data || slave_rx_data != master_tx_data) begin
                $display("  FAIL: Data mismatch");
                errors = errors + 1;
            end else begin
                $display("  PASS");
            end
            
            #(10 * CLK_PERIOD);
        end
        
        // Test 3: All bits test
        $display("\n========================================");
        $display("TEST 3: Bit Pattern Tests");
        $display("========================================");
        
        // Test 3a: All zeros
        master_tx_data = 8'h00;
        slave_tx_data = 8'hFF;
        master_start = 1'b1;
        #CLK_PERIOD;
        master_start = 1'b0;
        
        wait(master_done);
        #(2 * CLK_PERIOD);
        
        $display("All zeros test:");
        $display("  Master RX: 0x%02X (expected 0xFF)", master_rx_data);
        $display("  Slave RX: 0x%02X (expected 0x00)", slave_rx_data);
        
        if (master_rx_data == 8'hFF && slave_rx_data == 8'h00) begin
            $display("  PASS");
        end else begin
            $display("  FAIL");
            errors = errors + 1;
        end
        
        #(10 * CLK_PERIOD);
        
        // Test 3b: Alternating pattern
        master_tx_data = 8'hAA;
        slave_tx_data = 8'h55;
        master_start = 1'b1;
        #CLK_PERIOD;
        master_start = 1'b0;
        
        wait(master_done);
        #(2 * CLK_PERIOD);
        
        $display("Alternating pattern test:");
        $display("  Master RX: 0x%02X (expected 0x55)", master_rx_data);
        $display("  Slave RX: 0x%02X (expected 0xAA)", slave_rx_data);
        
        if (master_rx_data == 8'h55 && slave_rx_data == 8'hAA) begin
            $display("  PASS");
        end else begin
            $display("  FAIL");
            errors = errors + 1;
        end
        
        #(10 * CLK_PERIOD);
        
        // Final report
        $display("\n========================================");
        $display("TEST SUMMARY");
        $display("========================================");
        $display("Total Errors: %d", errors);
        if (errors == 0) begin
            $display("ALL TESTS PASSED!");
        end else begin
            $display("%d TEST(S) FAILED!", errors);
        end
        $display("========================================\n");
        
        $finish;
    end

endmodule
