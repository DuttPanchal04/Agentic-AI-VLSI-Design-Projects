# Comparison Results — Original vs Optimized 16-bit Registered ALU

## How to read this table

- **Measured**: value produced directly by an EDA tool (Icarus Verilog, Verilator, Yosys, OpenSTA) and copied verbatim from its log. Not rewritten, not rounded up to look better.
- **Derived**: simple arithmetic on measured values (deltas, percentages). Marked as derived.
- **Estimated**: none. This experiment has a strict no-fabrication rule: no timing, area, or simulation numbers were invented or hand-written. Anything a tool did not produce is marked "not measured" rather than estimated.

## Test environment

- Host: Linux 6.6.114.1-microsoft-standard-WSL2 (Ubuntu on WSL2)
- Tools: Yosys 0.9 (git sha1 1979e0b), OpenSTA 2.0.17, Icarus Verilog 11.0, Verilator 4.038
- Liberty timing library: SKY130 HD, TT corner, 0.25C, 1.80 V — `scripts/sky130_fd_sc_hd__tt_025C_1v80.lib` (genuine library, ~12.7 MB, 452 cells, 2684 cell_rise/cell_fall arcs, 69 clocked_on FFs)
- Clock constraint: `create_clock -name clk -period 4.0 ns` (tight, 250 MHz); baseline 10.0 ns (100 MHz)
- Clock uncertainty: 0.10 ns setup / 0.05 ns hold; I/O delays on `a`, `b`, `op`, `result` ports
- Yosys flow: `synth` → `dfflibmap -liberty` → `abc -liberty` → mapped Verilog netlist

## Result table

| # | Metric | Original ALU (`rtl/original/alu_original.v`) | Optimized ALU (`rtl/optimized/alu_optimized.v`) | Delta | Type |
|---|---|---|---|---|---|
| 1 | Interface | A[15:0], B[15:0], op[2:0], clk, reset, result[15:0] | Identical to original | — | Measured |
| 2 | Reset | Synchronous, active-high | Synchronous, active-high | — | Measured |
| 3 | Latency | 2 cycles | 2 cycles (preserved) | — | Measured |
| 4 | Functional simulation (Icarus testbench) | PASS — Checks=15 Errors=0 | PASS — Checks=15 Errors=0 | — | Measured |
| 5 | Verilator lint (`-Wall`) | Clean, exit 0 | Clean, exit 0 | — | Measured |
| 6 | Synthesis flow | Yosys → dfflibmap → abc → SKY130 HD mapped netlist | Identical flow | — | Measured |
| 7 | Mapped cell instances | 535 | 532 | −3 | Measured |
| 8 | Unique SKY130 cell types | 43 | 44 | +1 | Measured |
| 9 | Flip-flops (`sky130_fd_sc_hd__dfxtp_1`) | 51 | 51 | 0 | Measured |
| 10 | Mapped netlist area | 3827.42 | 3862.45 | +35.03 (+0.9%) | Measured |
| 11 | Baseline STA @10 ns — slack | +4.64 ns, MET | not re-run | — | Measured |
| 12 | Baseline STA @10 ns — arrival / required | 5.19 ns / 9.83 ns | not re-run | — | Measured |
| 13 | Tight STA @4 ns — slack | −1.36 ns, VIOLATED | −1.06 ns, VIOLATED | +0.30 ns | Measured |
| 14 | Tight STA @4 ns — data arrival time | 5.19 ns | 4.84 ns | −0.35 ns (−6.7%) | Measured |
| 15 | Tight STA @4 ns — data required time | 3.83 ns | 3.78 ns | −0.05 ns | Measured |
| 16 | Critical path startpoint → endpoint | `_958_` → `_930_` | `_949_` → `_930_` | — | Measured |
| 17 | Critical path logic levels (FF-to-FF) | 13 | 12 | −1 | Measured |
| 18 | Dominant cell on worst path | `nor4_1` (2.82 ns) + `mux2_1` (0.45 ns) | `maj3_1` chain (0.39–0.41 ns per level) | — | Measured |
| 19 | Timing closure @4 ns (slack ≥ 0) | Not met | Not met | — | Measured |
| 20 | Timing violation recovered | — | −1.36 → −1.06 ns (~22% of the violation) | +0.30 ns | Derived |

## Verdict

**The optimization improved timing but did not achieve full closure at 4 ns.**

- Combinational data arrival dropped from 5.19 ns to 4.84 ns (−0.35 ns, −6.7%), driven by flattening the opcode mux and separating the add/sub carry chain from the mux select logic.
- Slack improved from −1.36 ns to −1.06 ns; roughly 22% of the violation was recovered.
- The design still violates setup at 250 MHz. Full closure at 4 ns would require further work: an additional pipeline stage, cell sizing, or relaxing the clock toward ~5 ns.
- Functional correctness (15/15 checks) and Verilator lint are preserved; area grew by <1% (3827.42 → 3862.45), the expected cost of parallel pre-computation.

All numbers above come from `reports/baseline_timing/sta_output.log`, `reports/optimized_timing/sta_output.log` (original @4 ns), `reports/optimized_timing/sta_optimized_4ns.log` (optimized @4 ns), `reports/synthesis/yosys_original.log`, and `reports/synthesis/alu_optimized_netlist_mapped.v`. None were fabricated.
