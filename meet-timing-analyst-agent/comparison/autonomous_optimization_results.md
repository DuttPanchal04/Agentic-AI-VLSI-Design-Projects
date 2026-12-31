# Autonomous Optimization Results — Meet the Timing Analyst AI Agent (Iteration 2)

**Source of truth:** every number below is copied verbatim from actual tool output (Verilator lint, Icarus Verilog simulation, Yosys synthesis, OpenSTA static timing analysis). No timing, area, or simulation number was estimated or fabricated.

## Experiment scope

- **Design:** 16-bit registered ALU, 2-stage pipeline (input capture regs + compute/output reg), 1-cycle input-to-output latency, synchronous active-high reset, ops: add/sub/and/or/xor/shl/shr/pass A, `op[2:0]`.
- **Target clock:** 4.0 ns (250 MHz), tight constraint inherited from prior iteration.
- **Constraint:** `create_clock -name clk -period 4.0 ns`; setup uncertainty 0.10 ns; hold uncertainty 0.05 ns; I/O delays on `a`, `b`, `op`, `result` (clk excluded). Constraint file was NOT modified during this iteration.
- **Flow (per candidate):** Verilator lint `-Wall` → Icarus Verilog functional sim (`-g2005-sv`) → Yosys synthesis (`synth` → `dfflibmap -liberty` → `abc -liberty`) → OpenSTA `check_setup` / `report_checks` on the mapped netlist against `scripts/sky130_fd_sc_hd__tt_025C_1v80.lib` (SKY130 HD, TT, 0.25C, 1.80 V).
- **Limit:** 8 RTL optimization iterations (max reached).
- **Rules followed:** interface/signal names/widths and opcode definitions preserved; testbench not modified to hide failures; no timing exceptions introduced; all results are genuine tool output.

## Iteration table (all results from actual tool logs)

| # | Candidate | RTL strategy | Slack @ 4 ns | Data arrival | Required time | Cells | Chip area | Lint (Verilator -Wall) | Sim (Icarus) | Closure @ 4 ns |
|---|-----------|--------------|-------------|--------------|---------------|-------|-----------|------------------------|--------------|----------------|
| — | Original (`rtl/original/alu_original.v`) | Baseline single case | −1.36 ns | 5.19 ns | 3.83 ns | 535 | 3827.42 | Clean | PASS (15/15) | No |
| — | Previous optimized (`rtl/optimized/alu_optimized.v`) | Pre-compute all ops + flattened mux | −1.06 ns | 4.84 ns | 3.78 ns | 532 | 3862.45 | Clean | PASS (15/15) | No |
| 1 | `alu_candidate_1.v` | Pre-compute all 8 ops + explicit balanced barrel shifter (`b_q[3:0]`) | −0.47 ns | 4.30 ns | 3.83 ns | 535 | 3854.95 | Clean | PASS | No |
| 2 | `alu_candidate_2.v` | Plain case statement, shifts `b_q[3:0]` | −1.04 ns | 4.87 ns | 3.83 ns | 533 | 3787.38 | Clean | PASS | No |
| 3 | `alu_candidate_3.v` | Pre-compute 2 shifts; nested case (`op_q[2:1]` outer, `op_q[0]` inner); `b_q[3:0]` | −0.40 ns | 4.17 ns | 3.78 ns | 527 | 3758.60 | Clean | PASS | No |
| 4 | `alu_candidate_4.v` | Explicit balanced barrel shifter + case statement (non-shift ops inline) | −0.83 ns | 4.61 ns | 3.78 ns | 514 | 3633.48 | Clean | PASS | No |
| 5 | `alu_candidate_5.v` | Carry-select adder (two 8-bit halves, parallel carry-in mux); nested case | −0.82 ns | 4.65 ns | 3.84 ns | 570 | 4086.42 | Clean | PASS | No |
| 6 | `alu_candidate_6.v` | Pre-compute 2 shifts; nested case; full 16-bit `b_q` for shifts | **−0.22 ns** | **4.00 ns** | 3.78 ns | 550 | 3894.99 | Clean | PASS | No |
| 7 | `alu_candidate_7.v` | Flat case statement; pre-compute 2 shifts; full 16-bit `b_q` | −1.36 ns | 5.19 ns | 3.83 ns | 535 | 3827.42 | Clean | PASS | No |
| 8 | `alu_candidate_8.v` | Nested case; shifts inline (no pre-computed wires); full 16-bit `b_q` | **−0.22 ns** | **4.00 ns** | 3.78 ns | 550 | 3894.99 | Clean | PASS | No |

**Best result:** Candidates 6 and 8 tie at **−0.22 ns slack** (data arrival 4.00 ns vs required 3.78 ns). Both map to identical netlists (550 cells, 3894.99 µm², same critical-path cell chain). Candidate 6 is the first to reach this result and is the designated best-performing valid candidate.

## Per-candidate STA worst-slack summary (from `reports/iteration_2/candidate_N_sta.log`)

| Candidate | Slack | Arrival | Required | Status |
|-----------|-------|---------|----------|--------|
| 1 | −0.47 ns | 4.30 ns | 3.83 ns | Violated |
| 2 | −1.04 ns | 4.87 ns | 3.83 ns | Violated |
| 3 | −0.40 ns | 4.17 ns | 3.78 ns | Violated |
| 4 | −0.83 ns | 4.61 ns | 3.78 ns | Violated |
| 5 | −0.82 ns | 4.65 ns | 3.84 ns | Violated |
| 6 | −0.22 ns | 4.00 ns | 3.78 ns | Violated (best) |
| 7 | −1.36 ns | 5.19 ns | 3.83 ns | Violated |
| 8 | −0.22 ns | 4.00 ns | 3.78 ns | Violated (tie best) |

## Summary statistics

- Iterations executed: 8 (of 8 allowed)
- Candidates evaluated: 8
- Candidates passing lint: 8/8
- Candidates passing functional simulation: 8/8
- Candidates meeting timing at 4 ns: 0/8
- Best slack achieved: −0.22 ns (candidate 6, tied by candidate 8)
- Best arrival time achieved: 4.00 ns (required 3.78 ns; gap 0.22 ns)
- Original slack @ 4 ns: −1.36 ns → best slack −0.22 ns: **violation reduced by 1.14 ns (~84% of original violation recovered)**
- Area (best candidate vs original): 3827.42 → 3894.99 µm² (+67.57 µm², +1.8%); cell count 535 → 550
- Timing closure @ 4 ns: **NOT achieved**; remaining violation 0.22 ns

## Verification artifacts

- RTL: `rtl/iteration_2/alu_candidate_{1..8}.v`
- Logs: `reports/iteration_2/candidate_{1..8}_{lint,sim,synth,sta}.log`
- Netlists: `reports/iteration_2/candidate_{1..8}_netlist_mapped.v`
- Prior comparison: `comparison/results_table.md` (original vs previous optimized)
