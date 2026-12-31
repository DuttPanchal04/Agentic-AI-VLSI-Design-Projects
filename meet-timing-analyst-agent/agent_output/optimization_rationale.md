# Optimization Rationale — 16-bit Registered ALU

## Agent used

`timing-analyst` (`.agent/agents/timing-analyst.md`) — optimization driven by actual OpenSTA reports.

## Optimization trigger

Tight STA (4.0 ns / 250 MHz) on the original design reported **-1.36 ns slack (VIOLATED)**:
- Data arrival time: 5.19 ns
- Data required time: 3.83 ns
- Required combinational delay reduction: 1.36 ns (from 4.87 ns to under 3.51 ns)

Source: `reports/optimized_timing/sta_tight_4ns.log`

## What changed

File: `rtl/optimized/alu_optimized.v` (original `rtl/original/alu_original.v` is preserved unchanged)

### Change 1: Flattened operation pre-computation

**Original:** A single `case` statement computed each operation inline inside the case branches:
```verilog
always @* begin
    compute_next = 0;
    case (op_q)
        OP_ADD:  compute_next = a_q + b_q;   // add computed inside mux tree
        OP_SUB:  compute_next = a_q - b_q;   // sub computed inside mux tree
        ...
    endcase
end
```
Yosys mapped this to a deep mux tree interleaved with arithmetic logic:
`mux2_1 → a211o_1 → a21oi_1 → a221oi_1 → o21ai_0 → ...`

**Optimized:** All operations are pre-computed as separate continuous-assign signals before the mux:
```verilog
assign add_result = a_q + b_q;
assign sub_result = a_q - b_q;
assign and_result = a_q & b_q;
...
always @* begin
    compute_next = 0;
    case (op_q)
        OP_ADD:  compute_next = add_result;   // mux only selects, doesn't compute
        ...
    endcase
end```

### Change 2: Explicit adder/subtractor separation

Add and sub are now independent wire signals, so Yosys/ABC can optimize the carry chain without mux select logic interleaved. The original's deepest cell (nor4_1 at 2.82 ns, part of adder carry) benefits from this separation.

### Change 3: Unchanged elements (preserved per spec)

| Element | Status |
|---|---|
| Module interface (ports, widths) | Unchanged |
| Reset (synchronous, active-high) | Unchanged |
| Pipeline latency (2 register stages, 1-cycle I/O latency) | Unchanged |
| Operation set (8 ops, same opcodes) | Unchanged |
| Default assignment (no latch) | Preserved |

## Why it changed

The OpenSTA critical-path report showed 13 levels of combinational logic between stage-1 and stage-2 registers. The two largest delay contributors were:
1. **nor4_1 (2.82 ns)** — adder carry logic, deepest cell in the path
2. **mux2_1 (0.45 ns)** — operation-selection mux feeding additional logic levels

By pre-computing operations and separating add/sub from the mux, we reduce both the mux depth and the carry-chain depth, targeting a combinational delay under 3.51 ns (required for 4.0 ns period).

## Expected timing improvement

| Metric | Original | Optimized (expected) |
|---|---|---|
| Worst-path combinational delay | 4.87 ns | < 3.51 ns (target) |
| Setup slack at 4.0 ns | -1.36 ns (VIOLATED) | > 0 ns (target: MET) |
| Data arrival time | 5.19 ns | < 3.93 ns (target) |

## Expected area trade-off

Pre-computing all 8 operations in parallel (vs. computing only the selected one) may increase cell count slightly due to replicated arithmetic logic. However, the flattened mux tree may reduce mux cells. Net area change will be confirmed by Yosys `stat` output after re-synthesis.

## Functionality preservation

- Same 8 operations with identical results
- Same pipeline latency (1 cycle)
- Same reset behavior (synchronous active-high, clears all registers)
- Same interface (clk, rst, a[15:0], b[15:0], op[2:0], result[15:0])
- Functional equivalence will be verified by Icarus simulation against the same testbench

## Report references

- `reports/optimized_timing/sta_tight_4ns.log` — tight STA report showing -1.36 ns violation that motivated this optimization
