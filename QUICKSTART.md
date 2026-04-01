# SPI Protocol - Quick Start Guide

## Getting Started in 5 Minutes

### 1. **File Organization**

```
SPI_Protocol/
├── README.md              ← Full documentation
├── QUICKSTART.md          ← This file
├── Makefile               ← Build automation
├── run_sim.sh             ← Linux/Mac simulation
├── run_sim.bat            ← Windows simulation
├── rtl/
│   ├── spi_master.v       ← Master controller
│   ├── spi_slave.v        ← Slave controller
│   ├── spi_controller.v   ← Top-level wrapper
│   └── spi_defines.vh     ← Configuration constants
└── tb/
    └── spi_tb.v           ← Test bench
```

---

## Quick Simulation Steps

### **Option A: Using Makefile (Linux/Mac)**

```bash
# Navigate to SPI_Protocol directory
cd SPI_Protocol

# Run all tests (compile and simulate)
make all

# For GUI mode:
make gui

# To clean up:
make clean
```

### **Option B: Using Batch Script (Windows)**

```cmd
# Navigate to SPI_Protocol directory
cd SPI_Protocol

# Run simulation
run_sim.bat
```

### **Option C: Using Shell Script (Linux/Mac)**

```bash
cd SPI_Protocol
chmod +x run_sim.sh
./run_sim.sh
```

---

## Understanding the Code

### **SPI Master Basic Operation**

```verilog
// 1. Set data to send
master_data_to_send <= 8'hA5;

// 2. Pulse start signal
master_start <= 1'b1;
@(posedge clk);
master_start <= 1'b0;

// 3. Wait for completion
wait(master_done);

// 4. Read received data
received_data = master_data_received;
```

### **SPI Slave Basic Operation**

```verilog
// Slave automatically responds to master
// Set data to send before master starts
slave_data_to_send <= 8'h5A;

// Wait for transfer complete signal
@(posedge slave_done);

// Read data received from master
received_data = slave_data_received;
```

---

## Configuration Quick Reference

### **Change SPI Clock Frequency**

In `spi_controller.v` instantiation:

```verilog
// Default: 100 MHz system clock, CLOCK_DIVIDER=4 → ~12.5 MHz SPI clock
spi_controller #(
    .CLOCK_DIVIDER(8)    // <-- Increase to slow down SPI clock
    // SPI clock = 100 MHz / (2 * 8) = 6.25 MHz
)
```

### **Change SPI Mode**

```verilog
// Mode 0 (clock idles low, sample on rising edge) - Default
spi_controller #(.CPOL(0), .CPHA(0))

// Mode 1 (clock idles low, sample on falling edge)
spi_controller #(.CPOL(0), .CPHA(1))

// Mode 2 (clock idles high, sample on falling edge)
spi_controller #(.CPOL(1), .CPHA(0))

// Mode 3 (clock idles high, sample on rising edge)
spi_controller #(.CPOL(1), .CPHA(1))
```

---

## Test Results Interpretation

### **Successful Test Output**

```
TEST 1: Simple Data Transfer
Master sent: 0xA5
Master received: 0x5A
Slave sent: 0x5A
Slave received: 0xA5
PASS: Data transferred correctly
```

**What This Means:**
- ✅ Master sent 0xA5, received 0x5A from slave
- ✅ Slave sent 0x5A, received 0xA5 from master
- ✅ Full-duplex communication working correctly

### **Failed Test Output**

```
FAIL: Data transfer mismatch
```

**Troubleshooting:**
1. Check CPOL/CPHA settings match on master and slave
2. Verify CLOCK_DIVIDER is not too small
3. Check reset sequence in test
4. Verify waveforms in simulation GUI

---

## Common Configurations

### **For 1 MHz SPI Clock** (from 100 MHz system)

```verilog
spi_controller #(.CLOCK_DIVIDER(50))
// SPI_CLK = 100 MHz / (2 * 50) = 1 MHz
```

### **For 10 MHz SPI Clock** (from 100 MHz system)

```verilog
spi_controller #(.CLOCK_DIVIDER(5))
// SPI_CLK = 100 MHz / (2 * 5) = 10 MHz
```

### **For 25 MHz SPI Clock** (from 100 MHz system)

```verilog
spi_controller #(.CLOCK_DIVIDER(2))
// SPI_CLK = 100 MHz / (2 * 2) = 25 MHz
```

---

## Design Features at a Glance

| Feature | Value |
|---------|-------|
| **Protocol** | SPI (Serial Peripheral Interface) |
| **Data Width** | 8 bits |
| **Clock Modes** | 4 (CPOL/CPHA combinations) |
| **Full-Duplex** | Yes |
| **Chip Select** | Active-low |
| **Synchronous** | Yes |
| **Clock Source** | Master-generated |

---

## Next Steps

1. **Read Full Documentation**
   - See [README.md](README.md) for detailed information

2. **Customize for Your Design**
   - Modify parameters as needed
   - Integrate `spi_controller` into your design

3. **Extend Functionality**
   - Add FIFO interfaces
   - Support multiple slaves
   - Add interrupts

4. **Synthesis**
   - Use standard FPGA/ASIC synthesis tools
   - Design is fully synthesizable

---

## Simulation Tools

### **Recommended Tools**
- ModelSim/QuestaSim (included Makefile)
- VCS
- Vivado Simulator
- Icarus Verilog (free, open-source)

### **Waveform Viewers**
- ModelSim GUI (built-in)
- GTKWave (free, open-source)
- Vivado IDE

---

## Timing Reference

| Operation | Time |
|-----------|------|
| Reset Release to Ready | 5 clock cycles |
| Per-bit Transfer Time | 2 SPI clock cycles |
| 8-bit Transfer Time | 16 SPI clock cycles |
| Chip Select Active to First Clock | 1-2 clock cycles |

---

## Verification Checklist

Before using in production:

- [ ] Run simulation `make all`
- [ ] All tests pass
- [ ] Verify clock frequency
- [ ] Verify CPOL/CPHA mode matches device
- [ ] Check setup/hold time requirements
- [ ] Review timing reports (if synthesized)
- [ ] Test with actual slave device

---

## Support & Documentation

- **Full Details**: See [README.md](README.md)
- **Code Comments**: Check individual `.v` files
- **Testbench Examples**: See [tb/spi_tb.v](tb/spi_tb.v)
- **Configuration**: See [rtl/spi_defines.vh](rtl/spi_defines.vh)

---

## Key Files to Modify

For custom integration:

1. **Clock Divider**: Modify `CLOCK_DIVIDER` parameter
2. **SPI Mode**: Modify `CPOL` and `CPHA` parameters
3. **Data Width**: Extend bus widths (requires code changes)
4. **Slave Count**: Create multiple slave instances

---

**Ready to simulate?**

```bash
make all
```

Or see the [README.md](README.md) for more detailed information!
