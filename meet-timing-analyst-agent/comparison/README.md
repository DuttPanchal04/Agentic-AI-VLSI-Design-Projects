# Comparison and Results

This folder summarizes measured results and helps compare designs without confusing timing improvement with timing closure.

- [Original vs first optimized RTL](results_table.md): baseline comparison at 10 ns and tight 4 ns constraints.
- [Autonomous iteration-2 results](autonomous_optimization_results.md): eight independently explored RTL candidates and their lint, simulation, synthesis, area, and STA results.

**Headline:** the original design's 4 ns slack was −1.36 ns. The first optimized RTL reached −1.06 ns; the later best candidate reached −0.22 ns. Timing improved substantially, but no candidate met 4 ns. The detailed reports are the source of truth; all values are tool-derived or explicitly marked derived.