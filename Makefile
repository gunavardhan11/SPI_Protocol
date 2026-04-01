# Makefile for SPI Protocol Simulation
# Supports ModelSim/QuestaSim simulation

VLOG_FLAGS = -sv
VSIM_FLAGS = -c -do "run; quit"

# Directories
RTL_DIR = rtl
TB_DIR = tb
WORK_DIR = work
SIM_DIR = sim

# Source files
RTL_FILES = $(RTL_DIR)/spi_master.v \
            $(RTL_DIR)/spi_slave.v \
            $(RTL_DIR)/spi_controller.v

TB_FILES = $(TB_DIR)/spi_tb.v

SOURCES = $(RTL_FILES) $(TB_FILES)

# Targets
.PHONY: all clean compile simulate gui help

all: simulate

help:
	@echo "SPI Protocol Makefile Commands:"
	@echo "  make compile   - Compile sources and create work library"
	@echo "  make simulate  - Compile and run simulation"
	@echo "  make gui       - Compile and run simulation with waveform GUI"
	@echo "  make clean     - Remove work directory and logs"
	@echo "  make all       - Default (same as simulate)"

# Create work directory and compile
compile:
	@echo "=== Compiling SPI modules ==="
	vlog $(VLOG_FLAGS) -work $(WORK_DIR) $(SOURCES)
	@echo "=== Compilation complete ==="

# Run simulation (batch mode)
simulate: compile
	@echo "=== Running simulation ==="
	vsim $(VSIM_FLAGS) -work $(WORK_DIR) tb
	@echo "=== Simulation complete ==="

# Run simulation with GUI
gui: compile
	@echo "=== Running simulation with GUI ==="
	vsim -gui -work $(WORK_DIR) tb
	@echo "=== GUI simulation started ==="

# Clean up
clean:
	@echo "=== Cleaning up ==="
	rm -rf $(WORK_DIR)
	rm -f transcript
	rm -f *.wdb
	@echo "=== Cleanup complete ==="

# View waveforms (after simulation)
wave:
	@echo "=== Opening waveform file ==="
	gtkwave dump.vcd &

.DEFAULT_GOAL := all
