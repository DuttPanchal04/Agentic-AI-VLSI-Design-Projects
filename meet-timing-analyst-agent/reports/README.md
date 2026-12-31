# Raw EDA Reports and Generated Artifacts

This folder stores the execution evidence for validation, synthesis, and static timing analysis.

- `baseline_timing/`: OpenSTA at the relaxed 10 ns period.
- `optimized_timing/`: first original/optimized comparison at 4 ns, including the −1.36 ns original and −1.06 ns optimized slack.
- `synthesis/`: Yosys logs and mapped netlists for original and first optimized RTL.
- `iteration_2/`: per-candidate lint, simulation, synthesis, mapped netlist, and OpenSTA outputs for eight later candidates.

The `candidate_N_tb` files are compiled simulation artifacts; corresponding `.v` files are testbench sources. Empty lint logs may indicate clean exit with output redirected, so consult the run summary and exit status when available. Logs contain warnings about missing I/O timing constraints/unconstrained endpoints; do not describe this flow as fully constrained signoff.