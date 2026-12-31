# Functional Validation

This directory contains independent Icarus Verilog testbenches and captured simulation outputs for the original and first optimized ALU RTL.

- [Testbench sources](testbench/README.md)
- [Compiled/run outputs](results/README.md)

Recorded runs report 15 checks and zero errors for both RTL versions. Verilator lint is separately captured in screenshots/iteration logs. Simulation establishes the checks covered by this testbench; it is not formal equivalence or exhaustive verification of every possible input sequence.