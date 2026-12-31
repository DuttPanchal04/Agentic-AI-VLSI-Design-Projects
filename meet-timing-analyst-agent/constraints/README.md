# Timing Constraints (SDC)

[timing.sdc](timing.sdc) defines the clock and system-synchronous input/output delays used by OpenSTA.

- Tight clock target: 4.0 ns (250 MHz)
- Relaxed baseline: 10.0 ns (100 MHz), supplied through the `CLOCK_PERIOD` variable in [timing.tcl](../scripts/timing.tcl)
- Setup uncertainty: 0.10 ns
- Hold uncertainty: 0.05 ns
- Input and output delays are specified for ALU ports.

The same 4 ns constraint is held constant for original and optimized candidate comparisons. No false-path or multicycle exceptions were introduced to hide violations. OpenSTA logs still flag some unconstrained endpoints/ports; see [limitations](../docs/autonomous_optimization_final_report.md).