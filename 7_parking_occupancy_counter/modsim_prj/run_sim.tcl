# This is a simple script to compile and run the parking occupancy testbench
# It loads the wave format for analysis as well. 
if {![info exists ::env(PARKING_SIM_DIR)]} {
    error "PARKING_SIM_DIR is not set. Start the simulation using run_parking_sim.bat."
}
set script_dir [file normalize $::env(PARKING_SIM_DIR)]
set project_dir [file normalize [file join $script_dir ..]]
set repo_dir [file normalize [file join $project_dir ..]]

cd $script_dir

if {![file isdirectory work]} {
    vlib work
}
vmap work work

vcom -2008 -work work [file join $repo_dir 8_generic_counter generic_counter.vhd]
vcom -2008 -work work [file join $project_dir parking_occupancy_fsm.vhd]
vcom -2008 -work work [file join $project_dir parking_occupancy_sys.vhd]
vcom -2008 -work work [file join $project_dir parking_occupancy_sys_tb.vhd]

vsim -t 1ps work.parking_occupancy_sys_tb
do wave.do
run -all