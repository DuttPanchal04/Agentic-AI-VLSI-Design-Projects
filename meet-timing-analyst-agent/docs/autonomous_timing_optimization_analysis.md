# Autonomous Timing Optimization Analysis — Iteration 2 (Meet the Timing Analyst AI Agent)

**Date:** 2026-12-30  
**Design:** 16-bit registered ALU (`rtl/iteration_2/alu_candidate_*.v`)  
**Target:** 4.0 ns clock (250 MHz), SKY130 HD TT 0.25C 1.80 V  
**Status:** Timing closure NOT achieved; best slack −0.22 ns (remaining violation 0.22 ns)

## 1. Method

The agent operated autonomously for 8 iterations without being given optimization techniques or hints. Each iteration:
1. Analyzed the previous OpenSTA worst-slack report to identify the remaining timing problem.
2. Proposed an independent RTL modification (preserving interface, opcodes, reset behavior, pipeline latency, and clocking).
3. Ran the full EDA flow: Verilator lint (`-Wall`, warnings as errors) → Icarus Verilog functional simulation → Yosys synthesis (`synth` → `dfflibmap -liberty` → `abc -liberty` → mapped Verilog netlist) → OpenSTA STA (`check_setup`, `report_checks`, `find_timing -full_update`).
4. Compared slack/arrival against the best-so-far and decided whether to continue.

No timing constraint was modified, no timing exceptions were introduced, no testbench was changed to hide failures, and all numbers are genuine tool output.

## 2. Root cause diagnosed from STA reports

The dominant timing limiter was **not** pure combinational depth between pipeline registers — it was the **register Q (clock-to-output) delay**:

| Design | Register Q delay (worst path) | Post-register logic to D | Data arrival |
|--------|------------------------------|--------------------------|--------------|
| Original | 0.32 ns | ~4.87 ns | 5.19 ns |
| Candidates 1–5 | ~1.27–1.31 ns | ~2.8–3.4 ns | 4.17–4.87 ns |
| Candidates 6/8 | 0.92 ns | ~3.08 ns | 4.00 ns |

At 4.0 ns period: required time = 4.00 − 0.10 (uncertainty) − 0.12 (library setup) = **3.78 ns**.  
Budget for (Q + logic) = 3.78 ns. With Q ≈ 0.92 ns in the best candidates, only ~2.86 ns remains for logic — and the mapped post-register chain (clkinv → a221oi → nor3 → o311ai → a311o → a311oi → o311a → o311ai → a31oi → or3 → nand3 → a31oi) consumes ~3.08 ns, arriving at 4.00 ns.

The ABC technology mapper, driven by the RTL structure, maps the pipeline registers with varying output drive/load; RTL restructuring changed which FF drives the worst path, moving Q between 0.92 ns and 1.31 ns across candidates. This is why pre-computation and flattening helped up to a point but plateaued: once Q is minimized (~0.92 ns), the residual ~0.22 ns gap cannot be closed by pure combinational restructuring at this clock period without:
- an additional pipeline stage (breaking the FF-to-FF path), or
- cell sizing / drive strength changes, or
- relaxing the clock period toward ~4.3–4.5 ns.

## 3. Candidate-by-candidate analysis

| # | Strategy | Slack | Arrival | Required | Cells | Area | Outcome |
|---|----------|-------|---------|----------|-------|------|---------|
| 1 | Pre-compute all 8 ops + explicit balanced barrel shifter (`b_q[3:0]`) | −0.47 | 4.30 | 3.83 | 535 | 3854.95 | Best so far at the time; critical path: chain of 5 × `a311o` (~1.72 ns) |
| 2 | Plain case statement, shifts `b_q[3:0]` | −1.04 | 4.87 | 3.83 | 533 | 3787.38 | Regression — deeper logic, arrival 4.87 ns |
| 3 | Pre-compute 2 shifts; nested case (`op_q[2:1]` outer, `op_q[0]` inner); `b_q[3:0]` | −0.40 | 4.17 | 3.78 | 527 | 3758.60 | Best before candidate 6; Q delay 1.31 ns |
| 4 | Explicit barrel shifter + inline case (non-shift ops inline) | −0.83 | 4.61 | 3.78 | 514 | 3633.48 | Smallest area but slowest logic of the pre-compute family |
| 5 | Carry-select adder (two 8-bit halves, parallel carry-in mux); nested case | −0.82 | 4.65 | 3.84 | 570 | 4086.42 | Carry-select made logic deeper; worst area; not beneficial here |
| 6 | Pre-compute 2 shifts; nested case; full 16-bit `b_q` for shifts | **−0.22** | **4.00** | 3.78 | 550 | 3894.99 | **Best overall.** Q delay reduced to 0.92 ns (copy-paste bug fixed: `shr_l2` references `shr_l1`, not `shl_l1`) |
| 7 | Flat case statement; pre-compute 2 shifts; full 16-bit `b_q` | −1.36 | 5.19 | 3.83 | 535 | 3827.42 | Mapped identically to original — flat case defeated the restructuring |
| 8 | Nested case; shifts inline (no pre-computed wires); full 16-bit `b_q` | **−0.22** | **4.00** | 3.78 | 550 | 3894.99 | Ties candidate 6; identical mapped netlist |

**Candidate 6 vs candidate 8:** identical slack (−0.22 ns), identical arrival (4.00 ns), identical required time (3.78 ns), identical cell count (550) and area (3894.99 µm²), identical critical-path cell chain (`clkinv → a221oi → nor3 → o311ai → a311o → a311oi → o311a → o311ai → a31oi → or3 → nand3 → a31oi`), identical register Q delay (0.92 ns). ABC mapped both to the same netlist, confirming the RTL difference (pre-computed wires vs inline shifts) is absorbed by logic optimization. Candidate 6 is designated best as the first to reach this result.

## 4. Why closure was not achieved

- **Setup slack equation:** slack = 4.00 − 0.10 − 0.12 − Q − T_logic = 3.78 − Q − T_logic. Best case: 3.78 − 0.92 − 3.08 = −0.22 ns.
- **Residual gap:** 0.22 ns. All 8 candidates violate setup; none meet `slack ≥ 0`.
- **Diminishing returns:** candidate 6 recovered ~84% of the original −1.36 ns violation (−1.36 → −0.22). The remaining 0.22 ns is smaller than one gate delay of the slowest cells on the path (~0.35–0.41 ns for `o311a`/`o311ai`), so no single-cell restructuring within this 2-stage pipeline can close it.
- **What would close it (not tried, outside this experiment's scope):** register retiming / extra pipeline stage (converting to 3-stage), cell upsizing on the worst-path cells, clock period relaxation to ~4.3–4.5 ns, or multi-Vt library cells.

## 5. Constraints and design-spec compliance

- Interface, signal names/widths, opcode definitions: preserved in all candidates.
- Synchronous active-high reset: preserved.
- 2-stage pipeline, 1-cycle latency: preserved.
- Timing constraint file (`constraints/timing.sdc`): unmodified; no `set_max_delay`, `false path`, or `multicycle_path` exceptions added.
- Testbench: unmodified; all candidates pass functional simulation (15 checks, 0 errors).
- Verilator lint `-Wall`: clean on all 8 candidates (exit 0).
- All results from genuine tool output; nothing estimated or fabricated.

## 6. Files

- RTL: `rtl/iteration_2/alu_candidate_{1..8}.v` (best: `alu_candidate_6.v`, tied by `alu_candidate_8.v`)
- Logs: `reports/iteration_2/candidate_{1..8}_{lint,sim,synth,sta}.log`
- Netlists: `reports/iteration_2/candidate_{1..8}_netlist_mapped.v`
- Results table: `comparison/autonomous_optimization_results.md`
- Prior iteration comparison: `comparison/results_table.md`
