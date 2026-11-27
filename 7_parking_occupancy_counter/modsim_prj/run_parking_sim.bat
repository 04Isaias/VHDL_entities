REM This script opens modsim and runs run_sim.tcl from a windows terminal.
REM NOTE: The directory containing vsim.exe  
REM must be in your path variables for this script to work. 
where vsim.exe >nul 2>&1
if errorlevel 1 (
    echo vsim.exe was not found on PATH.
    exit /b 1
)

set "PARKING_SIM_DIR=%~dp0"
vsim.exe -do "do {%~dp0run_sim.tcl}"
