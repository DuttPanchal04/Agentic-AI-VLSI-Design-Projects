###############################################################################
# scripts/timing.tcl — OpenSTA static timing analysis driver
# (OpenSTA 2.0.17 syntax, genuine SKY130 HD Liberty timing library)
#
# Usage:
#   sta timing.tcl > reports/<dir>/sta_output.log 2>&1
#
# Configuration via environment variables:
#   CLOCK_PERIOD   — clock period in ns (default 4.0 tight, 10.0 baseline)
#   REPORT_DIR     — output directory for reports
#   NETLIST        — gate-level netlist to analyze
#   LIB            — Liberty timing library (default: SKY130 HD TT)
#
# Library: scripts/sky130_fd_sc_hd__tt_025C_1v80.lib
#   Genuine SKY130 HD standard-cell timing library, TT corner, 0.25C, 1.80V.
###############################################################################

# ---- run configuration (override via environment) --------------------------
if {[info exists env(CLOCK_PERIOD)]} {
  set CLOCK_PERIOD $env(CLOCK_PERIOD)
} else {
  set CLOCK_PERIOD 4.0        ;# tight constraint (250 MHz); use 10.0 for baseline
}
if {[info exists env(TOP_MODULE)]} {
  set TOP_MODULE $env(TOP_MODULE)
} else {
  set TOP_MODULE alu_original
}
if {[info exists env(REPORT_DIR)]} {
  set REPORT_DIR $env(REPORT_DIR)
} else {
  set REPORT_DIR reports/optimized_timing
}
if {[info exists env(NETLIST)]} {
  set NETLIST $env(NETLIST)
} else {
  set NETLIST reports/synthesis/alu_original_netlist_mapped.v
}
set LIB   scripts/sky130_fd_sc_hd__tt_025C_1v80.lib
set SDC   constraints/timing.sdc

# --- OpenSTA flow (OpenSTA 2.0.17 syntax) -----------------------------------
read_liberty $LIB
read_verilog $NETLIST
link_design $TOP_MODULE
check_setup
report_clock_properties

# Source SDC (create_clock -period $CLOCK_PERIOD ... + uncertainty + I/O delays)
source $SDC

report_checks
find_timing -full_update

puts "=== OpenSTA STA complete. Period = ${CLOCK_PERIOD} ns ==="
puts "=== Reports written to ${REPORT_DIR} ==="
