# RTL Design Rationale — Original 16-bit Registered ALU

## Agent used

`rtl-designer` (`.agent/agents/rtl-designer.md`) — skills applied: `clean-rtl`, `systemverilog-coding`, `fsm-design` (not needed, no FSM), `axi-protocols` (not needed, no bus).

## Source of specification

`problem_statement.md` — 16-bit operands A/B, 3-bit opcode, clk, synchronous active-high reset, 16-bit registered result, 8 operations, two-stage sequential datapath, 2 register stages, latency preserved during optimization.

## RTL architecture

File: `rtl/original/alu_original.v`

Two register stages separated by a single combinational ALU compute block:

| Stage | Registers | Function |
|---|---|---|
| Stage 1 (input capture) | `a_q`, `b_q`, `op_q` | Sample A, B, opcode on `posedge clk` when not in reset |
| Stage 2 (compute + output) | `result` | Combinational `compute_next = f(a_q, b_q, op_q)` captured into `result` on `posedge clk` |

Data flow: `a/b/op` → [stage-1 regs] → `a_q/b_q/op_q` → [combinational mux/ALU] → `compute_next` → [stage-2 output reg] → `result`.

Pipeline latency: a value applied at cycle N appears at `result` at cycle N+1 (1-cycle input-to-output latency, traversing 2 register stages). Latency is documented and preserved during optimization.

## Operation decoding

A `unique case` on `op_q` with a default assignment of `compute_next = '0` (prevents latches, per `clean-rtl` / `systemverilog-coding`). Operations: ADD, SUB, AND, OR, XOR, SHL, SHR, PASS A.

## Coding standards applied (clean-rtl + systemverilog-coding)

- `logic` type everywhere; no `reg`/`wire`; `` `default_nettype none ``
- `always_ff` + non-blocking (`<=`) for all sequential logic
- `always_comb` + default assignment for combinational logic (no latch)
- One clock per block; reset all registers in the reset branch
- Synchronous active-high reset (per spec; deviates from clean-rtl's default async active-low preference because the spec mandates sync active-high)
- Named `localparam` opcodes (no magic numbers)
- Module header with Description block

## Likely timing-critical combinational paths (pre-STA, code inspection only)

The register-to-register cone that OpenSTA will time is:

```
stage-1 regs (a_q, b_q, op_q) [Q pins]
   -> combinational ALU + operation mux (compute_next)
   -> stage-2 output register (result) [D pin]
```

The deepest sub-paths expected inside the combinational cone:
- 16-bit adder/subtractor (ripple/carry-chain depending on synthesis)
- 16-bit wide 8:1 operation mux (select driven by op_q)
- Shifter (`a_q << b_q`, `a_q >> b_q`) — shift amount decode + mux tree

No timing numbers are claimed at this stage; these are structural hypotheses to be confirmed (or refuted) by actual OpenSTA reports in the timing stage.

## What is intentionally NOT in this design

- No extra pipeline stages (latency contract)
- No multicycle constraints or false paths to hide timing
- No FSM, no handshake, no bus interface (kept manageable per spec)
- No asynchronous reset (spec mandates synchronous active-high)

## Deliverables

- `rtl/original/alu_original.v` — preserved for the whole experiment (never overwritten during optimization)
- `agent_output/rtl_design_rationale.md` (this file)
