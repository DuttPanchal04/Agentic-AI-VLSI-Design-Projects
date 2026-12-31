# Agent Outputs

This folder contains the Timing Analyst Agent's written engineering reasoning across the experiment.

- [RTL design rationale](rtl_design_rationale.md): how the initial ALU RTL was derived from the specification.
- [Timing analysis](timing_analysis.md): diagnosis of the actual OpenSTA critical path and the initial 4 ns violation.
- [Optimization rationale](optimization_rationale.md): the initial RTL restructuring and its expected/measured trade-offs.

These documents are agent-authored analysis, not signoff. Always cross-check claims against the original RTL, SDC, mapped netlists, and raw tool logs. Iteration-2 candidate findings are documented separately in [autonomous optimization results](../comparison/autonomous_optimization_results.md).