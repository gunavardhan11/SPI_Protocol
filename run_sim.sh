#!/bin/bash
# Simulation runner script for SPI Protocol

echo "========================================"
echo "SPI Protocol - Simulation Script"
echo "========================================"
echo ""

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if ModelSim/QuestaSim is installed
if ! command -v vlog &> /dev/null; then
    echo -e "${RED}Error: vlog (ModelSim) not found in PATH${NC}"
    echo "Please install ModelSim/QuestaSim or add it to your PATH"
    exit 1
fi

echo -e "${YELLOW}Step 1: Creating work directory...${NC}"
rm -rf work
vlib work

echo -e "${YELLOW}Step 2: Compiling RTL files...${NC}"
vlog -sv rtl/spi_master.v rtl/spi_slave.v rtl/spi_controller.v

if [ $? -ne 0 ]; then
    echo -e "${RED}RTL compilation failed!${NC}"
    exit 1
fi

echo -e "${YELLOW}Step 3: Compiling testbench...${NC}"
vlog -sv tb/spi_tb.v

if [ $? -ne 0 ]; then
    echo -e "${RED}Testbench compilation failed!${NC}"
    exit 1
fi

echo -e "${YELLOW}Step 4: Running simulation...${NC}"
vsim -c -do "run; quit" work.spi_tb

if [ $? -eq 0 ]; then
    echo -e "${GREEN}Simulation completed successfully!${NC}"
else
    echo -e "${RED}Simulation failed!${NC}"
    exit 1
fi

echo ""
echo "========================================"
echo -e "${GREEN}All steps completed!${NC}"
echo "========================================"
