#!/usr/bin/env tclsh
###############################################################################
# run_simulation.tcl - Vivado xsim Simulation Script for RR Arbiter
# Description: Compiles and runs UVM testbench for 2-Client Round-Robin Arbiter
# Author: Verification Engineer Agent
# Usage: vivado -mode batch -source run_simulation.tcl -tclargs [TEST_NAME] [SEED]
###############################################################################

# Set default values
set test_name "rr_arbiter_random_test"
set seed 1
set compile_only 0
set gui_mode 0
set coverage_enable 1

# Parse command line arguments
set argc [llength $argv]
for {set i 0} {$i < $argc} {incr i} {
    set arg [lindex $argv $i]
    switch -glob -- $arg {
        "-test" {
            incr i
            set test_name [lindex $argv $i]
        }
        "-seed" {
            incr i
            set seed [lindex $argv $i]
        }
        "-compile_only" {
            set compile_only 1
        }
        "-gui" {
            set gui_mode 1
        }
        "-no_coverage" {
            set coverage_enable 0
        }
        default {
            puts "Unknown argument: $arg"
        }
    }
}

# Project paths - use absolute paths
set project_root "/home/duttpanchal04/vlsi_ai_agent_work/linkedin_vlsi_agents/meet_design_verification_agent"
set project_name "rr_arbiter_sim"
set project_dir "$project_root/sim_project_${test_name}_${seed}"
set src_dir "$project_root/design/rtl"
set uvm_dir "$project_root/verification/uvm"
set work_dir "$project_dir/xsim.dir"

# Create project directory
file mkdir $project_dir
cd $project_dir

puts "================================================================================"
puts "RR Arbiter Simulation - Test: $test_name, Seed: $seed"
puts "================================================================================"

# Create Vivado project (non-project mode for xsim)
# Read sources
puts "\nSTEP 1: Reading sources..."

# UVM library (built-in to Vivado)
# Read DUT
read_verilog -sv $src_dir/rr_arbiter.sv

# Read UVM testbench
read_verilog -sv $uvm_dir/rr_arbiter_if.sv
read_verilog -sv $uvm_dir/rr_arbiter_seq_item.sv
read_verilog -sv $uvm_dir/rr_arbiter_sequencer.sv
read_verilog -sv $uvm_dir/rr_arbiter_driver.sv
read_verilog -sv $uvm_dir/rr_arbiter_monitor.sv
read_verilog -sv $uvm_dir/rr_arbiter_agent.sv
read_verilog -sv $uvm_dir/rr_arbiter_scoreboard.sv
read_verilog -sv $uvm_dir/rr_arbiter_coverage.sv
read_verilog -sv $uvm_dir/rr_arbiter_env.sv
read_verilog -sv $uvm_dir/rr_arbiter_base_test.sv
read_verilog -sv $uvm_dir/rr_arbiter_directed_test.sv
read_verilog -sv $uvm_dir/rr_arbiter_random_test.sv
read_verilog -sv $uvm_dir/rr_arbiter_top.sv

puts "Sources read successfully."

# Compile design for simulation
puts "\nSTEP 2: Compiling design..."
if {$coverage_enable} {
    # Enable coverage compilation
    set_property compile_coverage true [get_files -all]
}

# Elaborate
elaborate rr_arbiter_top -timescale 1ns/1ps -lib work \
    -generic UVM_TESTNAME=$test_name \
    -generic UVM_SEED=$seed \
    -generic UVM_VERBOSITY=UVM_MEDIUM \
    -relax

if {[catch {elaborate rr_arbiter_top -timescale 1ns/1ps -lib work \
    -generic UVM_TESTNAME=$test_name \
    -generic UVM_SEED=$seed \
    -generic UVM_VERBOSITY=UVM_MEDIUM \
    -relax} err]} {
    puts "ERROR during elaboration: $err"
    exit 1
}
puts "Elaboration successful."

if {$compile_only} {
    puts "Compile-only mode: Exiting after elaboration."
    exit 0
}

# Simulation run
puts "\nSTEP 3: Running simulation..."
puts "Test: $test_name, Seed: $seed"

# Set simulation runtime options
set_property xsim.simulate.runtime {-all} [current_fileset]
set_property xsim.simulate.log_file "simulate_${test_name}_${seed}.log" [current_fileset]

# Run simulation
if {$gui_mode} {
    launch_simulation -gui
} else {
    launch_simulation -scripts_only
    # Run xsim directly for batch mode
    exec xsim rr_arbiter_top -R \
        -testplusarg "UVM_TESTNAME=$test_name" \
        -testplusarg "UVM_SEED=$seed" \
        -testplusarg "UVM_VERBOSITY=UVM_MEDIUM" \
        -log simulate_${test_name}_${seed}.log \
        -wdb waves_${test_name}_${seed}.wdb \
        -cov_db coverage_${test_name}_${seed}.ccdb
}

puts "Simulation completed."

# Coverage report
if {$coverage_enable} {
    puts "\nSTEP 4: Generating coverage report..."
    exec xsim -cov_db coverage_${test_name}_${seed}.ccdb -cov_report coverage_report_${test_name}_${seed}
    puts "Coverage report generated."
}

# Copy results to results directory
puts "\nSTEP 5: Copying results..."
set results_dir "../../results"
file mkdir $results_dir/simulation
file mkdir $results_dir/waveforms
file mkdir $results_dir/logs
file mkdir $results_dir/coverage

file copy -force simulate_${test_name}_${seed}.log $results_dir/logs/
if {[file exists waves_${test_name}_${seed}.wdb]} {
    file copy -force waves_${test_name}_${seed}.wdb $results_dir/waveforms/
}
if {[file exists waves.vcd]} {
    file copy -force waves.vcd $results_dir/waveforms/waves_${test_name}_${seed}.vcd
}
if {[file exists coverage_${test_name}_${seed}.ccdb]} {
    file copy -force coverage_${test_name}_${seed}.ccdb $results_dir/coverage/
}
if {[file exists coverage_report_${test_name}_${seed}.html]} {
    file copy -force coverage_report_${test_name}_${seed}.html $results_dir/coverage/
}

puts "Results copied to $results_dir"

puts "\n================================================================================"
puts "SIMULATION COMPLETE: $test_name (seed=$seed)"
puts "================================================================================"

exit 0