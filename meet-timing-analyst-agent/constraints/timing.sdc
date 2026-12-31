###############################################################################
# constraints/timing.sdc — Timing constraints for the 16-bit registered ALU
#
# Clock period is parameterized via CLOCK_PERIOD env var in timing.tcl:
#   tight  = 4.0 ns (250 MHz)   [original-vs-optimized comparison constraint]
#   baseline = 10.0 ns (100 MHz)
#
# Library: scripts/sky130_fd_sc_hd__tt_025C_1v80.lib
#   Genuine SKY130 HD standard-cell timing library, TT corner, 0.25C, 1.80V.
###############################################################################

# Primary clock period (set via CLOCK_PERIOD before sourcing)
create_clock -name clk -period $CLOCK_PERIOD [get_ports clk]

# Clock uncertainty (jitter + margin)
set_clock_uncertainty -setup 0.100 [get_clocks clk]
set_clock_uncertainty -hold   0.050 [get_clocks clk]

# I/O delays relative to clk (system-synchronous).
# clk port itself is excluded from input delays.
set_input_delay  -clock clk -max 0.500 [get_ports {a[*]}]
set_input_delay  -clock clk -min 0.100 [get_ports {a[*]}]
set_input_delay  -clock clk -max 0.500 [get_ports {b[*]}]
set_input_delay  -clock clk -min 0.100 [get_ports {b[*]}]
set_input_delay  -clock clk -max 0.500 [get_ports {op[*]}]
set_input_delay  -clock clk -min 0.100 [get_ports {op[*]}]
set_output_delay -clock clk -max 0.500 [get_ports {result[*]}]
set_output_delay -clock clk -min 0.100 [get_ports {result[*]}]

# No clock groups, false paths, or multicycle paths: single-clock design,
# all paths are synchronous register-to-register (or I/O-to-reg / reg-to-I/O).
