#!/usr/bin/env tclsh
###############################################################################
# Vivado xsim Simulation Script for RR Arbiter Verification
# Author: Verification Engineer Agent
###############################################################################

# Configuration
set PROJECT_NAME "rr_arbiter_verif"
set TOP_MODULE "rr_arbiter_top"
set WORK_DIR "work"
set SIM_DIR "sim"

# Source files (relative to script location)
set SRC_DIR "../../design/rtl"
set UVM_DIR "../uvm"
set DUT_FILE "$SRC_DIR/rr_arbiter.sv"
set IF_FILE "$UVM_DIR/rr_arbiter_if.sv"
set PKG_FILE "$UVM_DIR/rr_arbiter_pkg.sv"
set TOP_FILE "$UVM_DIR/rr_arbiter_top.sv"

# UVM library path (adjust for your Vivado installation)
# Vivado includes UVM 1.2 at $VIVADO_DIR/data/verilog/src/uvm
set UVM_HOME $env(UVM_HOME)
if {$UVM_HOME == ""} {
    # Try to find Vivado UVM
    set VIVADO_VER [exec vivado -version | head -1 | awk '{print $2}']
    set UVM_HOME "$env(VIVADO_DIR)/data/verilog/src/uvm-1.2"
    puts "Using Vivado UVM at: $UVM_HOME"
}

# Test selection
set TEST_NAME [lindex $argv 0]
if {$TEST_NAME == ""} {
    set TEST_NAME "rr_arbiter_random_basic_test"
    puts "No test specified, defaulting to: $TEST_NAME"
}

# Available tests
set TESTS {
    rr_arbiter_single_client_0_test
    rr_arbiter_single_client_1_test
    rr_arbiter_simul_req_ptr0_test
    rr_arbiter_simul_req_ptr1_test
    rr_arbiter_backpressure_hold_test
    rr_arbiter_backpressure_req_capture_test
    rr_arbiter_req_withdrawal_stall_test
    rr_arbiter_req_assertion_stall_test
    rr_arbiter_simul_assert_withdraw_test
    rr_arbiter_reset_idle_test
    rr_arbiter_reset_during_grant_test
    rr_arbiter_reset_during_stall_test
    rr_arbiter_idle_no_req_test
    rr_arbiter_ptr_retention_test
    rr_arbiter_initial_priority_test
    rr_arbiter_random_basic_test
    rr_arbiter_random_heavy_stall_test
    rr_arbiter_random_fairness_test
    rr_arbiter_random_burst_test
    rr_arbiter_random_reset_test
    rr_arbiter_req_glitch_grant_test
    rr_arbiter_grant_ready_glitch_test
    rr_arbiter_reset_pulse_test
    rr_arbiter_max_stall_test
    rr_arbiter_alternating_req_test
}

# Validate test name
set VALID_TEST 0
foreach test $TESTS {
    if {$test == $TEST_NAME} {
        set VALID_TEST 1
        break
    }
}
if {!$VALID_TEST} {
    puts "ERROR: Invalid test name: $TEST_NAME"
    puts "Available tests:"
    foreach test $TESTS {
        puts "  $test"
    }
    exit 1
}

###############################################################################
# Create Project and Compile
###############################################################################

puts "================================================================"
puts "RR Arbiter Verification - Vivado xsim"
puts "Test: $TEST_NAME"
puts "================================================================"

# Create working directory
file mkdir $WORK_DIR
file mkdir $SIM_DIR
cd $WORK_DIR

# Create xsim project
create_project -force $PROJECT_NAME . -part xc7k325tffg900-2

# Add source files
add_files -norecurse $DUT_FILE
add_files -norecurse $IF_FILE
add_files -norecurse $PKG_FILE
add_files -norecurse $TOP_FILE

# Set top module
set_property top $TOP_MODULE [current_fileset]

# Compile with UVM
set_property -name {compile_order} -value {sequential} -objects [get_filesets sources_1]

# Add UVM library
add_files -norecurse -fileset sources_1 $UVM_HOME/uvm_pkg.sv
add_files -norecurse -fileset sources_1 $UVM_HOME/uvm_macros.svh

# Compile options
set_property -name {xvlog.more_options} -value {
    -sv
    -timescale 1ns/1ps
    -d UVM_NO_DEPRECATED
    -d UVM_OBJECT_MUST_HAVE_CONSTRUCTOR
    -l compile.log
} -objects [get_filesets sources_1]

# Elaborate options
set_property -name {xelab.more_options} -value {
    -sv
    -timescale 1ns/1ps
    -debug typical
    -l elaborate.log
    --sv_root .
} -objects [get_filesets sim_1]

# Simulation options
set_property -name {xsim.more_options} -value {
    -testplusarg UVM_VERBOSITY=UVM_MEDIUM
    -testplusarg UVM_TESTNAME=$TEST_NAME
    -testplusarg UVM_SEED=1
    -l simulate.log
    -vcd waves.vcd
    -wdb waves.wdb
} -objects [get_filesets sim_1]

###############################################################################
# Run Compilation
###############################################################################

puts "Compiling..."
launch_runs synth_1 -to_step write_verilog
wait_on_run synth_1

# Actually for simulation, we use launch_simulation
launch_simulation -simset sim_1 -mode batch

# Wait for simulation to complete
wait_on_run [get_runs -filter {name =~ sim_*}]

###############################################################################
# Post-Simulation Analysis
###############################################################################

puts "Simulation complete. Checking results..."

# Check simulation log for errors
set sim_log "simulate.log"
if {[file exists $sim_log]} {
    set error_count [exec grep -c "UVM_ERROR\|UVM_FATAL\|ASSERTION FAILED\|ERROR:" $sim_log]
    set warning_count [exec grep -c "UVM_WARNING\|ASSERTION WARNING" $sim_log]
    puts "Errors: $error_count"
    puts "Warnings: $warning_count"
    if {$error_count > 0} {
        puts "ERRORS DETECTED - Check $sim_log"
        exec grep -n "UVM_ERROR\|UVM_FATAL\|ASSERTION FAILED\|ERROR:" $sim_log
        exit 1
    }
}

# Check coverage (if available)
set cov_report "coverage_report.txt"
if {[file exists $cov_report]} {
    puts "Coverage report available at: $cov_report"
}

puts "================================================================"
puts "SIMULATION PASSED"
puts "================================================================"

exit 0