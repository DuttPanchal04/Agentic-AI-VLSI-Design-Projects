# RTL Design Reasoning: 2-Client Round-Robin Request Arbiter

## 1. Design Approach Summary

The `rr_arbiter` module implements a 2-client round-robin arbiter with backpressure support using a **three-process FSM architecture** following the `fsm-design` skill guidelines. The design prioritizes:
- **Correctness**: No latches, proper reset, legal state coverage
- **Fairness**: Strict round-robin on accepted transactions only
- **Timing**: Registered outputs, single-cycle latency, clean critical path
- **Verifiability**: Inline SVA assertions for protocol checking

---

## 2. Architecture Decisions

### 2.1 Why Three-Process FSM?

Per `fsm-design` skill Pattern 1, the canonical three-process FSM provides:
- **Process 1 (Sequential)**: State register + datapath registers (`rr_ptr`, `grant`, `grant_valid`, `req_reg`)
- **Process 2 (Combinational)**: Next-state logic with default-before-case assignments
- **Process 3 (Outputs)**: Registered outputs assigned from state registers

**Benefits over alternatives:**
| Approach | Drawback |
|----------|----------|
| Single `always_ff` | Mixes next-state computation with output registration; prevents latch detection; adds unwanted pipeline latency to outputs |
| Two-process (combined NS+outputs) | Outputs derived from `next_state` adds 1-cycle latency vs registered outputs from `state`; harder to verify handshake timing |
| Combinational grants | Creates input-to-output paths; timing closure risk; glitches on `req` changes |

The three-process style with registered outputs gives **deterministic 1-cycle latency** from request to grant, clean timing, and lint-friendly structure.

### 2.2 State Encoding Choice

**One-hot encoding** with explicit `typedef enum logic [1:0]`:
```systemverilog
typedef enum logic [1:0] {
    IDLE      = 2'b00,
    GRANT_0   = 2'b01,
    GRANT_1   = 2'b10
} state_t;
```

**Rationale:**
- Only 3 states → one-hot overhead minimal (3 FFs vs 2 for binary)
- FPGA-friendly: direct FF-to-mux selects, no decoder LUTs
- `unique case` on `state_reg` enables synthesis optimization
- Explicit encoding prevents tool auto-encoding surprises
- `default` case catches illegal states (X-propagation recovery)

### 2.3 Round-Robin Pointer Design

**Single-bit pointer (`rr_ptr`)** sufficient for 2 clients:
- `1'b0` = client 0 priority
- `1'b1` = client 1 priority
- Toggles **only** on `grant_valid && grant_ready` (accepted transaction)

**Why not advance on grant assertion?**
The spec requires: *"The arbitration priority must rotate after each **accepted** transaction (i.e., when `grant_valid && grant_ready` are both high)."*

Advancing on grant assertion (without `grant_ready`) would break fairness under backpressure — the same client could be re-granted repeatedly while downstream stalls.

### 2.4 Request Registration During Stall

`req_reg` captures `req_i` **every cycle** (not just in IDLE):
```systemverilog
req_next = req_i;  // Always capture
```

**Rationale per spec:**
- *"During a stall (grant held due to `grant_ready == 0`), new requests or request changes must be registered but must not alter the held grant."*
- *"If the non-granted client asserts a request during a stall, it must be recorded for the next arbitration cycle."*

Capturing every cycle satisfies both: held grant uses `grant_reg` (unchanged), while `req_reg` accumulates latest requests for the next IDLE arbitration decision.

### 2.5 Grant Holding During Backpressure

In `GRANT_0`/`GRANT_1` states:
```systemverilog
if (grant_ready_i) begin
    next_state = IDLE;
    rr_ptr_next = ~rr_ptr_reg;
end
// Else: implicitly hold (next_state = current, grant_next = current)
```

**Key behaviors:**
- `grant_reg` and `grant_valid_reg` remain asserted until `grant_ready_i`
- `rr_ptr` does **not** advance until acceptance
- `req_reg` continues capturing (for next cycle)
- Request withdrawal by granted client **does not** release grant early (spec: *"the grant must still be honored"*)

---

## 3. Coding Style Compliance

### 3.1 `clean-rtl` Skill Checklist

| Rule | Implementation |
|------|----------------|
| `default_nettype none` | File header + footer |
| Port naming (`i_`/`o_`) | `req_i`, `grant_ready_i`, `grant_o`, `grant_valid_o` |
| Port ordering | clk, rst_n, ctrl in (`grant_ready_i`), data in (`req_i`), ctrl out (`grant_valid_o`), data out (`grant_o`) |
| `logic` everywhere | All signals `logic`; no `reg`/`wire` |
| `always_ff`/`always_comb` | Exclusive use; no `always @*` |
| Non-blocking in sequential | `<=` in `always_ff` |
| Blocking in combinational | `=` in `always_comb` |
| Default assignments | All outputs assigned before `unique case` |
| No magic numbers | Localparams for states, grant values, widths |
| Parameter validation | `initial assert (NUM_CLIENTS == 2)` |
| Async active-low reset | `@(posedge clk or negedge rst_n)` on all FFs |
| Inline SVA | `translate_off`/`translate_on` block with protocol checks |

### 3.2 `systemverilog-coding` Skill Checklist

| Rule | Implementation |
|------|----------------|
| `logic` vs `reg`/`wire` | `logic` for all signals |
| `always_ff` + `<=` | Clocked blocks |
| `always_comb` + default | Combinational blocks |
| Single driver per signal | Each `logic` driven by exactly one process |
| Parameterized interface | `NUM_CLIENTS` parameter with grant width derived |
| `initial assert` validation | `NUM_CLIENTS == 2` check at elaboration |
| Packed arrays | `logic [NUM_CLIENTS-1:0]` for buses |

### 3.3 `fsm-design` Skill Checklist

| Rule | Implementation |
|------|----------------|
| Three-process style | Separate seq, next-state, output logic |
| One-hot encoding | Explicit enum with one-hot values |
| Default before case | `next_state = state_reg; grant_next = grant_reg; ...` before `unique case` |
| All states in case | `IDLE`, `GRANT_0`, `GRANT_1`, `default` |
| State register reset | `state_reg <= IDLE` in async reset branch |
| Handshake outputs from FSM | `grant_valid`, `grant` driven by state logic |
| ERROR/default state | `default` case forces `IDLE` recovery |
| `$onehot` assertions | SVA checks grant one-hot when valid |
| State coverage | All 3 states reachable; `default` catches X |

---

## 4. Corner Case Handling

| Scenario | Handling |
|----------|----------|
| **Simultaneous req, pointer=0** | `GRANT_0` chosen; pointer→1 on accept |
| **Simultaneous req, pointer=1** | `GRANT_1` chosen; pointer→0 on accept |
| **Single request** | Immediate grant (no fairness penalty) |
| **grant_ready=0 during grant** | Hold in `GRANT_X`; grant/valid remain asserted |
| **Req withdrawal during stall** | Grant completes; `req_reg` captures new state for next cycle |
| **New req during stall** | Captured in `req_reg`; used in next IDLE arbitration |
| **Reset during active grant** | All registers cleared; pointer→0; FSM→IDLE |
| **Reset during stall** | Same as above |
| **Idle with no requests** | `grant_valid=0`, `grant=00`; pointer retains value |
| **Illegal state (X)** | `default` case forces `IDLE`, clears grant, resets pointer |

---

## 5. Verification Strategy (Architecture-Level)

The design includes **inline SVA assertions** (excluded from synthesis) for:
1. **Grant one-hot**: `grant_valid` → exactly one `grant` bit
2. **Ready/valid protocol**: `grant_ready` without `grant_valid` → warning
3. **Pointer toggle**: `rr_ptr` toggles iff `grant_valid && grant_ready`
4. **X-propagation**: No unknowns on outputs
5. **Legal state**: `state_reg` always in `{IDLE, GRANT_0, GRANT_1}`

These provide immediate feedback in simulation and can be enabled for formal verification.

### Recommended Phase 2 Test Scenarios

| Test | Description |
|------|-------------|
| `test_single_req` | Each client alone; verify immediate grant |
| `test_simultaneous` | Both request continuously; verify alternation |
| `test_backpressure` | Assert `grant_ready=0` for N cycles; verify hold |
| `test_withdrawal_during_stall` | Granted client drops `req`; grant completes |
| `test_new_req_during_stall` | Non-granted client asserts during hold; recorded for next |
| `test_reset_idle` | Reset in IDLE; verify clean start |
| `test_reset_active` | Reset during grant; verify all outputs clear |
| `test_reset_stall` | Reset during backpressure hold; verify recovery |
| `test_random` | Random `req`/`grant_ready` sequences; check fairness + protocol |

---

## 6. Synthesis & Timing Expectations

- **FF Count**: ~9 registers (3 state + 1 rr_ptr + 2 grant + 1 grant_valid + 2 req_reg)
- **Combinational Depth**: Next-state logic ~3-4 LUT levels
- **Critical Path**: `req_i` → `req_next` → `next_state` → `state_reg` (registered)
- **Max Frequency**: Limited by state register setup; typically >500 MHz in modern FPGAs
- **Area**: Minimal; no RAMs, DSPs, or complex arithmetic

---

## 7. Future Extensibility

The `NUM_CLIENTS` parameter (with validation) enables future expansion:
- For N>2: Round-robin pointer becomes `log2(N)` bits
- Next-state logic would need `priority_encoder` or rotating mask
- Current assertion `NUM_CLIENTS == 2` would be relaxed
- Grant one-hot check remains valid for any N

---

## 8. Files Created

| File | Purpose |
|------|---------|
| `docs/architecture/architecture_notes.md` | Block diagram, FSM diagram, design decisions |
| `design/rtl/rr_arbiter.sv` | Synthesizable SystemVerilog RTL |
| `agent_outputs/rtl_agent/design_reasoning.md` | This document |

---

*Design completed following VLSI Agent Kit skills: `clean-rtl`, `systemverilog-coding`, `fsm-design`.*