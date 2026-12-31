# User Prompt (summary)

The user requested a complete "Meet the Timing Analyst AI Agent" experiment using the VLSI-agkit repository (KishoreDamam/VLSI-agkit), for a LinkedIn newsletter "The Silicon Diaries."

## Goal

Demonstrate whether an AI agent can generate functionally correct RTL, recognize a tight-timing failure, and improve the implementation using actual timing-analysis feedback — with genuine, reproducible, tool-generated results.

## Required stages (executed in order)

1. Discover & read VLSI-agkit agents/skills/workflows; report findings; update `agent_skill_tracking.md`.
2. Inspect tools & timing libraries; document blockers.
3. Create project under `meet-timing-analyst-agent/`.
4. Generate original 16-bit registered ALU RTL (`rtl/original/alu_original.v`) + `agent_output/rtl_design_rationale.md`.
5. Functional validation: Verilator lint + Icarus testbench (reset, all 8 ops, sequential behavior, latency, reset-during-op, corner cases).
6. Yosys synthesis (`scripts/synthesis.ys`, reports under `reports/synthesis/`).
7. SDC constraints (`constraints/timing.sdc`): baseline 10.0 ns, then tight 4.0 ns.
8. Baseline STA (OpenSTA) → `reports/baseline_timing/`.
9. Tight-constraint STA → identify actual critical path.
10. Timing Analyst Agent diagnosis using real reports → `agent_output/timing_analysis.md`.
11. Optimized RTL (`rtl/optimized/alu_optimized.v`) + `agent_output/optimization_rationale.md` (never overwrite original; preserve interface/reset/latency/function).
12. Re-run lint, simulation, synthesis, STA (same tight constraint) → `reports/optimized_timing/`.
13. Comparison table → `comparison/results_table.md` (measured vs estimated clearly distinguished).
14. README + newsletter summary + screenshots.
15. Final execution summary (25 items, measured vs estimated).

## ALU spec

16-bit A, 16-bit B, 3-bit op, clk, sync active-high reset, 16-bit registered result. Ops: add, sub, and, or, xor, shl, shr, pass A. Two-stage sequential datapath (capture then compute/register). Latency 2 cycles, preserved during optimization.

## Strict rules (honored throughout)

- Never fabricate timing/area/simulation results; no hand-written reports.
- Never overwrite original RTL during optimization.
- Use the same tight constraint for original vs. optimized comparison.
- Open-source tools only (yosys, iverilog, verilator, OpenSTA); no paid EDA/AI APIs.
- No timing Liberty library installed → documented blocker; representative library disclosed.
