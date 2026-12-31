# ALU Testbench Sources

- [tb_alu_original.v](tb_alu_original.v) tests the original RTL.
- [tb_alu_optimized.v](tb_alu_optimized.v) tests the first optimized RTL.

The recorded test suite covers reset, ALU operations, sequential behavior, output latency, and selected corner cases. Both runs recorded 15 checks and 0 errors. Use the same testbench contract for future candidate validation; do not weaken tests to make a candidate pass.