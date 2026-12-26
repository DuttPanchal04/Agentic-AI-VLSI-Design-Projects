# 🧪 RTL Lint, Compile & Simulation Evidence

This folder contains tool outputs from the recorded RTL quality and functional-check phase.

- [Verilator lint log](verilator/lint.log) — lint-only invocation and output.
- [Icarus compile log](iverilog/compile_final.log) — HDL compile output.
- [Icarus simulation log](iverilog/sim_final.log) — self-checking test results.

## Recorded Status

- Verilator log: 0 errors and 0 warnings reported.
- Icarus compile: completed with a note that `unique/unique0` case qualities are ignored.
- Icarus simulation: log reports all 8 test groups passed.

See [tool execution summary](../reports/tool_execution_summary.md) for commands, environment and interpretation. The logs record one run; re-execute the flow to independently reproduce.
