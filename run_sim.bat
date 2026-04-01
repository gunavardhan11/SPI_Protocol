@REM Simulation runner script for SPI Protocol (Windows Batch)
@echo off
setlocal enabledelayedexpansion

echo ========================================
echo SPI Protocol - Simulation Script (Windows)
echo ========================================
echo.

REM Check if vlog is available
where vlog >nul 2>&1
if errorlevel 1 (
    echo Error: vlog (ModelSim) not found in PATH
    echo Please install ModelSim/QuestaSim or add it to your PATH
    exit /b 1
)

echo Step 1: Creating work directory...
if exist work (
    rmdir /s /q work
)
vlib work

echo Step 2: Compiling RTL files...
vlog -sv rtl/spi_master.v rtl/spi_slave.v rtl/spi_controller.v

if errorlevel 1 (
    echo RTL compilation failed!
    exit /b 1
)

echo Step 3: Compiling testbench...
vlog -sv tb/spi_tb.v

if errorlevel 1 (
    echo Testbench compilation failed!
    exit /b 1
)

echo Step 4: Running simulation...
vsim -c -do "run; quit" work.spi_tb

if errorlevel 1 (
    echo Simulation failed!
    exit /b 1
) else (
    echo Simulation completed successfully!
)

echo.
echo ========================================
echo All steps completed!
echo ========================================

endlocal
