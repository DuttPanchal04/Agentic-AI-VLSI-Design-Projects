# Simulation Outputs

This folder stores the compiled Icarus simulation executables for the original and first optimized ALU testbenches:

- `tb_alu_original`
- `tb_alu_optimized`

These are generated binaries and generally should not be committed to source repositories because they are platform/tool-version dependent. They are retained here as part of the original experiment snapshot. To reproduce, compile the source testbenches from [validation/testbench](../testbench/README.md) using Icarus Verilog; inspect the actual run output rather than treating a binary's presence as proof of a fresh pass.