# RTL Design Versions

This directory keeps the design history traceable rather than overwriting the baseline.

- [Original](original/alu_original.v): initial 16-bit registered ALU.
- [First optimized RTL](optimized/alu_optimized.v): the first report-driven restructuring, compared against the original in [results table](../comparison/results_table.md).
- [Iteration-2 candidates](iteration_2/): eight alternative RTL implementations tested independently against the fixed 4 ns constraint. Candidate 6 is the best measured candidate; candidate 8 maps to the same netlist/result.

The original is preserved as the reference. Candidate files are experiments—not all are recommended final designs. Each candidate's evidence is in [reports/iteration_2](../reports/iteration_2/README.md).