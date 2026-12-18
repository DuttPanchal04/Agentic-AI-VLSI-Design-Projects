# RTL Design Directory

## Overview
Contains the synthesizable SystemVerilog RTL for the **2-Client Round-Robin Request Arbiter with Backpressure Support**.

## Files

| File | Description |
|------|-------------|
| `rtl/rr_arbiter.sv` | **Final RTL** — Synthesizable, lint-clean, with inline SVA |
| `original/rr_arbiter.sv` | Original version (identical, kept for reference) |

---

## Module Interface

```systemverilog
module rr_arbiter #(
    parameter int NUM_CLIENTS = 2
) (
    input  logic              clk,            // Rising-edge clock
    input  logic              rst_n,          // Active-low async reset
    input  logic [NUM_CLIENTS-1:0] req_i,     // Request from clients
    input  logic                     grant_ready_i, // Downstream ready
    output logic                     grant_valid_o, // Grant valid
    output logic [NUM_CLIENTS-1:0]   grant_o      // Grant (one-hot)
);
```

### Signal Descriptions

| Signal | Direction | Width | Description |
|--------|-----------|-------|-------------|
| `clk` | Input | 1 | Rising-edge clock |
| `rst_n` | Input | 1 | Active-low asynchronous reset |
| `req_i` | Input | 2 | Request from client 0 (`req_i[0]`) and client 1 (`req_i[1]`) |
| `grant_ready_i` | Input | 1 | Downstream consumer ready (backpressure) |
| `grant_valid_o` | Output | 1 | Asserted when grant is being offered |
| `grant_o` | Output | 2 | One-hot grant: `2'b01` = client 0, `2'b10` = client 1 |

---

## Architecture Summary

### FSM States (3 states, one-hot encoded)
| State | Encoding | Description |
|-------|----------|-------------|
| `IDLE` | `2'b00` | No active grant, waiting for requests |
| `GRANT_0` | `2'b01` | Granting client 0, waiting for `grant_ready` |
| `GRANT_1` | `2'b10` | Granting client 1, waiting for `grant_ready` |

### Key Design Decisions
1. **Three-process FSM** (per `fsm-design` skill):
   - Process 1: Sequential registers (state, rr_ptr, grant, grant_valid, req_reg)
   - Process 2: Combinational next-state logic with default assignments
   - Process 3: Registered outputs (clean timing, 1-cycle latency)

2. **Round-Robin Pointer** (`rr_ptr`):
   - Single bit: `0` = client 0 priority, `1` = client 1 priority
   - Advances **only** on accepted transaction (`grant_valid && grant_ready`)

3. **Request Registration** (`req_reg`):
   - Captures `req_i` **every cycle** (including during stall)
   - Ensures new requests during backpressure are recorded for next arbitration

4. **Backpressure Handling**:
   - FSM remains in `GRANT_0`/`GRANT_1` while `grant_ready_i == 0`
   - `grant` and `grant_valid` held asserted until accepted
   - `rr_ptr` does **not** advance until acceptance

5. **Reset Strategy**:
   - Active-low async reset on all registers
   - Clears state → `IDLE`, `rr_ptr` → `0`, `grant` → `0`, `grant_valid` → `0`

---

## Coding Style Compliance

| Rule (per `clean-rtl` / `systemverilog-coding`) | Implementation |
|--------------------------------------------------|----------------|
| `default_nettype none` | File header + footer |
| Port naming convention | `*_i` inputs, `*_o` outputs |
| Port ordering | clk, rst_n, ctrl in, data in, ctrl out, data out |
| `logic` everywhere | No `reg`/`wire` |
| `always_ff` / `always_comb` | Exclusive use |
| Default assignments | Before `unique case` |
| No magic numbers | Localparams for states, grants, widths |
| Parameter validation | `initial assert (NUM_CLIENTS == 2)` |
| Inline SVA | `translate_off`/`translate_on` block |

---

## Inline Assertions (Synthesis Excluded)

| Assertion | Check |
|-----------|-------|
| `grant_valid → $onehot(grant)` | One-hot grant when valid |
| `grant_ready && !grant_valid` | Warning: ready without valid |
| `grant_valid && grant_ready → rr_ptr toggles` | RR pointer advances on accept |
| `!$isunknown(grant)` / `!$isunknown(grant_valid)` | No X on outputs |
| `state_reg ∈ {IDLE, GRANT_0, GRANT_1}` | Legal state always |

---

## Timing Characteristics

| Metric | Value |
|--------|-------|
| **Latency** | 1 cycle (request → grant) |
| **Registers** | ~9 FFs (3 state + 1 rr_ptr + 2 grant + 1 grant_valid + 2 req_reg) |
| **Critical Path** | Next-state logic (~3-4 LUT levels) |
| **Max Frequency** | >500 MHz (typical modern FPGA) |
| **Clock Domain** | Single (`clk`) |
| **Reset Domain** | Single async active-low (`rst_n`) |

---

## Verification Integration

The RTL includes **interface-compatible** signal names for UVM testbench connection:
- Connects directly to `rr_arbiter_if.dut_port` modport
- All SVA assertions in interface (not RTL) for simulation/formal reuse

---

## Related Documentation

- [Architecture Notes](../docs/architecture/architecture_notes.md) — Block diagram, FSM diagram, design rationale
- [Design Specification](../docs/problem_statement/design_specification.md) — Complete behavioral requirements
- [RTL Agent Reasoning](../agent_outputs/rtl_agent/design_reasoning.md) — AI agent's design decisions